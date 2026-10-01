#!/bin/bash
set -e

echo "================================================"
echo " Starting 3x-ui on Railway"
echo " Image: ghcr.io/mhsanaei/3x-ui"
echo "================================================"

# Dynamic port assigned by Railway (fallback to 2053)
PORT="${PORT:-2053}"
USERNAME="${XUI_USERNAME:-}"
PASSWORD="${XUI_PASSWORD:-}"
WEB_BASE_PATH="${WEB_BASE_PATH:-}"

echo "[INFO] Configuring panel on port: ${PORT}"

# Build parameters for x-ui setting
ARGS="-port ${PORT} -listenIP 0.0.0.0"

if [ -n "$USERNAME" ]; then
    echo "[INFO] Setting custom panel username..."
    ARGS="$ARGS -username ${USERNAME}"
fi

if [ -n "$PASSWORD" ]; then
    echo "[INFO] Setting custom panel password..."
    ARGS="$ARGS -password ${PASSWORD}"
fi

if [ -n "$WEB_BASE_PATH" ]; then
    echo "[INFO] Setting panel webBasePath: ${WEB_BASE_PATH}"
    ARGS="$ARGS -webBasePath ${WEB_BASE_PATH}"
fi

# Apply settings (initializes database if not existing)
/app/x-ui setting $ARGS

echo "[INFO] Panel configuration applied successfully."

# In cloud container environments without CAP_NET_ADMIN / NET_RAW privileges,
# Fail2ban fails to manage iptables. Disable it by default unless explicitly requested.
export XUI_ENABLE_FAIL2BAN="${XUI_ENABLE_FAIL2BAN:-false}"

# Hand over process execution to the official DockerEntrypoint
exec /app/DockerEntrypoint.sh
