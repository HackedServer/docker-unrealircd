FROM debian:bookworm-slim

RUN apt-get update && apt-get install -y \
    curl build-essential libssl-dev libpcre2-dev pkg-config \
    libargon2-dev libsodium-dev libcurl4-openssl-dev \
    && rm -rf /var/lib/apt/lists/*

RUN useradd -m -d /home/ircd ircd
USER ircd

ARG UNREALIRCD_URL
ARG UNREALIRCD_MODULES=""
RUN curl -fsSL "$UNREALIRCD_URL" -o /tmp/unrealircd.tar.gz && \
    tar -xzf /tmp/unrealircd.tar.gz -C /tmp && \
    cd /tmp/unrealircd-* && \
    ./Config -nointro && \
    make && make install && \
    (set -f; cd /home/ircd/unrealircd && \
        for module in $UNREALIRCD_MODULES; do \
            ./unrealircd module install "$module" || exit 1; \
            if [ ! -s "modules/$module.so" ]; then \
                printf 'Module was not installed: %s\n' "$module" >&2; \
                exit 1; \
            fi; \
        done) && \
    rm -rf /tmp/unrealircd*
WORKDIR /home/ircd/unrealircd

COPY --chown=ircd:ircd entrypoint.sh ./entrypoint.sh
RUN chmod +x entrypoint.sh

ENTRYPOINT ["./entrypoint.sh"]
CMD ["start"]
