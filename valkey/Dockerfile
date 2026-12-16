# Thin wrapper so Renovate can track the Valkey version in this repo.
FROM valkey/valkey:9.2.2-alpine

# Password-protected broker. The shell form expands VALKEY_PASSWORD at runtime.
CMD ["sh", "-c", "exec valkey-server --requirepass "$VALKEY_PASSWORD" --save "" --appendonly no"]
