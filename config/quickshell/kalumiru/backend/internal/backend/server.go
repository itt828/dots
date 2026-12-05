package backend

import (
	"context"
	"encoding/json"
	"errors"
	"fmt"
	"os"
	"path/filepath"
	"reflect"
	"sync"
	"time"

	"github.com/itt828/dots/config/quickshell/kalumiru/backend/internal/clipboard"
	"github.com/itt828/dots/config/quickshell/kalumiru/backend/internal/config"
	"github.com/itt828/dots/config/quickshell/kalumiru/backend/internal/launcher"
	"github.com/itt828/dots/config/quickshell/kalumiru/backend/internal/niri"
	"github.com/itt828/dots/config/quickshell/kalumiru/backend/internal/protocol"
	"github.com/itt828/dots/config/quickshell/kalumiru/backend/internal/theme"
	"github.com/itt828/dots/config/quickshell/kalumiru/backend/internal/xdg"
)

func configStore(root, home string) config.Store {
	configHome := os.Getenv("XDG_CONFIG_HOME")
	if !filepath.IsAbs(configHome) {
		configHome = filepath.Join(home, ".config")
	}
	stateHome := os.Getenv("XDG_STATE_HOME")
	if !filepath.IsAbs(stateHome) {
		stateHome = filepath.Join(home, ".local", "state")
	}
	return config.Store{Root: root, ConfigDir: xdg.AppDir(configHome), StateDir: xdg.AppDir(stateHome)}
}

type configView struct {
	config.Snapshot
	Theme      theme.Snapshot `json:"theme"`
	Diagnostic string         `json:"diagnostic,omitempty"`
}

type server struct {
	mu       sync.Mutex
	settings config.Store
	themes   theme.Store
	index    launcher.Index
	clips    *clipboard.Store
	view     configView
	emit     protocol.Emit
}

func (b *Backend) serve(ctx context.Context) error {
	home, err := os.UserHomeDir()
	if err != nil {
		return err
	}
	store := configStore(b.Root, home)
	palettes, err := theme.New(store.Root, store.ConfigDir)
	if err != nil {
		return err
	}
	clips, err := clipboard.New()
	if err != nil {
		return err
	}
	defer clips.Close()
	s := server{settings: store, themes: palettes, index: launcher.Index{Home: home}, clips: clips}
	return protocol.Serve(ctx, b.In, b.Out, b.Err, func(ctx context.Context, emit protocol.Emit) protocol.Handler {
		s.emit = emit
		if err := store.Migrate(); err != nil {
			fmt.Fprintln(b.Err, "preferences migration:", err)
		}
		s.index.Refresh()
		s.refresh()
		go s.watch(ctx)
		go niri.Watch(ctx, func(snapshot niri.Snapshot) { emit("desktop", snapshot) })
		return s.handle
	})
}

func (s *server) refresh() {
	candidate, err := s.settings.Load()
	next := s.view
	next.Diagnostic = ""
	if err != nil {
		next.Diagnostic = err.Error()
		if next.Values == nil {
			next.Snapshot = candidate
		}
	} else {
		next.Snapshot = candidate
	}
	if err := s.themes.RefreshBase(); err != nil && next.Diagnostic == "" {
		next.Diagnostic = err.Error()
	}
	palette, err := s.themes.Load(next.Values[config.Palette].(string))
	if err != nil {
		if next.Diagnostic == "" {
			next.Diagnostic = err.Error()
		}
		if next.Theme.Colors == nil {
			next.Theme = palette
		}
	} else {
		next.Theme = palette
	}
	if !reflect.DeepEqual(next, s.view) {
		s.view = next
		s.emit("config", next)
	}
}

func (s *server) watch(ctx context.Context) {
	ticker := time.NewTicker(2 * time.Second)
	defer ticker.Stop()
	for {
		select {
		case <-ctx.Done():
			return
		case <-ticker.C:
			s.mu.Lock()
			if s.index.Refresh() {
				s.emit("applications", nil)
			}
			s.refresh()
			s.mu.Unlock()
		}
	}
}

func (s *server) handle(ctx context.Context, request protocol.Request) (any, error) {
	s.mu.Lock()
	defer s.mu.Unlock()
	if request.Method == "config.get" {
		return s.view, nil
	}
	var params struct {
		Key   string `json:"key"`
		Value any    `json:"value"`
		Query string `json:"query"`
		Scope string `json:"scope"`
	}
	if len(request.Params) > 0 {
		if err := json.Unmarshal(request.Params, &params); err != nil {
			return nil, err
		}
	}
	switch request.Method {
	case "config.set", "config.reset":
		if params.Key == config.Palette && request.Method == "config.set" {
			name, _ := params.Value.(string)
			palette, err := s.themes.Load(name)
			if err != nil {
				return nil, err
			}
			if name != palette.Name {
				return nil, errors.New("unknown palette")
			}
		}
		if err := s.settings.Update(params.Key, params.Value, request.Method == "config.reset"); err != nil {
			return nil, err
		}
		s.refresh()
		return s.view, nil
	case "launcher.query":
		return s.index.Query(params.Query, params.Scope, s.view.Values[config.Favorites].([]string))
	case "clipboard.query":
		return s.clips.Query(ctx, params.Query)
	default:
		return nil, fmt.Errorf("unknown method %q", request.Method)
	}
}
