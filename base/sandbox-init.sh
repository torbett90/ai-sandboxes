#!/usr/bin/env bash
set -e

HOST_HOME="/host_home"
SANDBOX_HOME="/home/sandbox"
SANDBOX_CTRL_DIR="${HOST_HOME}/${SANDBOX_DIR_NAME:-.oc-sandbox}"

SYMLINK_FILES=()
SYNC_FILES=()

# Process SYMLINK_FILES and SYNC_FILES from the host sandbox config
if [ -f "${SANDBOX_CTRL_DIR}/config" ]; then
    # shellcheck disable=SC1091
    source "${SANDBOX_CTRL_DIR}/config"

    # Symlink specified files/folders from read-only /host_home into /home/sandbox
    for item in "${SYMLINK_FILES[@]}"; do
        src="${HOST_HOME}/${item}"
        dest="${SANDBOX_HOME}/${item}"
        if [ -e "${src}" ]; then
            mkdir -p "$(dirname "${dest}")"
            rm -rf "${dest:?}"
            ln -s "${src}" "${dest}"
        fi
    done

    # Copy specified files/folders into /home/sandbox
    for item in "${SYNC_FILES[@]}"; do
        src="${HOST_HOME}/${item}"
        dest="${SANDBOX_HOME}/${item}"
        if [ -e "${src}" ]; then
            mkdir -p "$(dirname "${dest}")"
            cp -rf "${src}" "${dest}"
        fi
    done
fi

# Ensure SSH keys, config, and known_hosts from /host_home/.ssh are accessible
# unless ~/.ssh was already symlinked wholesale via SYMLINK_FILES.
if [ -d "${HOST_HOME}/.ssh" ] && [ ! -L "${SANDBOX_HOME}/.ssh" ]; then
    mkdir -p "${SANDBOX_HOME}/.ssh"
    chmod 700 "${SANDBOX_HOME}/.ssh"
    for ssh_file in "${HOST_HOME}/.ssh/"*; do
        [ -e "${ssh_file}" ] || continue
        base_name="$(basename "${ssh_file}")"
        case "${base_name}" in
            authorized_keys|*.old)
                continue
                ;;
        esac
        if [ -f "${ssh_file}" ]; then
            dest="${SANDBOX_HOME}/.ssh/${base_name}"
            if [ ! -e "${dest}" ] || [ -L "${dest}" ]; then
                ln -sf "${ssh_file}" "${dest}"
            fi
        fi
    done
fi

# Hand off to the harness-specific command
exec "$@"
