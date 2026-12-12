# Third-Party Notices

BolingCode is built on open-source software. This file summarizes the licenses
of the upstream project and the direct Go module dependencies. The full text of
each dependency's license is available in the module source distributed by the
Go module proxy.

## Upstream project

- **Reasonix** — <https://github.com/esengine/DeepSeek-Reasonix> — MIT License
  - Copyright (c) 2026 Reasonix Contributors
  - BolingCode is a derivative work. The original MIT copyright notice is
    retained in `LICENSE` as required.

## Go module dependencies

This project depends on third-party Go modules (79 direct requirements, plus
their transitive dependencies), including but not limited to:

- `github.com/charmbracelet/*` (bubbletea, lipgloss, glamour, etc.) — MIT
- `github.com/spf13/cobra` / `pflag` — Apache-2.0
- `github.com/BurntSushi/toml` — MIT
- `golang.org/x/*` — BSD-3-Clause
- `github.com/rs/zerolog` — MIT
- `github.com/google/uuid` — BSD-3-Clause

The complete, authoritative list of dependencies and their versions is in
`go.mod` / `go.sum`. Each dependency retains its original license in its own
source distribution. No third-party license has been removed or altered.

## Assets

Logo and wordmark assets under `docs/` originate from the upstream Reasonix
project and are used under the MIT license. Replace them with your own branding
if you fork this project commercially.
