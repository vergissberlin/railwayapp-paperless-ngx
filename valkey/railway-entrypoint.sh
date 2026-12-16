#!/bin/sh
# Password-protected Valkey broker for Paperless (task queue only, no persistence).
set -e
exec valkey-server --requirepass "$VALKEY_PASSWORD" --save "" --appendonly no
