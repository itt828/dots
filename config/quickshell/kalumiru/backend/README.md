# kalumirud

`kalumirud serve` is the shell's long-running backend. Quickshell owns its
lifetime. It exchanges one JSON object per line over standard input and output.
Requests have an `id`, `method`, and `params`. Replies return that `id`
with a `result` or an `error`. Diagnostics go to standard error.

| Method | Parameters |
| --- | --- |
| `config.get` | None |
| `config.set` | `key`, `value` |
| `config.reset` | `key` |
| `launcher.query` | `query`, `scope` (`all`, `apps`, `tools`, `web`) |
| `clipboard.query` | `query` |

Events carry an `event` name and a `value`. The worker publishes a
`config` snapshot at startup and after a change, `desktop` snapshots derived
from the niri event stream, and an `applications` event when the launcher
index changes. The shell starts a replacement worker if the connection closes.

The one-shot commands remain available for native operations and scripts.

| Command | Purpose |
| --- | --- |
| `niri <event-stream\|workspaces\|windows\|focused-window\|focused-output\|outputs>` | niri JSON interface |
| `niri focus <output> <index>` | Focus an output, then a workspace |
| `niri output <output> on\|off` | Temporarily enable or disable an output |
| `metrics cpu\|memory` | System metrics. CPU uses the one-minute load normalized by logical CPU count |
| `backlight ...`, `lid ...`, `audio ...`, `bluetooth pair <device-path>` | Linux device integration |
| `power <action>`, `desktop-theme <scheme>` | Session power and desktop color-scheme integration |
| `search query <query> <scope>` | Standalone search. `clipboard` is accepted for history queries |
| `clipboard watch <mime>`, `add text\|image\|files`, `copy <id>`, `clear` | Clipboard watchers and storage operations. `add` reads stdin |
| `open <url-or-file>`, `launch <desktop-file>` | Open a URL or launch an application |
| `tool <qr\|lens\|color\|record-path\|timer-notify\|appearance-capabilities>` | Screen tools and desktop capabilities |

The clipboard database and its managed media stay under
`${XDG_STATE_HOME:-$HOME/.local/state}/kalumiru`. Clipboard text, images and
file lists recorded before the refactor remain readable.
