#!/usr/bin/env bash
# HU-18 / CC-15: promover la réplica de srv-respaldo (18/replica, puerto 5433) a primario.
# Instalado en srv-respaldo como /usr/local/bin/promover_replica.sh. Uso: sudo promover_replica.sh
set -euo pipefail
q() { runuser -u postgres -- psql -p 5433 -d facturacion -X -At -c "$1"; }
INICIO=$(date +%s)
echo "Inicio del procedimiento: $(date -u '+%F %T') UTC"
if pg_isready -h 192.168.20.20 -p 5432 -t 3 >/dev/null 2>&1; then
  echo "ALTO: el primario 192.168.20.20 sigue respondiendo. No se promueve (evita dos primarios)."
  exit 1
fi
echo "1) Primario 192.168.20.20 sin respuesta: se promueve la replica"
echo "   pg_promote: $(q 'SELECT pg_promote(true, 60);')"
echo "2) En recuperacion (f = ya es primario): $(q 'SELECT pg_is_in_recovery();')"
echo "3) Escritura de prueba: $(q "INSERT INTO facturas (cliente, valor) VALUES ('Escritura tras failover HU-18', 1) RETURNING id || ' | ' || cliente;")"
echo "4) Factura confirmada antes de la falla: $(q "SELECT id || ' | ' || cliente FROM facturas WHERE cliente = 'Antes de la falla HU-18';")"
echo "5) Total de facturas: $(q 'SELECT count(*) FROM facturas;')"
FIN=$(date +%s)
echo "Fin: $(date -u '+%F %T') UTC. Duracion del procedimiento: $((FIN-INICIO)) s"
logger -t FAILOVER-PG "Replica promovida en $((FIN-INICIO)) s"
