#!/usr/bin/env bash
set -e

HOST_HOME="/host_home"
SANDBOX_HOME="/home/sandbox"
OC_SANDBOX_DIR="${HOST_HOME}/.oc-sandbox"
OH_SANDBOX_DIR="${OC_SANDBOX_DIR}/openhands"
OH_CONFIG_DIR="${SANDBOX_HOME}/.openhands"

mkdir -p "${OH_CONFIG_DIR}/conversations"

# 1. Copy OpenHands CLI config files from ~/.oc-sandbox/openhands into ~/.openhands
for cfg in agent_settings.json cli_config.json mcp.json settings.json; do
    if [ -f "${OH_SANDBOX_DIR}/${cfg}" ]; then
        cp -f "${OH_SANDBOX_DIR}/${cfg}" "${OH_CONFIG_DIR}/${cfg}"
    fi
done

# 2. Call the universal base init script (which symlinks dotfiles from config)
exec /usr/local/bin/sandbox-init.sh "$@"
