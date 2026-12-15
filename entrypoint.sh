#!/bin/sh
set -eu

# Configure SOCKS5 mode
adguardvpn-cli config set-mode SOCKS
adguardvpn-cli config set-socks-host "${SOCKS_HOST}"
adguardvpn-cli config set-socks-port "${SOCKS_PORT}"

# Credentials are required when listening on non-localhost (such as 0.0.0.0)
if [ -n "${SOCKS_USER}" ] && [ -n "${SOCKS_PASS}" ]; then
  adguardvpn-cli config set-socks-username "${SOCKS_USER}"
  adguardvpn-cli config set-socks-password "${SOCKS_PASS}"
fi

# Ensure session exists before connecting
if ! adguardvpn-cli status >/dev/null 2>&1; then
  echo "Not logged in or VPN disconnected. Run 'docker exec -it <container_name> adguardvpn-cli login' if authentication is required."
fi

if [ -n "${VPN_LOCATION}" ]; then
  exec adguardvpn-cli connect -l "${VPN_LOCATION}" --no-fork -y -v
else
  exec adguardvpn-cli connect -f --no-fork -y -v
fi
