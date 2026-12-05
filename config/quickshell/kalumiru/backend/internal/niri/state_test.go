package niri

import "testing"

func TestSnapshotTracksWorkspaceActivationAndWindowChanges(t *testing.T) {
	state := NewState()
	apply := func(line string) {
		t.Helper()
		if !state.Apply([]byte(line)) {
			t.Fatalf("event ignored: %s", line)
		}
	}
	apply(`{"WorkspacesChanged":{"workspaces":[{"id":5,"idx":2,"output":"DP-2"},{"id":6,"idx":1,"output":"DP-2","is_active":true},{"id":10,"idx":1,"output":"eDP-1","is_active":true,"is_focused":true}]}}`)
	apply(`{"WindowsChanged":{"windows":[{"id":11,"workspace_id":10,"title":"Terminal","is_focused":true},{"id":12,"workspace_id":5,"title":"Browser"}]}}`)
	apply(`{"WindowOpenedOrChanged":{"window":{"id":12,"workspace_id":5,"title":"New message"}}}`)
	snapshot := state.Snapshot()
	if snapshot.FocusOutput != "eDP-1" || snapshot.FocusTitle != "Terminal" || !snapshot.Workspaces[1].Urgent {
		t.Fatalf("unexpected first snapshot: %+v", snapshot)
	}
	apply(`{"WorkspaceActivated":{"id":5,"focused":true}}`)
	apply(`{"WindowFocusChanged":{"id":12}}`)
	snapshot = state.Snapshot()
	if snapshot.FocusOutput != "DP-2" || snapshot.FocusTitle != "New message" || snapshot.Workspaces[0].Active || snapshot.Workspaces[1].Urgent {
		t.Fatalf("unexpected snapshot after focus: %+v", snapshot)
	}
	apply(`{"WindowClosed":{"id":12}}`)
	if state.Snapshot().FocusTitle != "" {
		t.Fatal("closed window left a focused title")
	}
}
