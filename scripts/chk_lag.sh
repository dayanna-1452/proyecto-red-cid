#!/bin/sh
# Remate 4 / CC-25: retardo de la réplica PostgreSQL (srv-respaldo 5433); falla si no está recibiendo o si el retardo pasa de 60 s
# Instalado en srv-respaldo como /usr/local/bin/chk_lag.sh; lo ejecuta Monit (configs/monit/cid, servicio replica-retardo).
# Se conecta con el rol de solo lectura "monit" (pg_monitor) por socket local con peer map root -> monit:
# Monit corre con privilegios recortados y no puede usar runuser ("cannot set groups: Operation not permitted").
cd /tmp
R=$(/usr/bin/psql -X -h /var/run/postgresql -p 5433 -U monit -d postgres -Atc "SELECT CASE WHEN NOT EXISTS (SELECT 1 FROM pg_stat_wal_receiver WHERE status='streaming') THEN -1 WHEN pg_last_wal_receive_lsn() = pg_last_wal_replay_lsn() THEN 0 ELSE EXTRACT(EPOCH FROM now() - pg_last_xact_replay_timestamp())::int END" 2>&1)
case "$R" in
  ''|*[!0-9-]*) echo "retardo=sin-respuesta ($R)"; exit 1 ;;
esac
echo "retardo=${R}s"
[ "$R" -ge 0 ] && [ "$R" -le 60 ]
