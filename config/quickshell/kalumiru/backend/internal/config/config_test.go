package config

import (
	"os"
	"path/filepath"
	"reflect"
	"testing"
)

func TestLegacyPreferencesAndPerKeyReset(t *testing.T) {
	root := t.TempDir()
	store := Store{Root: root, ConfigDir: filepath.Join(root, "user"), StateDir: filepath.Join(root, "state")}
	write := func(path, contents string) {
		t.Helper()
		if err := os.MkdirAll(filepath.Dir(path), 0700); err != nil {
			t.Fatal(err)
		}
		if err := os.WriteFile(path, []byte(contents), 0600); err != nil {
			t.Fatal(err)
		}
	}

	write(filepath.Join(store.ConfigDir, "config.toml"), `
[bar]
outputs = ["DP-2"]
show_media = true
[appearance]
palette = "kalumiru"
mode = "dark"
[launcher]
favorites = ["action:screen.lens", "app:firefox.desktop"]
`)
	write(filepath.Join(store.ConfigDir, "settings.json"), `{"barMedia":false,"notificationSeconds":12,"animationDuration":0}`)
	write(filepath.Join(store.StateDir, "mode"), "auto\n")
	if err := store.Migrate(); err != nil {
		t.Fatal(err)
	}
	snapshot, err := store.Load()
	if err != nil {
		t.Fatal(err)
	}
	for key, expected := range map[string]any{Media: false, Toast: 12000, Mode: "schedule", Animation: float64(0), Outputs: []string{"DP-2"},
		Favorites: []string{"action:screen.lens", "app:firefox.desktop"}} {
		if !reflect.DeepEqual(snapshot.Values[key], expected) {
			t.Errorf("%s = %#v, want %#v", key, snapshot.Values[key], expected)
		}
	}
	if err := store.Update(Media, false, true); err != nil {
		t.Fatal(err)
	}
	if err := store.Update(Toast, -1, false); err == nil {
		t.Fatal("accepted invalid notification timeout")
	}
	if err := store.Migrate(); err != nil {
		t.Fatal(err)
	}
	snapshot, err = store.Load()
	if err != nil || snapshot.Values[Media] != true || snapshot.Sources[Media] != "config" || snapshot.Values[Toast] != 12000 {
		t.Fatalf("reset or persistence failed: %+v, %v", snapshot, err)
	}
	write(filepath.Join(store.ConfigDir, "config.toml"), "[bar]\noutptus = []\n")
	if _, err := store.Load(); err == nil {
		t.Fatal("accepted unknown key")
	}
}
