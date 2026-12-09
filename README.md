# AI Harness Sandboxes (UBI9 Image Factory)

Rootless Podman / Docker OCI sandboxes built on **Red Hat Universal Base Image 9 (`ubi9/ubi-minimal`)** for running FOSS AI coding agents in strict isolation.

## Architecture
- **`base/`**: Shared Red Hat UBI9 (`ubi9/ubi-minimal`) base layer with `git`, `nodejs:20`, `python3.12` (the sole Python 3 runtime), `ripgrep`, `fd`, unprivileged `sandbox` user (`UID 1000`), and `sandbox-init.sh`.
- **`harnesses/<name>/`**: Modular AI harness definitions automatically built, tested, and published to GHCR by `.github/workflows/image-factory.yml`.
- **`bin/oc-sandbox`**: Host launcher that mounts `$HOME` read-only (`/host_home:ro`), mounts only the active repository (`/workspace:rw`) and `~/.oc-sandbox` (`:rw`), and enforces `--read-only` rootfs with `--cap-drop=ALL`.

## Available Harnesses
| Harness | Package / Source | Description |
| :--- | :--- | :--- |
| `opencode` | `@opencode/cli` (npm) | OpenCode AI coding CLI (default) |
| `aider` | `aider-chat` (Python 3.12 pip) | Aider AI pair programming CLI |
| `codex` | `@openai/codex` (npm) | OpenAI Codex CLI |
| `gemini` | `@google/gemini-cli` (npm) | Google Gemini CLI |
| `goose` | `block/goose` (GitHub release) | Block Goose AI agent CLI |
| `cline` | `cline` (npm) | Cline CLI |
| `pi` | `@mariozechner/pi-coding-agent` (npm) | Pi coding agent CLI |

## Usage

```bash
# List available harnesses
oc-sandbox --list

# Run the default harness (opencode) in the current repository
oc-sandbox

# Run a specific harness
oc-sandbox --harness aider
oc-sandbox --harness codex
oc-sandbox --harness gemini
oc-sandbox --harness goose
oc-sandbox --harness cline

# Build a harness image locally
oc-sandbox --harness aider --build-local

# Open an interactive shell inside a harness sandbox
oc-sandbox --harness goose --shell
```

## Adding a New Harness
1. Create `harnesses/<name>/Containerfile` extending `ARG BASE_IMAGE=ghcr.io/torbett90/ai-sandbox-base:latest`.
2. Create `harnesses/<name>/harness-entrypoint.sh` (executable, ShellCheck-clean) ending with `exec /usr/local/bin/sandbox-init.sh "$@"`.
3. Create `harnesses/<name>/metadata.json` with `name`, `description`, and `smoke_test_cmd`.
4. `.github/workflows/image-factory.yml` automatically discovers `harnesses/*/metadata.json`, lints scripts, builds, smoke-tests, scans with Trivy, and publishes `ghcr.io/<owner>/ai-sandbox-<name>`.
