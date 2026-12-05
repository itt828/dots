package niri

import (
	"bufio"
	"context"
	"encoding/json"
	"fmt"
	"net"
	"os"
	"sort"
	"time"
)

type Workspace struct {
	ID      uint64  `json:"id"`
	Index   int     `json:"idx"`
	Name    *string `json:"name"`
	Output  string  `json:"output"`
	Active  bool    `json:"is_active"`
	Focused bool    `json:"is_focused"`
	Urgent  bool    `json:"is_urgent"`
}

type Window struct {
	ID        uint64 `json:"id"`
	Workspace uint64 `json:"workspace_id"`
	Title     string `json:"title"`
	Focused   bool   `json:"is_focused"`
	Urgent    bool   `json:"is_urgent"`
}

type Snapshot struct {
	Workspaces  []Workspace `json:"workspaces"`
	FocusOutput string      `json:"focused_output"`
	FocusTitle  string      `json:"focused_title"`
}

type State struct {
	workspaces    []Workspace
	windows       map[uint64]Window
	localUrgent   map[uint64]bool
	focusedWindow uint64
}

func NewState() *State {
	return &State{windows: map[uint64]Window{}, localUrgent: map[uint64]bool{}}
}

func (s *State) Snapshot() Snapshot {
	snapshot := Snapshot{Workspaces: append([]Workspace{}, s.workspaces...), FocusTitle: s.windows[s.focusedWindow].Title}
	for i, ws := range snapshot.Workspaces {
		if ws.Focused {
			snapshot.FocusOutput = ws.Output
		}
		snapshot.Workspaces[i].Urgent = ws.Urgent || s.localUrgent[ws.ID]
	}
	sort.Slice(snapshot.Workspaces, func(i, j int) bool {
		left, right := snapshot.Workspaces[i], snapshot.Workspaces[j]
		if left.Output == right.Output {
			return left.Index < right.Index
		}
		return left.Output < right.Output
	})
	return snapshot
}

func (s *State) Apply(line []byte) bool {
	var event map[string]json.RawMessage
	if json.Unmarshal(line, &event) != nil {
		return false
	}
	for kind, payload := range event {
		var data struct {
			ID         uint64      `json:"id"`
			Focused    bool        `json:"focused"`
			Urgent     bool        `json:"urgent"`
			Workspaces []Workspace `json:"workspaces"`
			Windows    []Window    `json:"windows"`
			Window     Window      `json:"window"`
		}
		if json.Unmarshal(payload, &data) != nil {
			return false
		}
		switch kind {
		case "WorkspacesChanged":
			s.workspaces = data.Workspaces
			kept := map[uint64]bool{}
			for _, ws := range s.workspaces {
				if !ws.Focused && s.localUrgent[ws.ID] {
					kept[ws.ID] = true
				}
			}
			s.localUrgent = kept
		case "WorkspaceActivated":
			var output string
			for _, ws := range s.workspaces {
				if ws.ID == data.ID {
					output = ws.Output
					break
				}
			}
			for i, ws := range s.workspaces {
				if ws.Output == output {
					s.workspaces[i].Active = ws.ID == data.ID
				}
				if data.Focused {
					s.workspaces[i].Focused = ws.ID == data.ID
				}
			}
			if data.Focused {
				delete(s.localUrgent, data.ID)
			}
		case "WorkspaceUrgencyChanged":
			for i, ws := range s.workspaces {
				if ws.ID == data.ID {
					s.workspaces[i].Urgent = data.Urgent
				}
			}
		case "WindowsChanged":
			clear(s.windows)
			s.focusedWindow = 0
			for _, w := range data.Windows {
				s.windows[w.ID] = w
				if w.Focused {
					s.focusedWindow = w.ID
				}
			}
		case "WindowOpenedOrChanged":
			w := data.Window
			if previous, exists := s.windows[w.ID]; exists && previous.Title != w.Title && !w.Focused && w.Workspace != 0 {
				s.localUrgent[w.Workspace] = true
			}
			s.windows[w.ID] = w
			if w.Focused {
				s.focusedWindow = w.ID
			}
		case "WindowClosed":
			delete(s.windows, data.ID)
			if s.focusedWindow == data.ID {
				s.focusedWindow = 0
			}
		case "WindowFocusChanged", "WindowFocused":
			s.focusedWindow = data.ID
		default:
			return false
		}
		return true
	}
	return false
}

func Watch(ctx context.Context, publish func(Snapshot)) {
	if os.Getenv("NIRI_SOCKET") == "" {
		return
	}
	for ctx.Err() == nil {
		watch(ctx, publish)
		if ctx.Err() != nil {
			return
		}
		publish(NewState().Snapshot())
		select {
		case <-ctx.Done():
			return
		case <-time.After(time.Second):
		}
	}
}

func watch(ctx context.Context, publish func(Snapshot)) {
	path := os.Getenv("NIRI_SOCKET")
	if path == "" {
		return
	}
	conn, err := (&net.Dialer{Timeout: time.Second}).DialContext(ctx, "unix", path)
	if err != nil {
		return
	}
	defer conn.Close()
	stop := context.AfterFunc(ctx, func() { _ = conn.Close() })
	defer stop()
	if _, err := fmt.Fprintln(conn, `"EventStream"`); err != nil {
		return
	}
	scanner := bufio.NewScanner(conn)
	scanner.Buffer(make([]byte, 8192), 8*1024*1024)
	state := NewState()
	for scanner.Scan() {
		if state.Apply(scanner.Bytes()) {
			publish(state.Snapshot())
		}
	}
}
