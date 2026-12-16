# DHCP de la red de usuarios con respaldo (HU-22 / CC-21, aplicado el 2026-12-16)

| Servidor | Archivo (en el equipo: /etc/kea/kea-dhcp4.conf) | Rango | Reserva |
|---|---|---|---|
| fw-bun | kea-dhcp4-fw-bun.json | 192.168.10.100 – .150 | pc-usuario 08:00:27:24:1d:91 → .10 |
| fw-bun2 | kea-dhcp4-fw-bun2.json | 192.168.10.151 – .200 | pc-usuario 08:00:27:24:1d:91 → .10 |

- Kea DHCPv4 (Ubuntu 26.04) atendiendo solo la red de usuarios (enp0s8). Entrega puerta de enlace 192.168.10.1 (IP virtual VRRP), DNS 192.168.10.2 y .3 y dominio cid.lab.
- **Alta disponibilidad por rango dividido:** cada firewall reparte la mitad del rango y ambos tienen la misma reserva; si uno se cae, el otro atiende. Es la alternativa simple al modo `hot-standby` de Kea (que exige el agente de control y comunicación HTTP entre pares).
- **Registro:** el logger envía a syslog; las entregas (`DHCP4_LEASE_OFFER`, `DHCP4_LEASE_ALLOC`) quedan en el journal y se reenvían al registro central.
- **Por segmento:** servidores (20) y DMZ (30) mantienen IP fija, como corresponde a servidores; solo la red de usuarios usa DHCP.
- Firewall: `iifname $USR udp dport 67 accept` en la cadena input de fw-bun y fw-bun2.
- Nota de instalación: `apt install` falló con 404 hasta ejecutar `apt update` (índice de paquetes desactualizado).
