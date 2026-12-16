# Thin wrapper so Renovate can track the Valkey version in this repo.
FROM valkey/valkey:9.2.2-alpine

COPY railway-entrypoint.sh /usr/local/bin/railway-entrypoint.sh
RUN chmod +x /usr/local/bin/railway-entrypoint.sh

ENTRYPOINT ["/usr/local/bin/railway-entrypoint.sh"]
