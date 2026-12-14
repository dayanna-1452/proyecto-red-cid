#!/usr/bin/env bash
# HU-08 / CC-10: respaldo diario de facturación con hash SHA-256, ejecutado en srv-respaldo (192.168.20.30, simula Cali).
# Instalado en /usr/local/bin/backup_pg.sh; cron: /etc/cron.d/backup_pg (02:00). Credenciales en ~/.pgpass (no en el repo).
set -euo pipefail
DEST=/respaldos/facturacion; F=$DEST/facturacion_$(date +%F_%H%M).dump
mkdir -p "$DEST"
pg_dump -h 192.168.20.20 -U respaldo -Fc facturacion -f "$F"
sha256sum "$F" > "$F.sha256"
echo "Respaldo: $F"; cat "$F.sha256"
logger -t BACKUP-PG "Respaldo OK: $F"
