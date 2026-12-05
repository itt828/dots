package theme

import (
	"errors"
	"fmt"
	"os"
	"path/filepath"
	"regexp"
	"sort"
	"strings"

	"github.com/pelletier/go-toml/v2"
)

var (
	fileName = regexp.MustCompile(`^[a-z0-9][a-z0-9_-]*\.toml$`)
	color    = regexp.MustCompile(`^#(?:[[:xdigit:]]{6}|[[:xdigit:]]{8})$`)
)

type Palette map[string]map[string]string

type Snapshot struct {
	Name      string   `json:"name"`
	Available []string `json:"available"`
	Colors    Palette  `json:"colors"`
}

type Store struct {
	Builtin, User string
	Base          Palette
}

func New(root, configDir string) (Store, error) {
	store := Store{Builtin: filepath.Join(root, "config", "palettes"), User: filepath.Join(configDir, "themes")}
	base, err := load(filepath.Join(store.Builtin, "kalumiru.toml"))
	if err != nil {
		return store, err
	}
	store.Base = base
	return store, nil
}

// RefreshBase keeps previous colors if an edit removes a built-in token.
func (s *Store) RefreshBase() error {
	path := filepath.Join(s.Builtin, "kalumiru.toml")
	candidate, err := load(path)
	if err != nil {
		return err
	}
	for mode, tokens := range s.Base {
		if len(tokens) != len(candidate[mode]) {
			return fmt.Errorf("%s: changed built-in token schema for %s", path, mode)
		}
		for key := range tokens {
			if _, exists := candidate[mode][key]; !exists {
				return fmt.Errorf("%s: missing built-in token %s.%s", path, mode, key)
			}
		}
	}
	s.Base = candidate
	return nil
}

func (s Store) Load(name string) (Snapshot, error) {
	snapshot := Snapshot{Name: "kalumiru", Colors: s.Base}
	paths := map[string]string{}
	for _, dir := range []string{s.Builtin, s.User} {
		entries, err := os.ReadDir(dir)
		if err != nil && !errors.Is(err, os.ErrNotExist) {
			return snapshot, err
		}
		for _, entry := range entries {
			if !entry.IsDir() && fileName.MatchString(entry.Name()) {
				paths[strings.TrimSuffix(entry.Name(), ".toml")] = filepath.Join(dir, entry.Name())
			}
		}
	}
	for name := range paths {
		snapshot.Available = append(snapshot.Available, name)
	}
	sort.Strings(snapshot.Available)
	path, exists := paths[name]
	if !exists {
		return snapshot, nil
	}
	palette, err := load(path)
	if err != nil {
		return snapshot, err
	}
	merged := Palette{}
	for mode, defaults := range s.Base {
		merged[mode] = map[string]string{}
		for key, value := range defaults {
			merged[mode][key] = value
		}
		for key, value := range palette[mode] {
			if _, known := defaults[key]; !known {
				return snapshot, fmt.Errorf("%s: unknown token %s.%s", path, mode, key)
			}
			merged[mode][key] = value
		}
	}
	snapshot.Name, snapshot.Colors = name, merged
	return snapshot, nil
}

func load(path string) (Palette, error) {
	data, err := os.ReadFile(path)
	if err != nil {
		return nil, err
	}
	var tree map[string]any
	if err := toml.Unmarshal(data, &tree); err != nil {
		return nil, fmt.Errorf("%s: %w", path, err)
	}
	result := Palette{"light": {}, "dark": {}}
	for mode, value := range tree {
		dest, known := result[mode]
		table, ok := value.(map[string]any)
		if !known || !ok {
			return nil, fmt.Errorf("%s: invalid palette mode %s", path, mode)
		}
		if err := flatten(mode, "", table, dest); err != nil {
			return nil, fmt.Errorf("%s: %w", path, err)
		}
	}
	return result, nil
}

func flatten(mode, prefix string, table map[string]any, dest map[string]string) error {
	for key, value := range table {
		switch value := value.(type) {
		case map[string]any:
			if err := flatten(mode, prefix+key+".", value, dest); err != nil {
				return err
			}
		case string:
			if color.MatchString(value) {
				dest[prefix+key] = value
				continue
			}
			return fmt.Errorf("invalid color %s.%s%s", mode, prefix, key)
		default:
			return fmt.Errorf("invalid color %s.%s%s", mode, prefix, key)
		}
	}
	return nil
}
