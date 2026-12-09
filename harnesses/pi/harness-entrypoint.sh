#!/usr/bin/env bash
set -e

HOST_HOME="/host_home"
SANDBOX_HOME="/home/sandbox"
OC_SANDBOX_DIR="${HOST_HOME}/.oc-sandbox"
PI_SANDBOX_DIR="${OC_SANDBOX_DIR}/pi"
PI_AGENT_DIR="${SANDBOX_HOME}/.pi/agent"

mkdir -p "${PI_AGENT_DIR}"

# 1. Copy Pi config and instructions from ~/.oc-sandbox/pi (or shared AGENTS.md)
for cfg in settings.json models.json keybindings.json AGENTS.md; do
    if [ -f "${PI_SANDBOX_DIR}/${cfg}" ]; then
        cp -f "${PI_SANDBOX_DIR}/${cfg}" "${PI_AGENT_DIR}/${cfg}"
    elif [ "${cfg}" = "AGENTS.md" ] && [ -f "${OC_SANDBOX_DIR}/AGENTS.md" ]; then
        cp -f "${OC_SANDBOX_DIR}/AGENTS.md" "${PI_AGENT_DIR}/AGENTS.md"
    fi
done

# 2. Symlink Pi subdirectories (skills, extensions, prompts, themes) if present
for subdir in skills extensions prompts themes; do
    if [ -d "${PI_SANDBOX_DIR}/${subdir}" ]; then
        rm -rf "${PI_AGENT_DIR:?}/${subdir:?}"
        ln -s "${PI_SANDBOX_DIR}/${subdir}" "${PI_AGENT_DIR}/${subdir}"
    elif [ "${subdir}" = "skills" ] && [ -d "${OC_SANDBOX_DIR}/skills" ]; then
        rm -rf "${PI_AGENT_DIR}/skills"
        ln -s "${OC_SANDBOX_DIR}/skills" "${PI_AGENT_DIR}/skills"
    fi
done

# 3. Call the universal base init script (which symlinks dotfiles from config)
exec /usr/local/bin/sandbox-init.sh "$@"
