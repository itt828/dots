package launcher

import (
	"github.com/itt828/dots/config/quickshell/kalumiru/backend/internal/config"
	"os"
	"path/filepath"
	"testing"
)

func testIndex(t *testing.T) (*Index, config.Store) {
	t.Helper()
	root := t.TempDir()
	t.Setenv("XDG_DATA_HOME", filepath.Join(root, "data"))
	t.Setenv("XDG_DATA_DIRS", filepath.Join(root, "system-data"))
	return &Index{Home: root}, config.Store{Root: root, ConfigDir: filepath.Join(root, "config-home"), StateDir: filepath.Join(root, "state-home")}
}
func favorites(store config.Store) []string {
	settings, err := store.Load()
	if err != nil {
		return nil
	}
	return settings.Values[config.Favorites].([]string)
}
func writeTestFile(t *testing.T, path string, data []byte) {
	t.Helper()
	if err := os.MkdirAll(filepath.Dir(path), 0700); err != nil {
		t.Fatal(err)
	}
	if err := os.WriteFile(path, data, 0600); err != nil {
		t.Fatal(err)
	}
}

func TestAppsAndShortcuts(t *testing.T) {
	s, cfg := testIndex(t)
	local := filepath.Join(os.Getenv("XDG_DATA_HOME"), "applications")
	system := filepath.Join(os.Getenv("XDG_DATA_DIRS"), "applications")
	writeTestFile(t, filepath.Join(system, "hidden.desktop"), []byte("[Desktop Entry]\nType=Application\nName=Visible system\n"))
	writeTestFile(t, filepath.Join(local, "hidden.desktop"), []byte("[Desktop Entry]\nHidden=true\n"))
	writeTestFile(t, filepath.Join(local, "nested", "firefox.desktop"), []byte("[Desktop Entry]\nType=Application\nName=Firefox\nName[ja]=Firefox 日本語\nGenericName=Browser\nIcon=firefox\n"))
	writeTestFile(t, filepath.Join(local, "missing.desktop"), []byte("[Desktop Entry]\nType=Application\nName=Missing\nTryExec=/does/not/exist\n"))
	writeTestFile(t, filepath.Join(local, "nodisplay.desktop"), []byte("[Desktop Entry]\nType=Application\nName=Hidden\nNoDisplay=true\n"))
	writeTestFile(t, filepath.Join(cfg.Root, "config", "config.toml"), []byte(`
[settings]
target_screens = ["eDP-1"]
[theme]
palette = "kalumiru" # Other sections must not affect shortcuts.
[search.shortcuts]
apps = [
  "nested-firefox.desktop", # Multiline arrays and comments are supported.
  'hidden.desktop',
]
tools = ['qr', "unknown"]
`))
	s.Refresh()
	results, err := s.Query("", "all", favorites(cfg))
	if err != nil || len(results) != 2 || results[0].DesktopID != "nested-firefox.desktop" || results[1].Value != "screen.qr" {
		t.Fatalf("shortcuts: %+v %v", results, err)
	}
	results, err = s.Query("frfx", "apps", nil)
	if err != nil || len(results) != 1 || results[0].Title != "Firefox 日本語" {
		t.Fatalf("apps: %+v %v", results, err)
	}
	if _, err = s.Query("query", "invalid", nil); err == nil {
		t.Fatal("accepted invalid category")
	}
}

func TestShortcutsMissingEmptyOrInvalidConfig(t *testing.T) {
	for _, content := range []string{
		"", // Missing file.
		"[settings]\ndebug = false\n",
		"[search.shortcuts]\napps = []\ntools = []\n",
		"[search.shortcuts]\ntools = [\n",
		"[search.shortcuts]\ntools = 42\n",
	} {
		t.Run(content, func(t *testing.T) {
			s, cfg := testIndex(t)
			if content != "" {
				writeTestFile(t, filepath.Join(cfg.Root, "config", "config.toml"), []byte(content))
			}
			s.Refresh()
			results, err := s.Query("", "all", favorites(cfg))
			if err != nil || results == nil || len(results) != 0 {
				t.Fatalf("expected empty shortcuts: %+v %v", results, err)
			}
		})
	}
}

func TestCatalogRefreshAndFavoriteOrder(t *testing.T) {
	index, _ := testIndex(t)
	path := filepath.Join(os.Getenv("XDG_DATA_HOME"), "applications", "firefox.desktop")
	writeTestFile(t, path, []byte("[Desktop Entry]\nName=Firefox\nType=Application\n"))
	if !index.Refresh() || index.Refresh() {
		t.Fatal("index did not distinguish an update from unchanged metadata")
	}
	results, err := index.Query("", "all", []string{"action:screen.lens", "app:firefox.desktop"})
	if err != nil || len(results) != 2 || results[0].Value != "screen.lens" || results[1].DesktopID != "firefox.desktop" {
		t.Fatalf("favorite order: %+v, %v", results, err)
	}
	if err := os.Remove(path); err != nil {
		t.Fatal(err)
	}
	if !index.Refresh() {
		t.Fatal("deleted entry did not invalidate the index")
	}
	results, err = index.Query("Firefox", "apps", nil)
	if err != nil || len(results) != 0 {
		t.Fatalf("deleted app still returned: %+v, %v", results, err)
	}
}

func TestAppSearchKeepsJapaneseTitleWithEnglishAliases(t *testing.T) {
	index, _ := testIndex(t)
	dir := filepath.Join(os.Getenv("XDG_DATA_HOME"), "applications")
	writeTestFile(t, filepath.Join(dir, "org.gnome.Nautilus.desktop"), []byte(`[Desktop Entry]
Type=Application
Name=Files
Name[ja]=ファイル
Name[en_GB]=File Browser
GenericName=File Manager
GenericName[ja]=ファイルマネージャー
`))
	writeTestFile(t, filepath.Join(dir, "archive.desktop"), []byte("[Desktop Entry]\nType=Application\nName=Files Archive\n"))
	index.Refresh()

	for _, query := range []string{"ファイル", "files", "nautilus", "file browser", "file manager"} {
		t.Run(query, func(t *testing.T) {
			results, err := index.Query(query, "apps", nil)
			if err != nil || len(results) == 0 || results[0].DesktopID != "org.gnome.Nautilus.desktop" || results[0].Title != "ファイル" {
				t.Fatalf("expected ファイル to rank first: %+v, %v", results, err)
			}
		})
	}
}
