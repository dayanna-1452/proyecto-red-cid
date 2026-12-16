#!/usr/bin/env bash
# CC-23 (HU-12): réplica cifrada (envío raw) de tanque/respaldos a srv-bd; srv-bd guarda la copia sin la llave.
# Instalado en srv-respaldo como /usr/local/bin/zfs_replica.sh (chmod 700, cron 02:30, root).
set -euo pipefail
ORIG=tanque/respaldos
DEST=destino/copias/respaldos
SSH="ssh -i /root/.ssh/replica_zfs -o BatchMode=yes replica@192.168.20.20"
MSG=""
PRIMERO=$(zfs list -H -t snapshot -o name -s createtxg "$ORIG" | head -1)
ULTIMO=$(zfs list -H -t snapshot -o name -s createtxg "$ORIG" | tail -1)
[ -n "$ULTIMO" ] || { echo "No hay snapshots en $ORIG"; exit 1; }
REMOTO=$($SSH /usr/sbin/zfs list -H -t snapshot -o name -s createtxg "$DEST" 2>/dev/null | tail -1 | cut -d@ -f2) || REMOTO=""
if [ -z "$REMOTO" ]; then
  zfs send -w "$PRIMERO" | $SSH /usr/sbin/zfs receive -u "$DEST"
  MSG="completa $PRIMERO"; REMOTO=${PRIMERO#*@}
fi
if [ "$REMOTO" != "${ULTIMO#*@}" ]; then
  zfs send -w -I "@$REMOTO" "$ULTIMO" | $SSH /usr/sbin/zfs receive -u "$DEST"
  MSG="${MSG:+$MSG + }incremental @$REMOTO -> $ULTIMO"
fi
MSG=${MSG:-"sin cambios (ya estaba $ULTIMO)"}
echo "$(date -u '+%F %T') Replica a srv-bd: $MSG"
logger -t ZFS-REPLICA "Replica a srv-bd: $MSG"
