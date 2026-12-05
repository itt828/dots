// Package backend owns the operating-system boundary used by the QML frontend.
package backend

import (
	"context"
	"errors"
	"fmt"
	"github.com/itt828/dots/config/quickshell/kalumiru/backend/internal/capture"
	"github.com/itt828/dots/config/quickshell/kalumiru/backend/internal/linux"
	"github.com/itt828/dots/config/quickshell/kalumiru/backend/internal/niri"
	"github.com/itt828/dots/config/quickshell/kalumiru/backend/internal/process"
	"io"
	"os"

	"github.com/itt828/dots/config/quickshell/kalumiru/backend/internal/clipboard"
	"github.com/itt828/dots/config/quickshell/kalumiru/backend/internal/config"
	"github.com/itt828/dots/config/quickshell/kalumiru/backend/internal/launcher"
)

type Backend struct {
	Root string
	In   io.Reader
	Out  io.Writer
	Err  io.Writer
}

func (b *Backend) runner() process.Runner {
	return process.Runner{In: b.In, Out: b.Out, Err: b.Err}
}

func ExitCode(err error) int { return process.ExitCode(err) }

func (b *Backend) Run(ctx context.Context, args []string) error {
	if len(args) == 0 {
		return errors.New("usage: kalumirud serve|niri|metrics|backlight|lid|power|desktop-theme|audio|bluetooth|state|search|clipboard|open|launch|tool ...")
	}
	op, rest := args[0], args[1:]
	switch op {
	case "serve":
		if len(rest) == 0 {
			return b.serve(ctx)
		}
	case "niri":
		return niri.Command(ctx, b.runner(), rest)
	case "metrics":
		if len(rest) != 1 {
			break
		}
		return linux.System{Runner: b.runner()}.Metrics(rest[0])
	case "backlight":
		return linux.System{Runner: b.runner()}.Backlight(ctx, rest)
	case "lid":
		return linux.System{Runner: b.runner()}.Lid(ctx, rest)
	case "power":
		if len(rest) != 1 {
			break
		}
		switch rest[0] {
		case "poweroff", "reboot", "suspend":
			return b.runner().Run(ctx, nil, "systemctl", rest[0])
		case "logout":
			return b.runner().Run(ctx, nil, "loginctl", "terminate-user", fmt.Sprint(os.Getuid()))
		}
	case "desktop-theme":
		if len(rest) != 1 || (rest[0] != "prefer-dark" && rest[0] != "prefer-light") {
			break
		}
		return b.runner().Run(ctx, nil, "gsettings", "set", "org.gnome.desktop.interface", "color-scheme", rest[0])
	case "audio":
		return linux.System{Runner: b.runner()}.Audio(ctx, rest)
	case "bluetooth":
		return linux.System{Runner: b.runner()}.Bluetooth(ctx, rest)
	case "state":
		return b.state(rest)
	case "search":
		if len(rest) == 3 && rest[0] == "query" {
			return b.search(ctx, rest[1], rest[2])
		}
	case "clipboard":
		return b.clipboard(ctx, rest)
	case "open":
		if len(rest) == 1 {
			return b.runner().Launch(ctx, "xdg-open", rest[0])
		}
	case "launch":
		if len(rest) == 1 {
			return b.runner().Launch(ctx, "gio", "launch", rest[0])
		}
	case "tool":
		return capture.Tools{Runner: b.runner()}.Tool(ctx, rest)
	}
	return fmt.Errorf("invalid %s arguments", op)
}

func (b *Backend) search(ctx context.Context, query, category string) error {
	if category == "clipboard" {
		store, err := clipboard.New()
		if err != nil {
			return err
		}
		defer store.Close()
		results, err := store.Query(ctx, query)
		if err != nil {
			return err
		}
		return b.runner().JSON(results)
	}
	home, err := os.UserHomeDir()
	if err != nil {
		return err
	}
	index := launcher.Index{Home: home}
	index.Refresh()
	settings, _ := configStore(b.Root, home).Load()
	results, err := index.Query(query, category, settings.Values[config.Favorites].([]string))
	if err != nil {
		return err
	}
	return b.runner().JSON(results)
}

func (b *Backend) clipboard(ctx context.Context, args []string) error {
	if len(args) == 2 && args[0] == "copy-text" {
		return capture.Tools{Runner: b.runner()}.Copy(ctx, []byte(args[1]))
	}
	// wl-paste invokes this same executable with clipboard bytes on stdin.
	if len(args) == 2 && args[0] == "watch" {
		methods := map[string]string{"text": "text", "image": "image", "text/uri-list": "files"}
		if method, ok := methods[args[1]]; ok {
			executable, err := os.Executable()
			if err != nil {
				return err
			}
			return b.runner().Run(ctx, nil, "wl-paste", "--type", args[1], "--watch", executable, "clipboard", "add", method)
		}
		return errors.New("invalid clipboard MIME type")
	}
	store, err := clipboard.New()
	if err != nil {
		return err
	}
	defer store.Close()
	store.Run = b.runner().Run
	if len(args) == 1 && args[0] == "clear" {
		return store.Clear(ctx)
	}
	if len(args) == 2 && args[0] == "copy" {
		return store.Copy(ctx, args[1])
	}
	if len(args) == 2 && args[0] == "add" {
		input := b.In
		if input == nil {
			input = os.Stdin
		}
		switch args[1] {
		case "text":
			return store.AddText(ctx, input)
		case "image":
			return store.AddImage(ctx, input)
		case "files":
			return store.AddFiles(ctx, input)
		}
	}
	return errors.New("invalid clipboard arguments")
}
