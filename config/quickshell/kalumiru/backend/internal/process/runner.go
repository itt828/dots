package process

import (
	"context"
	"encoding/json"
	"errors"
	"io"
	"os/exec"
	"syscall"
	"time"
)

type Runner struct {
	In  io.Reader
	Out io.Writer
	Err io.Writer
}

// ExitError preserves tool exit codes consumed by the frontend (e.g. cancellation).
type ExitError struct {
	Code    int
	Message string
}

func (e *ExitError) Error() string { return e.Message }

func ExitCode(err error) int {
	var explicit *ExitError
	if errors.As(err, &explicit) {
		return explicit.Code
	}
	var child *exec.ExitError
	if errors.As(err, &child) && child.ExitCode() > 0 {
		return child.ExitCode()
	}
	return 1
}

func (b Runner) Command(ctx context.Context, name string, args ...string) *exec.Cmd {
	cmd := exec.CommandContext(ctx, name, args...)
	// Shutdown includes descendants such as the clipboard watcher helpers.
	cmd.SysProcAttr = &syscall.SysProcAttr{Setpgid: true, Pdeathsig: syscall.SIGTERM}
	cmd.Cancel = func() error { return syscall.Kill(-cmd.Process.Pid, syscall.SIGTERM) }
	cmd.WaitDelay = 2 * time.Second
	cmd.Stderr = b.Err
	return cmd
}

func (b Runner) Run(ctx context.Context, input io.Reader, name string, args ...string) error {
	cmd := b.Command(ctx, name, args...)
	cmd.Stdin, cmd.Stdout = input, b.Out
	return cmd.Run()
}

func (b Runner) Launch(ctx context.Context, name string, args ...string) error {
	cmd := b.Command(ctx, name, args...)
	// GUI apps can outlive the launcher and inherit its descriptors. Use
	// /dev/null (nil streams) so later log writes cannot hit closed QML pipes.
	cmd.Stderr = nil
	return cmd.Run()
}

func (b Runner) Output(ctx context.Context, input io.Reader, name string, args ...string) ([]byte, error) {
	cmd := b.Command(ctx, name, args...)
	cmd.Stdin = input
	return cmd.Output()
}

func (b Runner) JSON(value any) error { return json.NewEncoder(b.Out).Encode(value) }
