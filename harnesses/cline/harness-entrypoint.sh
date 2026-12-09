#!/usr/bin/env bash
set -e

HOST_HOME="/host_home"
SANDBOX_HOME="/home/sandbox"
OC_SANDBOX_DIR="${HOST_HOME}/.oc-sandbox"
CLINE_SANDBOX_DIR="${OC_SANDBOX_DIR}/cline"
CLINE_CONFIG_DIR="${SANDBOX_HOME}/.cline"

mkdir -p "${CLINE_CONFIG_DIR}"

# 1. Symlink Cline subdirectories (rules, skills) if present
for subdir in rules skills; do
    if [ -d "${CLINE_SANDBOX_DIR}/${subdir}" ]; then
        rm -rf "${CLINE_CONFIG_DIR:?}/${subdir:?}"
        ln -s "${CLINE_SANDBOX_DIR}/${subdir}" "${CLINE_CONFIG_DIR}/${subdir}"
    fi
done

# 2. Call the universal base init script (which symlinks dotfiles from config)
exec /usr/local/bin/sandbox-init.sh "$@"
