#!/usr/bin/env bash
set -e

HOST_HOME="/host_home"
SANDBOX_HOME="/home/sandbox"
OC_SANDBOX_DIR="${HOST_HOME}/.oc-sandbox"
GOOSE_SANDBOX_DIR="${OC_SANDBOX_DIR}/goose"
GOOSE_CONFIG_DIR="${SANDBOX_HOME}/.config/goose"

mkdir -p "${GOOSE_CONFIG_DIR}" "${SANDBOX_HOME}/.local/share/goose"

# 1. Copy Goose config files from ~/.oc-sandbox/goose into ~/.config/goose
for cfg in config.yaml profiles.yaml .goosehints; do
    if [ -f "${GOOSE_SANDBOX_DIR}/${cfg}" ]; then
        cp -f "${GOOSE_SANDBOX_DIR}/${cfg}" "${GOOSE_CONFIG_DIR}/${cfg}"
    fi
done

# 2. Call the universal base init script (which symlinks dotfiles from config)
exec /usr/local/bin/sandbox-init.sh "$@"
