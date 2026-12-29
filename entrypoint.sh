#!/bin/bash
set -e
echo "Starting 3x-ui"
PORT="${PORT:-2054}"
USERNAME="${XUI_USERNAME:-}"
PASSWORD="${XUI_PASSWORD:-}"
WEB_BASE_PATH="${WEB_BASE_PATH:-}"
echo "[INFO] Configuring panel on port: ${PORT}"
ARGS="-port ${PORT} -listenIP 0.0.0.0"
if [ -n "$USERNAME" ]; then ARGS="$ARGS -username ${USERNAME}"; fi
if [ -n "$PASSWORD" ]; then ARGS="$ARGS -password ${PASSWORD}"; fi
if [ -n "$WEB_BASE_PATH" ]; then ARGS="$ARGS -webBasePath ${WEB_BASE_PATH}"; fi
/app/x-ui setting $ARGS
export XUI_ENABLE_FAIL2BAN="${XUI_ENABLE_FAIL2BAN:-false}"
cat > /tmp/xray.json <<'EOF'
{"log":{"loglevel":"warning"},"inbounds":[{"tag":"xhttp","listen":"0.0.0.0","port":2053,"protocol":"vless","settings":{"clients":[{"id":"bdb159a5-99b1-436f-84e9-6fa7a8614514","email":"user"}],"decryption":"none"},"streamSettings":{"network":"xhttp","security":"none","xhttpSettings":{"path":"/xhttp","host":"3x-ui-panel.dockerfleet.app","mode":"auto"}},"sniffing":{"enabled":true,"destOverride":["http","tls","quic"]}}],"outbounds":[{"protocol":"freedom","tag":"direct"},{"protocol":"blackhole","tag":"blocked"}]}
EOF
X=$(find /app -maxdepth 3 -type f -name 'xray*' | head -1)
echo "[INFO] Xray binary: $X"
(while true; do "$X" run -c /tmp/xray.json; echo '[WARN] xray exited, restarting'; sleep 2; done) &
exec /app/DockerEntrypoint.sh
