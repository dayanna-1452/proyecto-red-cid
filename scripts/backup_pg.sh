#!/usr/bin/env bash
# HU-08 / CC-10: respaldo diario de facturación con hash. Credenciales en ~/.pgpass (no en el repo).
set -euo pipefail
DEST=/mnt/backup/facturacion; F=$DEST/facturacion_$(date +%F_%H%M).dump
mkdir -p $DEST
pg_dump -h 192.168.20.20 -U respaldo -Fc facturacion -f "$F"
sha256sum "$F" > "$F.sha256"
echo "Respaldo: $F"; cat "$F.sha256"
