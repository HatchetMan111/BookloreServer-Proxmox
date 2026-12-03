#!/usr/bin/env bash

# Copyright (c) 2021-2026 tteck
# Author: tteck (tteckster)
# License: MIT | https://github.com/community-scripts/ProxmoxVE/raw/main/LICENSE
# Source: https://github.com/booklore-app/booklore

source /dev/stdin <<<"$FUNCTIONS_FILE_PATH"
color
verb_ip6
catch_errors
setting_up_container
network_check
update_os

APP="${APP:-BookLore}"

msg_info "Installing Dependencies"
$STD apt install -y curl openssl ca-certificates
msg_ok "Installed Dependencies"

msg_info "Installing Docker"
setup_docker
msg_ok "Installed Docker"

msg_info "Setting up ${APP}"
mkdir -p /opt/booklore/{data,books,bookdrop,config}
chown -R 1000:1000 /opt/booklore

DB_PASSWORD=$(openssl rand -hex 24)
ROOT_PASSWORD=$(openssl rand -hex 24)
BOOKLORE_PORT="${BOOKLORE_PORT:-6060}"
TZ_NAME="${TZ:-Europe/Berlin}"

cat >/opt/booklore/.env <<EOF
DB_PASSWORD=${DB_PASSWORD}
ROOT_PASSWORD=${ROOT_PASSWORD}
BOOKLORE_PORT=${BOOKLORE_PORT}
TZ=${TZ_NAME}
EOF
chmod 600 /opt/booklore/.env

cat >/opt/booklore/docker-compose.yml <<'EOF'
services:
  booklore:
    image: ghcr.io/booklore-app/booklore:latest
    container_name: booklore
    environment:
      - USER_ID=1000
      - GROUP_ID=1000
      - TZ=${TZ:-Europe/Berlin}
      - DATABASE_URL=jdbc:mariadb://mariadb:3306/booklore
      - DATABASE_USERNAME=booklore
      - DATABASE_PASSWORD=${DB_PASSWORD}
      - SWAGGER_ENABLED=false
    depends_on:
      mariadb:
        condition: service_healthy
    ports:
      - "${BOOKLORE_PORT:-6060}:6060"
    volumes:
      - ./data:/app/data
      - ./books:/books
      - ./bookdrop:/bookdrop
    healthcheck:
      test: wget -q -O - http://localhost:6060/api/v1/healthcheck
      interval: 60s
      retries: 5
      start_period: 60s
      timeout: 10s
    restart: unless-stopped

  mariadb:
    image: lscr.io/linuxserver/mariadb:11.4.8
    container_name: mariadb
    environment:
      - PUID=1000
      - PGID=1000
      - TZ=${TZ:-Europe/Berlin}
      - MYSQL_ROOT_PASSWORD=${ROOT_PASSWORD}
      - MYSQL_DATABASE=booklore
      - MYSQL_USER=booklore
      - MYSQL_PASSWORD=${DB_PASSWORD}
    volumes:
      - ./config:/config
    healthcheck:
      test: ["CMD", "mariadb-admin", "ping", "-h", "localhost"]
      interval: 5s
      timeout: 5s
      retries: 10
    restart: unless-stopped
EOF

msg_info "Starting containers (first run downloads images)"
$STD docker compose -f /opt/booklore/docker-compose.yml up -d
msg_ok "Started ${APP}"

msg_info "Waiting for ${APP} to become healthy"
for i in {1..60}; do
  if curl -fsS "http://localhost:${BOOKLORE_PORT}/api/v1/healthcheck" >/dev/null 2>&1; then
    msg_ok "${APP} is responding"
    break
  fi
  sleep 5
done
msg_ok "Setup ${APP}"

motd_ssh
customize
cleanup_lxc