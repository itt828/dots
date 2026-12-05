package config

import (
	"encoding/json"
	"errors"
	"fmt"
	"os"
	"path/filepath"
	"strings"

	"github.com/itt828/dots/config/quickshell/kalumiru/backend/internal/xdg"
	"syscall"
)

type preferences struct {
	Version int    `json:"version"`
	Values  Values `json:"values"`
}

func (s Store) readPreferences() (Values, error) {
	path := s.PreferencesPath()
	data, err := os.ReadFile(path)
	if errors.Is(err, os.ErrNotExist) {
		return s.legacyPreferences(), nil
	}
	if err != nil {
		return nil, err
	}
	var doc preferences
	if err := json.Unmarshal(data, &doc); err != nil {
		return nil, fmt.Errorf("%s: %w", path, err)
	}
	if doc.Version != 1 || doc.Values == nil {
		return nil, fmt.Errorf("%s: invalid preferences document", path)
	}
	return doc.Values, nil
}

// Migrate records legacy preferences once. The old files are available for rollback.
func (s Store) Migrate() error {
	if _, err := os.Stat(s.PreferencesPath()); !errors.Is(err, os.ErrNotExist) {
		return err
	}
	return s.changePreferences(func(Values) {})
}

func (s Store) changePreferences(change func(Values)) error {
	if err := os.MkdirAll(s.ConfigDir, 0700); err != nil {
		return err
	}
	lock, err := os.OpenFile(filepath.Join(s.ConfigDir, ".preferences.lock"), os.O_CREATE|os.O_RDWR, 0600)
	if err != nil {
		return err
	}
	defer lock.Close()
	if err := syscall.Flock(int(lock.Fd()), syscall.LOCK_EX); err != nil {
		return err
	}
	values, err := s.readPreferences()
	if err != nil {
		return err
	}
	if err := Defaults().apply(values, "preferences"); err != nil {
		return err
	}
	change(values)
	data, err := json.MarshalIndent(preferences{1, values}, "", "  ")
	if err != nil {
		return err
	}
	return xdg.AtomicWrite(s.PreferencesPath(), append(data, '\n'))
}

func (s Store) legacyPreferences() Values {
	values := Values{}
	var legacy Values
	if data, err := os.ReadFile(filepath.Join(s.ConfigDir, "settings.json")); err == nil {
		if err := json.Unmarshal(data, &legacy); err != nil {
			legacy = nil
		}
	}
	// Legacy settings JSON supplied all settings defaults when a key was absent.
	// Keep that effective screen selection unless the user wrote a new config.
	if legacy != nil && legacy["targetScreens"] == nil {
		if _, err := os.Stat(filepath.Join(s.ConfigDir, "config.toml")); errors.Is(err, os.ErrNotExist) {
			values[Outputs] = []string{}
		}
	}
	for old, key := range map[string]string{
		"targetScreens": Outputs, "animationDuration": Animation, "debug": Debug,
		"lidClamshellMode": Lid, "showMediaInfo": MediaDetails, "barMedia": Media,
		"notificationSeconds": Toast, "notificationHistory": History,
	} {
		migrateValue(values, key, legacy[old])
	}
	for file, key := range map[string]string{"theme": Palette, "mode": Mode} {
		if data, err := os.ReadFile(filepath.Join(s.StateDir, file)); err == nil {
			migrateValue(values, key, strings.TrimSpace(string(data)))
		}
	}
	return values
}

var legacyActions = map[string]string{
	"control-center": "control-center.home", "network": "control-center.network", "bluetooth": "control-center.bluetooth",
	"audio": "control-center.audio", "settings": "control-center.settings", "calendar": "control-center.calendar",
	"focus": "control-center.focus", "monitor": "control-center.monitor", "record": "screen.record",
	"notifications": "notifications.history", "screenshot": "screen.screenshot", "lens": "screen.lens",
	"qr": "screen.qr", "color": "screen.color", "lock": "session.lock", "suspend": "session.suspend",
}

func parseLegacyConfig(values Values) {
	for old, key := range map[string]string{
		"settings.target_screens": Outputs, "settings.animation_duration": Animation, "settings.debug": Debug,
		"settings.lid_clamshell_mode": Lid, "theme.palette": Palette, "theme.mode": Mode,
	} {
		if value, exists := values[old]; exists {
			if _, explicit := values[key]; !explicit {
				migrateValue(values, key, value)
			}
			delete(values, old)
		}
	}
	if _, explicit := values[Favorites]; !explicit {
		favorites := []string{}
		for _, entry := range []struct{ key, prefix string }{
			{"search.shortcuts.apps", "app:"}, {"search.shortcuts.tools", "action:"},
		} {
			if list, ok := values[entry.key].([]any); ok {
				for _, item := range list {
					id, _ := item.(string)
					if entry.prefix == "action:" {
						id = legacyActions[id]
					}
					if validFavorite(entry.prefix + id) {
						favorites = append(favorites, entry.prefix+id)
					}
				}
			}
		}
		if len(favorites) > 0 {
			values[Favorites] = favorites
		}
	}
	delete(values, "search.shortcuts.apps")
	delete(values, "search.shortcuts.tools")
}

func migrateValue(values Values, key string, value any) {
	switch key {
	case Animation, Toast:
		data, _ := json.Marshal(value)
		var number float64
		if value == nil || json.Unmarshal(data, &number) != nil {
			return
		}
		if key == Animation {
			value = number / 200
		} else {
			value = number * 1000
		}
	case Lid:
		clamshell, ok := value.(bool)
		if !ok {
			return
		}
		value = "suspend"
		if clamshell {
			value = "clamshell"
		}
	case Mode:
		if value == "auto" {
			value = "schedule"
		}
	}
	if normalized, err := validate(key, value); err == nil {
		values[key] = normalized
	}
}
