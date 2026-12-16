# ZFS RAIDZ en srv-respaldo (HU-12 / CC-17, aplicado el 2026-12-15)

- Discos: tres VDI dinámicos de 20 GB (srv-respaldo_3, _5 y _6) en el controlador SATA; sda = sistema, sdb = LUKS de HU-20.
- Límite de caché: `/etc/modprobe.d/zfs.conf` → `options zfs zfs_arc_max=268435456` (256 MB; la VM tiene 2 GB).
- Pool: `zpool create -o ashift=12 -m none tanque raidz1 /dev/sdc /dev/sdd /dev/sde`, luego `zpool export` + `zpool import -d /dev/disk/by-id tanque` para nombrar los discos por número de serie (los nombres sdX cambian al retirar un disco).
- Dataset: `zfs create -o encryption=aes-256-gcm -o keyformat=raw -o keylocation=file:///etc/zfs/llaves/tanque.key -o compression=lz4 -o mountpoint=/zfs/respaldos tanque/respaldos`. La llave (32 bytes aleatorios, chmod 600) NO se versiona.
- Arranque: `zfs-llave-tanque.service` carga la llave antes de `zfs-mount.service`.
- Programación (`zfs-respaldo.cron`): copia + snapshot diario a las 02:15 (después del pg_dump de las 02:00) y scrub semanal los domingos 03:00.
- Scripts: scripts/zfs_copia.sh y scripts/zfs_verificar.sh.

## Limitaciones
- SMART: los discos virtuales de VirtualBox no lo exponen (`device lacks SMART capability`). En hardware real se habilitaría `smartd` con aviso; en el laboratorio la detección de corrupción la dan las sumas de verificación de ZFS y el scrub.
- zed (avisos de ZFS) no tiene correo configurado; las alertas se integran en el monitoreo de HU-13.
- Las copias en ZFS son una segunda copia en la misma VM: protege contra falla de un disco y borrado (snapshots), no contra la pérdida de toda la máquina. **Mitigado el 2026-12-16 (CC-23):** réplica cifrada diaria a srv-bd (LEEME-replica.md).
