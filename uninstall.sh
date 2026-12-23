#!/usr/bin/env bash
set -euo pipefail

LOCAL_QML_ROOT="${HOME}/.local/lib/qt6/qml"
DEST_DIR="${LOCAL_QML_ROOT}/org/kde/plasma/workspace/osd"
ENV_FILE="${HOME}/.config/environment.d/10-qml.conf"
PLASMA_ENV_FILE="${HOME}/.config/plasma-workspace/env/qml.sh"

echo "==> Uninstalling Minimal Breeze OSD..."

if [ -d "${DEST_DIR}" ]; then
    rm -rf "${DEST_DIR}"
    echo "==> Removed ${DEST_DIR}"
fi

if [ -f "${PLASMA_ENV_FILE}" ]; then
    rm -f "${PLASMA_ENV_FILE}"
    echo "==> Removed ${PLASMA_ENV_FILE}"
fi

if [ -f "${ENV_FILE}" ]; then
    sed -i '\|\.local/lib/qt6/qml|d' "${ENV_FILE}"
    if [ ! -s "${ENV_FILE}" ]; then
        rm -f "${ENV_FILE}"
        echo "==> Removed empty ${ENV_FILE}"
    else
        echo "==> Cleaned QML2_IMPORT_PATH entry from ${ENV_FILE}"
    fi
fi

CURRENT_QML_PATH="$(systemctl --user show-environment 2>/dev/null | sed -n 's/^QML2_IMPORT_PATH=//p' || true)"
if [ -n "${CURRENT_QML_PATH}" ]; then
    CLEANED_QML_PATH="$(printf '%s' "${CURRENT_QML_PATH}" | tr ':' '\n' | grep -vxF "${LOCAL_QML_ROOT}" | paste -sd: - || true)"
    if [ -n "${CLEANED_QML_PATH}" ]; then
        systemctl --user set-environment "QML2_IMPORT_PATH=${CLEANED_QML_PATH}" 2>/dev/null || true
    else
        systemctl --user unset-environment QML2_IMPORT_PATH 2>/dev/null || true
    fi
fi

echo "==> Restarting Plasma Shell..."
systemctl --user restart plasma-plasmashell.service 2>/dev/null || true

echo "==> Restored stock KDE Plasma OSD successfully."
