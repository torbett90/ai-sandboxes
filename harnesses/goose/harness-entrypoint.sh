#!/usr/bin/env bash
set -e

HOST_HOME="/host_home"
SANDBOX_HOME="/home/sandbox"
OC_SANDBOX_DIR="${HOST_HOME}/.oc-sandbox"
GOOSE_SANDBOX_DIR="${OC_SANDBOX_DIR}/goose"
HOST_GOOSE_CONFIG_DIR="${HOST_HOME}/.config/goose"
GOOSE_CONFIG_DIR="${SANDBOX_HOME}/.config/goose"

mkdir -p "${GOOSE_CONFIG_DIR}" "${SANDBOX_HOME}/.local/share/goose"

# 1. Seed Goose config from host ~/.config/goose on first run (without clobbering sandbox state)
for cfg in config.yaml profiles.yaml .goosehints secrets.yaml; do
    if [ ! -f "${GOOSE_CONFIG_DIR}/${cfg}" ] && [ -f "${HOST_GOOSE_CONFIG_DIR}/${cfg}" ]; then
        cp -f "${HOST_GOOSE_CONFIG_DIR}/${cfg}" "${GOOSE_CONFIG_DIR}/${cfg}"
    fi
done

for dir in custom_providers recipes; do
    if [ ! -d "${GOOSE_CONFIG_DIR}/${dir}" ] && [ -d "${HOST_GOOSE_CONFIG_DIR}/${dir}" ]; then
        cp -rf "${HOST_GOOSE_CONFIG_DIR}/${dir}" "${GOOSE_CONFIG_DIR}/${dir}"
    fi
done

# 2. Apply explicit sandbox overrides from ~/.oc-sandbox/goose
for cfg in config.yaml profiles.yaml .goosehints secrets.yaml; do
    if [ -f "${GOOSE_SANDBOX_DIR}/${cfg}" ]; then
        cp -f "${GOOSE_SANDBOX_DIR}/${cfg}" "${GOOSE_CONFIG_DIR}/${cfg}"
    fi
done

for dir in custom_providers recipes; do
    if [ -d "${GOOSE_SANDBOX_DIR}/${dir}" ]; then
        rm -rf "${GOOSE_CONFIG_DIR:?}/${dir:?}"
        cp -rf "${GOOSE_SANDBOX_DIR}/${dir}" "${GOOSE_CONFIG_DIR}/${dir}"
    fi
done

if [ -f "${GOOSE_SANDBOX_DIR}/serve.env" ]; then
    set -a
    # shellcheck disable=SC1091
    source "${GOOSE_SANDBOX_DIR}/serve.env"
    set +a
fi

# 3. Ensure GOOSE_SERVER__SECRET_KEY is configured when launching `goose serve`
if [ "${1:-}" = "goose" ] && [ "${2:-}" = "serve" ]; then
    UNAUTHENTICATED=0
    for arg in "$@"; do
        if [ "${arg}" = "--dangerously-unauthenticated" ]; then
            UNAUTHENTICATED=1
            break
        fi
    done

    if [ "${UNAUTHENTICATED}" -eq 0 ] && [ -z "${GOOSE_SERVER__SECRET_KEY:-}" ]; then
        SECRET_FILE="${GOOSE_SANDBOX_DIR}/secret_key"
        LOCAL_SECRET_FILE="${GOOSE_CONFIG_DIR}/serve_secret_key"

        if [ -s "${SECRET_FILE}" ]; then
            GOOSE_SERVER__SECRET_KEY="$(tr -d '[:space:]' < "${SECRET_FILE}")"
        elif [ -s "${LOCAL_SECRET_FILE}" ]; then
            GOOSE_SERVER__SECRET_KEY="$(tr -d '[:space:]' < "${LOCAL_SECRET_FILE}")"
        else
            GOOSE_SERVER__SECRET_KEY="$(python3 -c 'import secrets; print(secrets.token_hex(32))')"
            printf '%s\n' "${GOOSE_SERVER__SECRET_KEY}" > "${LOCAL_SECRET_FILE}"
            chmod 600 "${LOCAL_SECRET_FILE}"
            if [ -w "${OC_SANDBOX_DIR}" ]; then
                mkdir -p "${GOOSE_SANDBOX_DIR}"
                printf '%s\n' "${GOOSE_SERVER__SECRET_KEY}" > "${SECRET_FILE}"
                chmod 600 "${SECRET_FILE}"
            fi
        fi

        export GOOSE_SERVER__SECRET_KEY
        echo "🔑 Goose ACP Secret Key: ${GOOSE_SERVER__SECRET_KEY}"
        echo "   (Saved to ~/.oc-sandbox/goose/secret_key for reuse with Goose Desktop)"
    fi
fi

# 4. Call the universal base init script (which symlinks dotfiles from config)
exec /usr/local/bin/sandbox-init.sh "$@"
