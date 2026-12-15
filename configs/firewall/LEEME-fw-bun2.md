# fw-bun2: segundo firewall con IP virtual de gateway (HU-19 / CC-16, 2026-12-15)

| Equipo | Usuarios | Servidores | DMZ | Papel VRRP | SSH desde el anfitrión |
|---|---|---|---|---|---|
| IP virtual (puerta de enlace) | 192.168.10.1 | 192.168.20.1 | 192.168.30.1 | — | — |
| fw-bun | .2 | .2 | .2 | MASTER, prioridad 110 | 127.0.0.1:2222 |
| fw-bun2 | .3 | .3 | .3 | BACKUP, prioridad 100 | 127.0.0.1:2223 |

## Cómo se creó
1. En fw-bun: keepalived, regla `ip protocol 112 accept` en la cadena input (nftables.conf), keepalived-fw-bun.conf y netplan con .2.
2. Clonación completa de fw-bun en VirtualBox con MAC nuevas; reenvío de puertos de la WAN cambiado a 2223.
3. En fw-bun2: `hostnamectl set-hostname fw-bun2`, /etc/hosts, `machine-id` nuevo, netplan con .3, keepalived-fw-bun2.conf (BACKUP, 100) y reinicio.

## Notas
- `vrrp_sync_group FW`: las tres IP virtuales cambian juntas.
- `track_interface enp0s3`: si un firewall pierde la WAN cede el papel de principal.
- Sin conntrackd: las conexiones abiertas en el firewall que cae se reabren (en la prueba el ping continúa porque cada eco es nuevo).
- Las reglas nftables, chrony (NTP) y la salida NAT son idénticas en ambos; las IP virtuales se usan como puerta de enlace y servidor NTP.
