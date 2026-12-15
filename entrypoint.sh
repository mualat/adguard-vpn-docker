#!/bin/sh
set -eu

SOCKS_HOST="${SOCKS_HOST:-0.0.0.0}"
SOCKS_PORT="${SOCKS_PORT:-1080}"
SOCKS_USER="${SOCKS_USER:-}"
SOCKS_PASS="${SOCKS_PASS:-}"
VPN_LOCATION="${VPN_LOCATION:-}"

# Set credentials first when binding to a non-localhost address
if [ "${SOCKS_HOST}" != "127.0.0.1" ] && [ "${SOCKS_HOST}" != "localhost" ]; then
  if [ -z "${SOCKS_USER}" ] || [ -z "${SOCKS_PASS}" ]; then
    echo "Error: SOCKS_USER and SOCKS_PASS are required when SOCKS_HOST is ${SOCKS_HOST}." >&2
    exit 1
  fi
  adguardvpn-cli config set-socks-username "${SOCKS_USER}" >/dev/null
  adguardvpn-cli config set-socks-password "${SOCKS_PASS}" >/dev/null
fi

# Configure SOCKS5 mode and listener
adguardvpn-cli config set-mode SOCKS >/dev/null
adguardvpn-cli config set-socks-host "${SOCKS_HOST}" >/dev/null
adguardvpn-cli config set-socks-port "${SOCKS_PORT}" >/dev/null

# Ensure session exists before connecting
if ! adguardvpn-cli status >/dev/null 2>&1; then
  echo "Not logged in yet. Run: docker exec -it <container_name> adguardvpn-cli login"
fi

if [ -n "${VPN_LOCATION}" ]; then
  exec adguardvpn-cli connect -l "${VPN_LOCATION}" --no-fork -y -v
else
  exec adguardvpn-cli connect -f --no-fork -y -v
fi
