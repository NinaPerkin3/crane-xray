#!/bin/sh
set -eu
# Crane Cloud terminates TLS at the edge (automatic HTTPS on 443 for the
# .renu-01.cranecloud.io domain) and forwards plain traffic to the container.
# xray listens on $PORT with WS and NO inner TLS; the client uses TLS to the
# Crane domain: VLESS + WS + TLS at the edge, WS-only inside.
UUID="${UUID:-}"
if [ -z "$UUID" ]; then
  UUID="$(cat /proc/sys/kernel/random/uuid)"
  echo "UUID env not set, generated: $UUID" >&2
fi
PORT="${PORT:-8080}"
WS_PATH="${WS_PATH:-/tk-rail}"
mkdir -p /etc/xray
cat > /etc/xray/config.json <<EOF
{
  "log": { "loglevel": "warning" },
  "inbounds": [
    {
      "port": $PORT,
      "protocol": "vless",
      "settings": {
        "clients": [{ "id": "$UUID", "flow": "" }],
        "decryption": "none"
      },
      "streamSettings": {
        "network": "ws",
        "wsSettings": { "path": "$WS_PATH" }
      }
    }
  ],
  "outbounds": [{ "protocol": "freedom", "tag": "direct" }]
}
EOF
exec xray run -c /etc/xray/config.json
