package niri

import (
	"context"
	"errors"
	"github.com/itt828/dots/config/quickshell/kalumiru/backend/internal/process"
	"strconv"
)

func Command(ctx context.Context, b process.Runner, args []string) error {
	if len(args) == 1 {
		switch args[0] {
		case "event-stream", "workspaces", "windows", "focused-window", "focused-output", "outputs":
			return b.Run(ctx, nil, "niri", "msg", "-j", args[0])
		case "power-on-monitors", "screenshot":
			return b.Run(ctx, nil, "niri", "msg", "action", args[0])
		}
	}
	if len(args) == 3 && args[0] == "focus" {
		index, err := strconv.Atoi(args[2])
		if err != nil || index < 1 {
			return errors.New("invalid workspace index")
		}
		if err := b.Run(ctx, nil, "niri", "msg", "action", "focus-monitor", args[1]); err != nil {
			return err
		}
		return b.Run(ctx, nil, "niri", "msg", "action", "focus-workspace", args[2])
	}
	if len(args) == 3 && args[0] == "output" && (args[2] == "on" || args[2] == "off") {
		return b.Run(ctx, nil, "niri", "msg", "output", args[1], args[2])
	}
	return errors.New("invalid niri arguments")
}
