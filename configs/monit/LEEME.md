# Monitoreo con alertas (HU-13 / CC-18, aplicado el 2026-12-15)

- **Dónde:** Monit 5.35.2 en srv-respaldo (192.168.20.30). Configuración en `configs/monit/cid` → `/etc/monit/conf.d/cid`; en `/etc/monit/monitrc` se cambió `set daemon 120` por `set daemon 30`.
- **Qué vigila:** IP virtual del portal y cada nodo (HTTPS 443), srv-bd (PostgreSQL 5432 y rsyslog 514), puerta de enlace virtual de los firewalls (ping), réplica PostgreSQL (5433), RAIDZ `tanque` (`scripts/chk_zfs.sh`) y ocupación de /respaldos (> 85 %).
- **Cómo avisa:** `scripts/alerta.sh` registra la alerta con la etiqueta `ALERTA-CID` (srv-respaldo reenvía todo al registro central con el mismo `90-central.conf` de HU-07) y envía una notificación push por ntfy.sh. El tema es aleatorio y está en `/etc/monit/ntfy_topic` (no versionado); el mensaje solo lleva nombre del servicio y el error.
- **Firewall:** regla en fw-bun y fw-bun2 que permite solo 192.168.20.30 → 192.168.30.10/11/12 TCP 443 (`configs/firewall/nftables.conf`).
- **Tiempo de alerta:** revisión cada 30 s y alerta tras 2 fallos → entre 30 y 90 s; medido 54 s (CP-17).

## Limitaciones
- ntfy.sh es un servicio externo gratuito: depende de la salida a Internet y quien conozca el tema puede leer los mensajes. En producción se usaría un servidor ntfy propio o correo interno (HU-24).
- Monit corre en srv-respaldo: si esa máquina cae no hay alerta de las demás (se detectaría por la falta de mensajes); en producción iría en un equipo de monitoreo dedicado o con vigilancia cruzada.
