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
| `goose` | `block/goose` (GitHub release) | Block Goose AI agent CLI |
| `cline` | `cline` (npm) | Cline CLI |
| `pi` | `@mariozechner/pi-coding-agent` (npm) | Pi coding agent CLI |
| `openhands` | `openhands` (Python 3.12 pip) | OpenHands CLI |

## Usage

```bash
# List available harnesses
oc-sandbox --list

# Run the default harness (opencode) in the current repository
oc-sandbox

# Run a specific harness
oc-sandbox --harness aider
oc-sandbox --harness codex
oc-sandbox --harness goose
oc-sandbox --harness cline

# Build a harness image locally
oc-sandbox --harness aider --build-local

# Open an interactive shell inside a harness sandbox
oc-sandbox --harness goose --shell

# Start Goose sandbox as an ACP server for the Goose Desktop app
oc-sandbox --harness goose --desktop

# List all running sandboxes, their harnesses, modes, ports, and workspace mounts
oc-sandbox ps
```

## Running Multiple Concurrent Sandboxes

You can run multiple `oc-sandbox` instances simultaneously across different repositories and harnesses:

- Each container gets a unique name (`<harness>-sandbox-<repo>-<pid>`) and OCI metadata labels.
- If the default host port (`4096` for `opencode`, `3000` for `goose`) is already bound by another sandbox, `oc-sandbox` automatically selects the next available host port (e.g., `127.0.0.1:3001 -> container:3000`) unless `--port` was explicitly specified.
- Run `oc-sandbox ps` (or `oc-sandbox --ps`) from any directory to see all running sandboxes, their harness, mode (`cli`, `desktop`, `shell`), forwarded ports, status, and host workspace mount.

## Using Goose Sandbox with Goose Desktop

You can run the Goose agent inside the hardened container while driving it from the native **Goose Desktop** app on your host:

1. From your project repository, start the sandboxed Goose ACP server:
   ```bash
   oc-sandbox --harness goose --desktop
   ```
   This forwards `127.0.0.1:3000` (override with `--port <port>`), starts `goose serve --platform desktop --enable-scheduler --host 0.0.0.0 --port 3000 --tls`, and auto-generates a persistent secret key in `~/.oc-sandbox/goose/secret_key` if `GOOSE_SERVER__SECRET_KEY` is not already set.
2. Note the **Goose ACP Secret Key** and `GOOSED_CERT_FINGERPRINT=...` printed in the startup output.
3. In **Goose Desktop → Settings → Agent → External Backend (ACP)**:
   - Enable **Use external backend**
   - **Backend Base URL**: `https://127.0.0.1:3000`
   - **Remote Working Directory**: `/workspace`
   - **Secret Key**: paste the secret key (from `~/.oc-sandbox/goose/secret_key` or `GOOSE_SERVER__SECRET_KEY`)
   - **Certificate Fingerprint**: paste `GOOSED_CERT_FINGERPRINT` (or leave blank for trust-on-first-use)

On first run, `harnesses/goose/harness-entrypoint.sh` seeds `~/.config/goose` inside the `goose-sandbox-home` volume from your host `~/.config/goose` (`config.yaml`, `profiles.yaml`, `.goosehints`, `secrets.yaml`, `custom_providers/`, `recipes/`), and applies any explicit overrides from `~/.oc-sandbox/goose/` (including `serve.env`). Keyring access is disabled (`GOOSE_DISABLE_KEYRING=1`) so file-based secrets work cleanly inside the container.

## Adding a New Harness
1. Create `harnesses/<name>/Containerfile` extending `ARG BASE_IMAGE=ghcr.io/torbett90/ai-sandbox-base:latest`.
2. Create `harnesses/<name>/harness-entrypoint.sh` (executable, ShellCheck-clean) ending with `exec /usr/local/bin/sandbox-init.sh "$@"`.
3. Create `harnesses/<name>/metadata.json` with `name`, `description`, and `smoke_test_cmd`.
4. `.github/workflows/image-factory.yml` automatically discovers `harnesses/*/metadata.json`, lints scripts, builds, smoke-tests, scans with Trivy, and publishes `ghcr.io/<owner>/ai-sandbox-<name>`.
