#!/usr/bin/env bash
set -e

HOST_HOME="/host_home"
SANDBOX_HOME="/home/sandbox"
OC_SANDBOX_DIR="${HOST_HOME}/.oc-sandbox"
CODEX_SANDBOX_DIR="${OC_SANDBOX_DIR}/codex"
CODEX_CONFIG_DIR="${SANDBOX_HOME}/.codex"

mkdir -p "${CODEX_CONFIG_DIR}"

# 1. Copy Codex config and instructions from ~/.oc-sandbox/codex (or shared AGENTS.md)
for cfg in config.toml instructions.md AGENTS.md; do
    if [ -f "${CODEX_SANDBOX_DIR}/${cfg}" ]; then
        cp -f "${CODEX_SANDBOX_DIR}/${cfg}" "${CODEX_CONFIG_DIR}/${cfg}"
    elif [ "${cfg}" = "AGENTS.md" ] && [ -f "${OC_SANDBOX_DIR}/AGENTS.md" ]; then
        cp -f "${OC_SANDBOX_DIR}/AGENTS.md" "${CODEX_CONFIG_DIR}/AGENTS.md"
    fi
done

# 2. Symlink Codex skills directory if present
if [ -d "${CODEX_SANDBOX_DIR}/skills" ]; then
    rm -rf "${CODEX_CONFIG_DIR}/skills"
    ln -s "${CODEX_SANDBOX_DIR}/skills" "${CODEX_CONFIG_DIR}/skills"
elif [ -d "${OC_SANDBOX_DIR}/skills" ]; then
    rm -rf "${CODEX_CONFIG_DIR}/skills"
    ln -s "${OC_SANDBOX_DIR}/skills" "${CODEX_CONFIG_DIR}/skills"
fi

# 3. Call the universal base init script (which symlinks dotfiles from config)
exec /usr/local/bin/sandbox-init.sh "$@"
