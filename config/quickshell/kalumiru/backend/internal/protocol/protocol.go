package protocol

import (
	"bufio"
	"context"
	"encoding/json"
	"fmt"
	"io"
	"sync"
)

type Request struct {
	ID     uint64          `json:"id"`
	Method string          `json:"method"`
	Params json.RawMessage `json:"params"`
}

type writer struct {
	mu      sync.Mutex
	encoder *json.Encoder
}

func (w *writer) send(value any) error {
	w.mu.Lock()
	defer w.mu.Unlock()
	return w.encoder.Encode(value)
}

type Emit func(name string, value any)
type Handler func(context.Context, Request) (any, error)

// Serve handles requests serially, so state changes are published in request order.
func Serve(ctx context.Context, input io.Reader, output io.Writer, stderr io.Writer, start func(context.Context, Emit) Handler) error {
	ctx, cancel := context.WithCancel(ctx)
	defer cancel()
	w := &writer{encoder: json.NewEncoder(output)}
	handle := start(ctx, func(name string, value any) {
		if err := w.send(map[string]any{"event": name, "value": value}); err != nil {
			cancel()
		}
	})

	requests := make(chan Request)
	done := make(chan error, 1)
	go func() {
		scanner := bufio.NewScanner(input)
		scanner.Buffer(make([]byte, 4096), 1024*1024)
		for scanner.Scan() {
			var request Request
			if err := json.Unmarshal(scanner.Bytes(), &request); err != nil || request.ID == 0 || request.Method == "" {
				fmt.Fprintln(stderr, "invalid protocol request")
				continue
			}
			select {
			case requests <- request:
			case <-ctx.Done():
				return
			}
		}
		done <- scanner.Err()
	}()
	for {
		select {
		case <-ctx.Done():
			return nil
		case err := <-done:
			return err
		case request := <-requests:
			result, err := handle(ctx, request)
			reply := map[string]any{"id": request.ID, "result": result}
			if err != nil {
				reply["error"] = err.Error()
			}
			if err := w.send(reply); err != nil {
				return err
			}
		}
	}
}
