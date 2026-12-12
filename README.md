<p align="center">
  <strong>BolingCode</strong>
</p>

<p align="center">
  A coding Agent for your terminal. Write code, run commands, manage files —
  powered by any OpenAI-compatible model, local or remote.
</p>

<p align="center">
  <a href="./README.zh-CN.md">简体中文</a>
</p>

---

## What is BolingCode?

BolingCode is a terminal-native AI coding agent. It can read and edit your
codebase, run shell commands, search files, and hold multi-turn conversations
with full context awareness — similar to tools like OpenCode or Claude Code,
but fully open source and model-agnostic.

It speaks the OpenAI Chat Completions protocol, so it works with:

- **Local models** — llama.cpp, Ollama, vLLM, LM Studio, or any local server
  exposing `/v1/chat/completions` (no API key required)
- **Cloud providers** — OpenAI, DeepSeek, and any compatible endpoint
  (you supply your own key)

> **No keys are bundled with this project.** You configure your own provider;
> nothing is pre-configured, and no secret is ever committed to this repository.

## Features

- **Terminal TUI** with a live status line: `CTX`, `COMPACT`, `SPEED` (tok/s),
  and `CACHE` hit rate
- **Context management** — auto-compacts at a configurable ratio, with a large
  default context window
- **Neon-green "boling" theme** — high-contrast, easy on the eyes
- **Agent loop** — file edits, shell execution, search, and multi-step tasks
- **Model-agnostic** — any OpenAI-compatible provider via TOML config
- **Single static binary** — no runtime dependencies

## Install

### Option 1 — `go install` (recommended, requires Go 1.26+)

```bash
go install github.com/chaohuiyangjia/bolingcode/cmd/bolingcode@latest
```

Make sure `$(go env GOPATH)/bin` is on your `PATH`, then run:

```bash
bolingcode
```

### Option 2 — Build from source

```bash
git clone https://github.com/chaohuiyangjia/bolingcode.git
cd bolingcode
go build -o bolingcode ./cmd/bolingcode
./bolingcode
```

On Windows the output is `bolingcode.exe`.

## Use a local model with zero config (`--endpoint`)

Point BolingCode at any running OpenAI-compatible server — llama.cpp, Ollama,
vLLM, LM Studio — without editing any config file:

```bash
bolingcode --endpoint http://127.0.0.1:8080/v1 --model-id qwen2.5:7b
```

`--endpoint` is the server's base URL (ending in `/v1`); `--model-id` is the
model id that server serves. Omit `--model-id` to use the server's default.
This also works in print mode: `bolingcode --endpoint ... -p "your task"`.

The Windows launcher in `examples/windows/` scans common local ports for you
and shows a menu of the models actually running on your machine — no hard-coded
ports.

## Configure a provider (no key needed for local models)

BolingCode reads `bolingcode.toml` from your project directory (or via
`BOLINGCODE_HOME`). A minimal local-model setup:

```toml
[providers.local]
type = "openai"
base_url = "http://127.0.0.1:8080/v1"
model = "your-local-model"
context_window = 65536
api_key_env = ""        # local servers usually need no key
```

For paid providers, put the key in your environment (never in the repo):

```bash
export DEEPSEEK_API_KEY=sk-...     # Windows: setx DEEPSEEK_API_KEY sk-...
```

See `.env.example` for the full list of supported key variables, and the
`docs/` directory for the complete configuration guide.

## Status line glossary

| Field | Meaning |
|-------|---------|
| `CTX` | Tokens currently in context / context window |
| `COMPACT` | Autocompact threshold (% of window) |
| `SPEED` | Token generation rate (tokens/second) |
| `CACHE` | Prompt-cache hit rate (this turn / session average) |

## License & attribution

MIT License. See [LICENSE](./LICENSE) and
[THIRD_PARTY_NOTICES.md](./THIRD_PARTY_NOTICES.md).

This project is a fork of the MIT-licensed
[Reasonix](https://github.com/esengine/DeepSeek-Reasonix) project by the
Reasonix contributors. We are grateful for their work; the original copyright
notice is retained in `LICENSE` as required by the MIT license.
