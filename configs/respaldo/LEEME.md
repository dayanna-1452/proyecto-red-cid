# srv-respaldo (192.168.20.30) – equipo de respaldo que simula la sede Cali

- Ubuntu Server 26.04.1, 1 CPU, disco de 25 GB (LVM, sin cifrado de disco completo), red interna `servidores`.
- Hora: chrony solo hacia fw-bun (`/etc/chrony/sources.d/fw-bun.sources` con `server 192.168.20.1 iburst prefer`; fuentes de Ubuntu desactivadas), como HU-14.
- Respaldo (HU-08 / CC-10): `scripts/backup_pg.sh` instalado en `/usr/local/bin/backup_pg.sh`, cron diario a las 02:00 (`backup_pg.cron`), copias en `/respaldos/facturacion/` con su `.sha256`.
- Credenciales del rol `respaldo` en `~/.pgpass` (permisos 600), fuera del repositorio.
