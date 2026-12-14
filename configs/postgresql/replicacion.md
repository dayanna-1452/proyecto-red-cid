# Replicación en streaming (HU-17 / CC-14, aplicada el 2026-12-14)

## Primario: srv-bd (192.168.20.20:5432)
- PostgreSQL 18 con `data_checksums = on` (activadas por defecto en PG 18) y datos en LUKS2 (HU-20).
- Rol: `CREATE ROLE replicador WITH REPLICATION LOGIN PASSWORD '<SECRETO>';`
- `pg_hba.conf`: `host replication replicador 192.168.20.30/32 scram-sha-256   # HU-17`
- Slot físico `replica_respaldo` (creado por pg_basebackup -C) para no perder WAL si la réplica se apaga.

## Réplica: srv-respaldo (192.168.20.30), instancia `18/replica` en el puerto 5433
- Datos en `/respaldos/pg-replica` (volumen LUKS2 de HU-20).
- Creada con `pg_createcluster 18 replica -p 5433 -d /respaldos/pg-replica`, vaciada y cargada con:
  `pg_basebackup -h 192.168.20.20 -U replicador -D /respaldos/pg-replica -R -X stream -C -S replica_respaldo -P`
  (`-R` deja `standby.signal` y `primary_conninfo` en `postgresql.auto.conf`).
- Requisito: el locale de la base (`es_ES.UTF-8`) debe existir en la réplica → `locale-gen es_ES.UTF-8`.
- La instancia `18/main` (5432, solo localhost) sigue siendo la del ambiente aislado de restauración (HU-02).

## Prueba (CP-13)
Primario: `SHOW data_checksums;` + `INSERT` de prueba + `SELECT client_addr, state, write_lag, flush_lag, replay_lag FROM pg_stat_replication;`
Réplica: `SELECT pg_is_in_recovery();` (t) + última factura + conteo igual al primario.
