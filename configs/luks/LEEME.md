# Cifrado en reposo con LUKS2 (HU-20 / CC-13, aplicado el 2026-12-14)

Las llaves (`/etc/cryptsetup-keys.d/*.key`, 512 bytes aleatorios, permisos 600) y las frases de recuperación (`luksAddKey`) **no se versionan**.

## srv-bd (192.168.20.20) – datos de PostgreSQL
- Disco nuevo `/dev/sdb` (20 GB) → `cryptsetup luksFormat --type luks2` con `/etc/cryptsetup-keys.d/pgdata.key`.
- `/etc/crypttab`: `pgdata UUID=<uuid de /dev/sdb> /etc/cryptsetup-keys.d/pgdata.key luks`
- `/etc/fstab`: `/dev/mapper/pgdata /var/lib/postgresql ext4 defaults,nofail 0 2`
- Datos copiados con PostgreSQL detenido (`rsync -aHAX`), comprobado tras reinicio; la copia sin cifrar se borró. `data_checksums = on`.

## srv-respaldo (192.168.20.30) – respaldos y réplica
- Disco nuevo `/dev/sdb` (5,9 GB) → LUKS2 con `/etc/cryptsetup-keys.d/respaldos.key`.
- `/etc/crypttab`: `respaldos UUID=<uuid de /dev/sdb> /etc/cryptsetup-keys.d/respaldos.key luks`
- `/etc/fstab`: `/dev/mapper/respaldos /respaldos ext4 defaults,nofail 0 2`
- Contiene `/respaldos/facturacion` (HU-08) y `/respaldos/pg-replica` (réplica de HU-17). Se borró la base `facturacion_restore` de HU-02, que estaba en el disco del sistema.

## Prueba (CP-12)
`lsblk -f /dev/sdb`, `cryptsetup luksDump /dev/sdb` y búsqueda de texto conocido sin llave (`/dev/sdb`, debe dar 0) y con llave (`/dev/mapper/...`, mayor que 0).

**Límite conocido:** el archivo de llave está en el disco del sistema de cada VM para que arranquen sin intervención; protege el disco de datos o una copia de él robados por separado, no la VM completa.
