FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive \
    USER=root \
    VPN_LOCATION="" \
    SOCKS_HOST="0.0.0.0" \
    SOCKS_PORT="1080" \
    SOCKS_USER="" \
    SOCKS_PASS=""

RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates \
    curl \
    gnupg \
    && curl -fsSL https://raw.githubusercontent.com/AdguardTeam/AdGuardVPNCLI/HEAD/scripts/release/install.sh | sh -s -- -v -a y \
    && if [ ! -e /usr/local/bin/adguardvpn-cli ] && [ -x /opt/adguardvpn_cli/adguardvpn-cli ]; then \
         ln -sf /opt/adguardvpn_cli/adguardvpn-cli /usr/local/bin/adguardvpn-cli; \
       fi \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

COPY entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod +x /usr/local/bin/entrypoint.sh

EXPOSE 1080

ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
