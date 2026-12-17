# Usuarios nominales, roles y mínimo privilegio (Remates 2 y 3 / CC-26, 2026-12-17)

## Cuentas del sistema operativo
| Cuenta | Dónde | Para qué | Acceso | Privilegio |
|---|---|---|---|---|
| **kescobar** (Karent Dayanna Escobar Arroyo) | las 8 máquinas | administración nominal: cada acción queda a su nombre en el journal y el registro central | SSH solo con llave ed25519 (`id_kescobar`), desde la VPN de gestión con doble factor | grupo `sudo` con contraseña propia |
| administrador | las 8 máquinas | cuenta de emergencia (*break-glass*) | **solo consola de VirtualBox** (`DenyUsers administrador root`) | sudo |
| root | todas | — | sin acceso por SSH (`PermitRootLogin no`) | — |
| replica | srv-bd | recibir la réplica ZFS | llave restringida `from="192.168.20.30",no-pty,…` | `zfs allow create,receive,mount,userprop` (sin destroy) |
| usuario1, usuario2 | srv-correo | buzones de correo | SMTP 587 con TLS y AUTH, IMAPS 993 | sin sudo |

## Roles de PostgreSQL
| Rol | Privilegio | Acceso |
|---|---|---|
| postgres | superusuario | solo local (peer) |
| respaldo | `pg_read_all_data` (solo lectura) en facturacion | hostssl desde srv-respaldo |
| replicador | REPLICATION | hostssl desde srv-respaldo |
| monit | `pg_monitor` (solo estadísticas) | solo socket local en la réplica, peer map root → monit |

## Controles de acceso
- `/etc/ssh/sshd_config.d/10-cid.conf` (configs/ssh/10-cid.conf): sin contraseñas, sin root, sin administrador, 3 intentos, 30 s para autenticarse.
- fail2ban (configs/fail2ban): sshd en srv-bd, fw-bun y srv-correo; postfix-sasl en srv-correo; 5 fallos en 10 min → bloqueo de 10 min con nftables; la red de la VPN de gestión (192.168.99.0/24) no se bloquea.
- Lynis (srv-bd) antes y después como evidencia del endurecimiento (EV-30).

## Incidencias
- En srv-bd el primer C2 no creó el usuario (falló el `sudo -v` inicial y no se ejecutó el resto); se repitió por partes.
- Al instalar Lynis se instaló fail2ban con la jaula sshd activa por defecto: los intentos con contraseña de la prueba bloquearon la IP de la VPN (192.168.99.2) durante 10 min. Se agregó `ignoreip` para la red de gestión.
- La llave se guardó primero con el nombre `n` (respuesta a la pregunta de la ruta); se movió a `~/.ssh/id_kescobar` y se agregó `Host 192.168.* / IdentityFile ~/.ssh/id_kescobar` en el config de SSH de Windows.
