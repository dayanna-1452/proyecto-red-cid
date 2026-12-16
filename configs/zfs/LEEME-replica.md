# Réplica ZFS de los respaldos en srv-bd (CC-23, amplía HU-12; aplicado el 2026-12-16)

Objetivo: que los respaldos no dependan de una sola máquina. srv-respaldo envía cada noche sus snapshots de `tanque/respaldos` a un disco propio de srv-bd.

## srv-bd (destino)
- Disco nuevo de 10 GB (`srv-bd_zfs.vdi`, SATA). `zfsutils-linux` con caché limitada a 128 MB (`/etc/modprobe.d/zfs.conf`: `options zfs zfs_arc_max=134217728`) para no quitar memoria a PostgreSQL.
- Pool: `zpool create -o ashift=12 -m none destino /dev/sdb`, luego `zpool export` + `zpool import -d /dev/disk/by-id destino`.
- `zfs create -o mountpoint=none destino/copias`
- Usuario sin contraseña `replica` con permisos delegados **solo para recibir**: `zfs allow -u replica create,receive,mount,userprop destino/copias` (sin `destroy`, `rollback` ni `release`).
- `/home/replica/.ssh/authorized_keys` (600): `from="192.168.20.30",no-pty,no-port-forwarding,no-agent-forwarding,no-X11-forwarding ssh-ed25519 … replica-zfs srv-respaldo` → la llave solo sirve desde srv-respaldo y no abre consola.

## srv-respaldo (origen)
- Llave `/root/.ssh/replica_zfs` (ed25519, sin frase, solo root; NO se versiona).
- `/usr/local/bin/zfs_replica.sh` (scripts/zfs_replica.sh): primera vez envío completo del snapshot más antiguo y luego incremental (`zfs send -w -I`) hasta el más reciente; registra en `/var/log/zfs_replica.log` y en syslog (`ZFS-REPLICA`).
- `/etc/cron.d/zfs-replica` (configs/zfs/zfs-replica.cron): 02:30, después de la copia + snapshot de las 02:15.

## Controles
- **Confidencialidad:** envío *raw* (`-w`): los bloques viajan y se guardan cifrados con AES-256-GCM; en srv-bd `keystatus unavailable` (no tiene la llave). Para leerlos hay que devolverlos a un equipo con la llave (`zfs send` desde srv-bd + `zfs load-key`).
- **Integridad:** el `guid` del snapshot es igual en origen y destino; ZFS verifica cada bloque con sumas de verificación al recibir.
- **Inmutabilidad:** el usuario `replica` no puede borrar (`permission denied`); los snapshots que deben conservarse se protegen con `zfs hold inmutable` (ni root los borra sin `zfs release` deliberado).

## Limitaciones
- srv-bd está en la misma sede y el mismo anfitrión: protege contra la pérdida de srv-respaldo, no contra la pérdida del anfitrión (la copia fuera de sede real sería otra ubicación o la nube).
- Sin `-F` en la recepción: si se borran en el origen snapshots ya replicados, la cadena incremental sigue desde el último común; los holds no impiden recibir nuevos snapshots.
