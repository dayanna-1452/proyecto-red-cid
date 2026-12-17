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

# Failover: promover la réplica (HU-18 / CC-15, probado el 2026-12-15)

## Procedimiento ante la caída de srv-bd
1. Confirmar que srv-bd no da servicio (el script lo comprueba con `pg_isready` y se detiene si el primario responde, para evitar dos primarios).
2. En srv-respaldo: `sudo promover_replica.sh` (scripts/promover_replica.sh). Promueve con `pg_promote`, verifica `pg_is_in_recovery() = f`, hace una escritura de prueba, comprueba la última transacción confirmada y mide la duración.
3. Redirigir las aplicaciones a 192.168.20.30:5433 (en el laboratorio el portal sigue apuntando a srv-bd; queda como paso manual documentado: listen_addresses, pg_hba para 192.168.30.11/12 y regla DMZ → 192.168.20.30:5433 en fw-bun).

## Vuelta a la normalidad (failback usado en el laboratorio)
1. srv-respaldo: `sudo pg_ctlcluster 18 replica stop` (siempre primero: nunca dos primarios).
2. srv-bd: `sudo systemctl start postgresql@18-main` y `SELECT pg_drop_replication_slot('replica_respaldo');`
3. srv-respaldo: vaciar /respaldos/pg-replica, `pg_basebackup -R -X stream -C -S replica_respaldo`, `pg_ctlcluster 18 replica start`.
Las escrituras hechas en la réplica promovida se descartan con este método; en producción se usaría `pg_rewind` para invertir los papeles sin perderlas.

## Notas
- En Ubuntu 26.04 `systemctl stop postgresql` no detuvo el clúster; se usa la unidad `postgresql@18-main`.
- Tras un reinicio de srv-respaldo la réplica quedaba en `down` porque arrancaba antes de montar /respaldos (LUKS). Corregido con configs/postgresql/systemd/montaje.conf (`RequiresMountsFor=/respaldos`).
- Las secuencias se replican por bloques: tras la promoción el siguiente id puede saltar (535); no hay pérdida de datos.

## Prueba (CP-14) – resultado
Falla 16:13:10 UTC → escrituras aceptadas 16:14:31 UTC: 81 s (umbral 5 min). Factura 502 confirmada antes de la falla presente; 503 registros tras la escritura de prueba. Evidencia EV-14.

# Monitoreo del retardo (Remate 4 / CC-25, 2026-12-17)
- srv-bd: `CREATE ROLE monit LOGIN; GRANT pg_monitor TO monit;` (sin contraseña; solo lectura de estadísticas; se replica a srv-respaldo).
- srv-respaldo, réplica 18/replica: `pg_ident.conf` → `monit   root   monit`; `pg_hba.conf` (primera línea local) → `local   postgres   monit   peer map=monit`.
- `scripts/chk_lag.sh` + servicio Monit `replica-retardo`: alerta si la réplica deja de recibir o si va más de 60 s atrás.
- Prueba (CP-28): `pg_wal_replay_pause()` + escritura en srv-bd → alerta "retardo=189s" (22:10 hora Colombia); `pg_wal_replay_resume()` → recuperación "retardo=0s" (22:12). Evidencia EV-27.
