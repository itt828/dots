package config

import (
	"encoding/json"
	"errors"
	"fmt"
	"os"
	"path/filepath"
	"regexp"
	"strings"

	"github.com/pelletier/go-toml/v2"
)

const (
	Outputs      = "bar.outputs"
	Media        = "bar.show_media"
	MediaDetails = "control_center.show_media"
	Animation    = "appearance.motion_scale"
	Debug        = "debug.enabled"
	Lid          = "session.lid_behavior"
	Toast        = "notifications.toast_timeout_ms"
	History      = "notifications.keep_history"
	Palette      = "appearance.palette"
	Mode         = "appearance.mode"
	Favorites    = "launcher.favorites"
)

var namePattern = regexp.MustCompile(`^[a-z0-9][a-z0-9_-]*$`)

type Values map[string]any

type Snapshot struct {
	Values  Values            `json:"values"`
	Sources map[string]string `json:"sources"`
}

type Store struct {
	Root, ConfigDir, StateDir string
}

func Defaults() Snapshot {
	values := Values{
		Outputs: []string{}, Media: true, MediaDetails: true,
		Animation: float64(1), Debug: false, Lid: "suspend", Toast: 8000, History: true,
		Palette: "kalumiru", Mode: "light", Favorites: []string{},
	}
	sources := map[string]string{}
	for key := range values {
		sources[key] = "defaults"
	}
	return Snapshot{values, sources}
}

func (s Store) PreferencesPath() string {
	return filepath.Join(s.ConfigDir, "preferences.json")
}

func (s Store) Load() (Snapshot, error) {
	snapshot := Defaults()
	path := filepath.Join(s.ConfigDir, "config.toml")
	data, err := os.ReadFile(path)
	if errors.Is(err, os.ErrNotExist) {
		path = filepath.Join(s.Root, "config", "config.toml")
		data, err = os.ReadFile(path)
	}
	if err == nil {
		var tree map[string]any
		if err := toml.Unmarshal(data, &tree); err != nil {
			return snapshot, fmt.Errorf("%s: %w", path, err)
		}
		values := Values{}
		flatten("", tree, values)
		parseLegacyConfig(values)
		if err := snapshot.apply(values, "config"); err != nil {
			return snapshot, fmt.Errorf("%s: %w", path, err)
		}
	} else if !errors.Is(err, os.ErrNotExist) {
		return snapshot, err
	}
	prefs, err := s.readPreferences()
	if err != nil {
		return snapshot, err
	}
	if err := snapshot.apply(prefs, "preferences"); err != nil {
		return snapshot, fmt.Errorf("%s: %w", s.PreferencesPath(), err)
	}
	return snapshot, nil
}

func flatten(prefix string, tree map[string]any, dest Values) {
	for key, value := range tree {
		if nested, ok := value.(map[string]any); ok {
			flatten(prefix+key+".", nested, dest)
		} else {
			dest[prefix+key] = value
		}
	}
}

func (s Snapshot) apply(values Values, source string) error {
	normalized := Values{}
	for key, value := range values {
		val, err := validate(key, value)
		if err != nil {
			return err
		}
		normalized[key] = val
	}
	for key, val := range normalized {
		s.Values[key] = val
		s.Sources[key] = source
	}
	return nil
}

func validate(key string, input any) (any, error) {
	data, _ := json.Marshal(input)
	switch key {
	case Outputs, Favorites:
		var list []string
		if json.Unmarshal(data, &list) == nil && list != nil {
			for _, item := range list {
				if item == "" || (key == Favorites && !validFavorite(item)) {
					return nil, fmt.Errorf("%s: invalid value %q", key, item)
				}
			}
			return list, nil
		}
	case Media, MediaDetails, Debug, History:
		var value bool
		if input != nil && json.Unmarshal(data, &value) == nil {
			return value, nil
		}
	case Animation:
		var value float64
		if input != nil && json.Unmarshal(data, &value) == nil && value >= 0 {
			return value, nil
		}
	case Toast:
		var value int
		if json.Unmarshal(data, &value) == nil && value > 0 && value <= 3_600_000 {
			return value, nil
		}
	case Lid, Palette, Mode:
		var value string
		if json.Unmarshal(data, &value) == nil {
			if key == Lid && (value == "suspend" || value == "clamshell") ||
				key == Palette && namePattern.MatchString(value) ||
				key == Mode && (value == "light" || value == "dark" || value == "schedule") {
				return value, nil
			}
		}
	default:
		return nil, fmt.Errorf("unknown setting %q", key)
	}
	return nil, fmt.Errorf("%s: invalid value %s", key, data)
}

func validFavorite(value string) bool {
	kind, id, ok := strings.Cut(value, ":")
	return ok && id != "" && (kind == "app" && strings.HasSuffix(id, ".desktop") || kind == "action")
}

func (s Store) Update(key string, value any, reset bool) error {
	if reset {
		if _, known := Defaults().Values[key]; !known {
			return fmt.Errorf("unknown setting %q", key)
		}
	} else {
		normalized, err := validate(key, value)
		if err != nil {
			return err
		}
		value = normalized
	}
	return s.changePreferences(func(values Values) {
		if reset {
			delete(values, key)
		} else {
			values[key] = value
		}
	})
}
