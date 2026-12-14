#!/usr/bin/env bash
# CP-11 (HU-02): restaurar en ambiente AISLADO, medir RTO/RPO y validar hash y registros.
# Instalado en srv-respaldo como /usr/local/bin/verify_restore.sh (PostgreSQL local, solo localhost).
# Aislamiento: desconectar el cable de red de srv-respaldo en VirtualBox antes de ejecutarlo.
# Uso: sudo -u postgres verify_restore.sh /respaldos/facturacion/facturacion_AAAA-MM-DD_HHMM.dump
set -euo pipefail
F=$1; ini=$(date +%s); echo "Inicio: $(date '+%F %T %Z')"
echo "== Verificacion de hash =="; sha256sum -c "$F.sha256"
dropdb --if-exists facturacion_restore
createdb facturacion_restore
pg_restore --no-owner -d facturacion_restore "$F"
fin=$(date +%s); echo "Fin: $(date '+%F %T %Z')"
echo "RTO medido: $(( (fin-ini)/60 )) min $(( (fin-ini)%60 )) s (umbral <= 60 min)"
echo "Antiguedad del respaldo (RPO): $(( ($(date +%s) - $(stat -c %Y "$F"))/60 )) min (umbral <= 24 h)"
echo "Registros en facturas restauradas:"; psql -d facturacion_restore -tAc "SELECT count(*) FROM facturas;"
