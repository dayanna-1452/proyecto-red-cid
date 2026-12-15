#!/usr/bin/env bash
# HU-12 / CC-17: copia los respaldos de facturación al RAIDZ y toma un snapshot.
# Instalado en srv-respaldo como /usr/local/bin/zfs_copia.sh (cron 02:15, root). Uso: sudo zfs_copia.sh [nombre]
set -euo pipefail
mkdir -p /zfs/respaldos/facturacion
rsync -a /respaldos/facturacion/ /zfs/respaldos/facturacion/
S="tanque/respaldos@${1:-$(date +%F_%H%M)}"
zfs snapshot "$S"
echo "Snapshot creado: $S"
logger -t ZFS-RESPALDO "Snapshot $S"
