#!/bin/bash
set -euo pipefail

# Маркер: не запускать повторно при перезагрузке
MARKER="/opt/3xui/.provisioned"
if [ -f "$MARKER" ]; then
  echo "Already provisioned, skipping."
  exit 0
fi

export DEBIAN_FRONTEND=noninteractive

# ─── Пакеты ───────────────────────────────────────────────────────────────────
apt-get update
apt-get install -y ca-certificates curl gnupg openssl sqlite3 ufw

# ─── Docker ────────────────────────────────────────────────────────────────────
install -m 0755 -d /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/debian/gpg -o /etc/apt/keyrings/docker.asc
chmod a+r /etc/apt/keyrings/docker.asc
echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] \
  https://download.docker.com/linux/debian $(. /etc/os-release && echo "$VERSION_CODENAME") stable" \
  > /etc/apt/sources.list.d/docker.list
apt-get update
apt-get install -y docker-ce docker-ce-cli containerd.io docker-compose-plugin

# ─── docker-compose.yml ───────────────────────────────────────────────────────
mkdir -p /opt/3xui/cert /opt/3xui/db
cat > /opt/3xui/docker-compose.yml <<'COMPOSE'
services:
  3x-ui:
    image: ghcr.io/mhsanaei/3x-ui:latest
    container_name: 3x-ui
    restart: unless-stopped
    network_mode: host
    volumes:
      - ./db:/etc/x-ui
      - ./cert:/root/cert
    environment:
      - XRAY_VMESS_AEAD_FORCED=false
COMPOSE

# ─── Self-signed TLS сертификат ───────────────────────────────────────────────
openssl req -x509 -newkey ec -pkeyopt ec_paramgen_curve:prime256v1 \
  -nodes -days 3650 \
  -keyout /opt/3xui/cert/panel.key \
  -out /opt/3xui/cert/panel.crt \
  -subj "/CN=vpn-panel"

# ─── Запуск 3x-ui ─────────────────────────────────────────────────────────────
cd /opt/3xui && docker compose up -d

# Ждём пока 3x-ui полностью запустится
for i in $(seq 1 30); do
  docker exec 3x-ui /app/x-ui setting -show 2>/dev/null && break
  sleep 2
done

# Настраиваем креды, порт и TLS через CLI внутри контейнера
docker exec 3x-ui /app/x-ui setting -username "${panel_user}" -password "${panel_pass}"
docker exec 3x-ui /app/x-ui setting -port "${panel_port}"
docker exec 3x-ui /app/x-ui setting -webCertFile /root/cert/panel.crt -webKeyFile /root/cert/panel.key

docker restart 3x-ui

# ─── UFW ───────────────────────────────────────────────────────────────────────
ufw --force enable
ufw allow 22/tcp
ufw allow 80/tcp
ufw allow 443/tcp
ufw allow ${panel_port}/tcp
ufw allow ${vless_port}/tcp
ufw allow ${vless_port}/udp
ufw reload

# ─── Готово ────────────────────────────────────────────────────────────────────
touch "$MARKER"
echo "=== VPN provisioning complete ==="
