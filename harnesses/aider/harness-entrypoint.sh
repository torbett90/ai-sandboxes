#!/usr/bin/env bash
set -e

HOST_HOME="/host_home"
SANDBOX_HOME="/home/sandbox"
OC_SANDBOX_DIR="${HOST_HOME}/.oc-sandbox"
AIDER_SANDBOX_DIR="${OC_SANDBOX_DIR}/aider"

mkdir -p "${SANDBOX_HOME}/.aider" "${SANDBOX_HOME}/.config/aider"

# 1. Copy Aider config files from ~/.oc-sandbox/aider or ~/.oc-sandbox into $HOME
for cfg in .aider.conf.yml .aider.model.settings.yml .aider.model.metadata.json .aiderignore; do
    if [ -f "${AIDER_SANDBOX_DIR}/${cfg}" ]; then
        cp -f "${AIDER_SANDBOX_DIR}/${cfg}" "${SANDBOX_HOME}/${cfg}"
    elif [ -f "${OC_SANDBOX_DIR}/${cfg}" ]; then
        cp -f "${OC_SANDBOX_DIR}/${cfg}" "${SANDBOX_HOME}/${cfg}"
    fi
done

# 2. Call the universal base init script (which symlinks dotfiles from config)
exec /usr/local/bin/sandbox-init.sh "$@"
