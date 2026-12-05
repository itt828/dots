package launcher

import (
	"bufio"
	"io/fs"
	"os"
	"os/exec"
	"path/filepath"
	"slices"
	"strings"
	"time"

	"github.com/itt828/dots/config/quickshell/kalumiru/backend/internal/match"
)

type desktopFile struct {
	path, id string
	modified time.Time
	size     int64
}

type Index struct {
	Home         string
	files        []desktopFile
	applications []match.Result
}

// Refresh checks metadata first so ordinary searches never open desktop files.
func (s *Index) Refresh() bool {
	files := s.desktopFiles()
	if slices.Equal(files, s.files) {
		return false
	}
	s.files = files
	s.applications = []match.Result{}
	for _, file := range files {
		if app, ok := application(file); ok {
			s.applications = append(s.applications, app)
		}
	}
	return true
}

func (s *Index) desktopFiles() []desktopFile {
	home := os.Getenv("XDG_DATA_HOME")
	if home == "" {
		home = filepath.Join(s.Home, ".local", "share")
	}
	dirs := []string{filepath.Join(home, "applications")}
	dataDirs, exists := os.LookupEnv("XDG_DATA_DIRS")
	if !exists {
		dataDirs = "/usr/local/share:/usr/share"
	}
	for _, dir := range filepath.SplitList(dataDirs) {
		if dir != "" {
			dirs = append(dirs, filepath.Join(dir, "applications"))
		}
	}
	seen := map[string]bool{}
	files := []desktopFile{}
	for _, dir := range dirs {
		_ = filepath.WalkDir(dir, func(path string, entry fs.DirEntry, err error) error {
			if err != nil || entry.IsDir() || !strings.HasSuffix(path, ".desktop") {
				return nil
			}
			relative, err := filepath.Rel(dir, path)
			if err != nil {
				return nil
			}
			id := strings.ReplaceAll(relative, string(filepath.Separator), "-")
			if seen[id] {
				return nil
			}
			seen[id] = true
			info, err := os.Stat(path)
			if err == nil {
				files = append(files, desktopFile{path, id, info.ModTime(), info.Size()})
			}
			return nil
		})
	}
	return files
}

func application(file desktopFile) (match.Result, bool) {
	values, err := desktopEntry(file.path)
	if err != nil || values["Type"] != "Application" || strings.EqualFold(values["Hidden"], "true") || strings.EqualFold(values["NoDisplay"], "true") {
		return match.Result{}, false
	}
	if check := values["TryExec"]; check != "" {
		if _, err := exec.LookPath(check); err != nil {
			info, err := os.Stat(check)
			if err != nil || !info.Mode().IsRegular() {
				return match.Result{}, false
			}
		}
	}
	name := values["Name[ja]"]
	if name == "" {
		name = values["Name"]
	}
	if name == "" {
		name = file.id
	}
	description := values["GenericName[ja]"]
	if description == "" {
		description = values["GenericName"]
	}
	if description == "" {
		description = "アプリを起動"
	}
	result := match.Result{Kind: "app", DesktopID: file.id, Title: name, Subtitle: description, Value: file.path, Icon: values["Icon"]}
	result.SearchAliases = applicationAliases(result, values)
	return result, true
}

func applicationAliases(app match.Result, values map[string]string) []string {
	id := strings.TrimSuffix(app.DesktopID, ".desktop")
	lastPart := id[strings.LastIndexByte(id, '.')+1:]
	aliases := []string{values["Name"], values["GenericName"], id, lastPart}
	for key, value := range values {
		field, locale, ok := strings.Cut(strings.TrimSuffix(key, "]"), "[")
		if !ok || (field != "Name" && field != "GenericName") {
			continue
		}
		if locale == "en" || strings.HasPrefix(locale, "en_") || strings.HasPrefix(locale, "en@") {
			aliases = append(aliases, value)
		}
	}
	aliases = slices.DeleteFunc(aliases, func(value string) bool {
		return value == "" || strings.EqualFold(value, app.Title) || strings.EqualFold(value, app.Subtitle)
	})
	slices.Sort(aliases)
	return slices.Compact(aliases)
}

func desktopEntry(path string) (map[string]string, error) {
	file, err := os.Open(path)
	if err != nil {
		return nil, err
	}
	defer file.Close()
	values := map[string]string{}
	scanner := bufio.NewScanner(file)
	scanner.Buffer(make([]byte, 4096), 1024*1024)
	active := false
	for scanner.Scan() {
		line := strings.TrimSpace(scanner.Text())
		if strings.HasPrefix(line, "[") {
			active = line == "[Desktop Entry]"
			continue
		}
		if !active || strings.HasPrefix(line, "#") || strings.HasPrefix(line, ";") {
			continue
		}
		key, value, ok := strings.Cut(line, "=")
		if ok {
			values[strings.TrimSpace(key)] = strings.TrimSpace(value)
		}
	}
	return values, scanner.Err()
}
