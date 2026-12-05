package backend

import (
	"encoding/json"
	"errors"
	"os"
	"path/filepath"
	"regexp"

	"github.com/itt828/dots/config/quickshell/kalumiru/backend/internal/xdg"
)

var paletteName = regexp.MustCompile(`^[a-z0-9][a-z0-9_-]*$`)

func statePath(kind string) (string, error) {
	home, err := os.UserHomeDir()
	if err != nil {
		return "", err
	}
	var base string
	switch kind {
	case "settings":
		base = os.Getenv("XDG_CONFIG_HOME")
		if base == "" {
			base = filepath.Join(home, ".config")
		}
		return filepath.Join(xdg.AppDir(base), "settings.json"), nil
	case "theme", "mode":
		base = os.Getenv("XDG_STATE_HOME")
		if base == "" {
			base = filepath.Join(home, ".local", "state")
		}
		return filepath.Join(xdg.AppDir(base), kind), nil
	}
	return "", errors.New("unknown state kind")
}

func (b *Backend) state(args []string) error {
	if len(args) < 2 {
		return errors.New("usage: state load|save settings|theme|mode [value]")
	}
	path, err := statePath(args[1])
	if err != nil {
		return err
	}
	if args[0] == "load" && len(args) == 2 {
		data, err := os.ReadFile(path)
		if os.IsNotExist(err) {
			return nil
		}
		if err != nil {
			return err
		}
		_, err = b.Out.Write(data)
		return err
	}
	if args[0] == "save" && len(args) == 3 {
		value := args[2]
		switch args[1] {
		case "settings":
			var object map[string]json.RawMessage
			if json.Unmarshal([]byte(value), &object) != nil || object == nil {
				return errors.New("settings must be a JSON object")
			}
		case "theme":
			if !paletteName.MatchString(value) {
				return errors.New("invalid palette name")
			}
		case "mode":
			if value != "light" && value != "dark" && value != "auto" {
				return errors.New("invalid theme mode")
			}
		}
		return xdg.AtomicWrite(path, []byte(value+"\n"))
	}
	return errors.New("invalid state arguments")
}
