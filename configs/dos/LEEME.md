# Protección contra DoS (Remate 8 / HU-16 / CC-26, aplicado el 2026-12-17)

| Capa | Equipo | Cambio |
|---|---|---|
| Firewall | fw-bun y fw-bun2 (`/etc/nftables.conf`, cadena forward, antes del accept al portal) | `iifname $USR ip daddr 192.168.30.10 tcp dport { 80, 443 } ct state new meter dos_portal { ip saddr limit rate over 25/second burst 50 packets } log prefix "FW-DOS " drop` |
| Kernel | fw-bun, fw-bun2, portal1, portal2 (`/etc/sysctl.d/90-cid-dos.conf`) | `net.ipv4.tcp_syncookies = 1`, `net.ipv4.tcp_max_syn_backlog = 2048`, `net.ipv4.tcp_synack_retries = 2` |
| Nginx | portal1 y portal2 (`/etc/nginx/conf.d/limite-cid.conf` + sitio `portal`, después de `index index.html;`) | `limit_req_zone $binary_remote_addr zone=porip:10m rate=10r/s;` `limit_conn_zone $binary_remote_addr zone=conexip:10m;` `limit_req_status 429;` `limit_conn_status 429;` · en el server 443: `limit_req zone=porip burst=20 nodelay;` `limit_conn conexip 20;` |

- El límite del firewall es por IP de origen y solo cuenta conexiones nuevas; el tráfico ya establecido no se afecta.
- El monitoreo desde srv-respaldo no pasa por la red de usuarios, así que no lo afecta el límite del firewall.
- Limitación: un ataque distribuido (muchas IP) o volumétrico que sature el enlace requiere protección del proveedor o un IPS (Suricata), no incluido por memoria.
- El archivo del sitio en los portales no tenía la línea comentada "HU-16 (backlog)" del repositorio; los límites se insertaron después de `index index.html;`.
