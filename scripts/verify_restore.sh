#!/usr/bin/env bash
# CP-11 (HU-02): restaurar en VM AISLADA, medir RTO y validar hash y registros.
# Uso: ./verify_restore.sh /ruta/facturacion_AAAA-MM-DD_HHMM.dump
set -euo pipefail
F=$1; ini=$(date +%s); echo "Inicio: $(date '+%F %T')"
echo "== Verificación de hash =="; sha256sum -c "$F.sha256"
createdb facturacion_restore
pg_restore -d facturacion_restore "$F"
fin=$(date +%s); echo "Fin: $(date '+%F %T')"
echo "RTO medido: $(( (fin-ini)/60 )) min $(( (fin-ini)%60 )) s (umbral ≤ 60 min)"
echo "Antigüedad del respaldo (RPO): $(( ($(date +%s) - $(stat -c %Y "$F"))/3600 )) h (umbral ≤ 24 h)"
echo "Registros en facturas restauradas:"; psql -d facturacion_restore -tAc "SELECT count(*) FROM facturas;"
