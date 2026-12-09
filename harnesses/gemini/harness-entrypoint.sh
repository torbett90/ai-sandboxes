#!/usr/bin/env bash
set -e

HOST_HOME="/host_home"
SANDBOX_HOME="/home/sandbox"
OC_SANDBOX_DIR="${HOST_HOME}/.oc-sandbox"
GEMINI_SANDBOX_DIR="${OC_SANDBOX_DIR}/gemini"
GEMINI_CONFIG_DIR="${SANDBOX_HOME}/.gemini"

mkdir -p "${GEMINI_CONFIG_DIR}"

# 1. Copy Gemini CLI config and instructions from ~/.oc-sandbox/gemini
for cfg in settings.json GEMINI.md; do
    if [ -f "${GEMINI_SANDBOX_DIR}/${cfg}" ]; then
        cp -f "${GEMINI_SANDBOX_DIR}/${cfg}" "${GEMINI_CONFIG_DIR}/${cfg}"
    fi
done

# 2. Symlink Gemini CLI subdirectories (skills, extensions) if present
for subdir in skills extensions; do
    if [ -d "${GEMINI_SANDBOX_DIR}/${subdir}" ]; then
        rm -rf "${GEMINI_CONFIG_DIR:?}/${subdir:?}"
        ln -s "${GEMINI_SANDBOX_DIR}/${subdir}" "${GEMINI_CONFIG_DIR}/${subdir}"
    fi
done

# 3. Call the universal base init script (which symlinks dotfiles from config)
exec /usr/local/bin/sandbox-init.sh "$@"
