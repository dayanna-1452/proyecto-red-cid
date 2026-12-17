# Brechas de la sección 3 cerradas el 2026-12-17 (CC-27)

| # | Requisito del enunciado | Cambio | Evidencia |
|---|---|---|---|
| 1 | 3.3 Registro central y NTP en todos los nodos | srv-correo: rsyslog → srv-bd:514 (`/etc/rsyslog.d/90-central.conf`), chrony con `server 192.168.30.1 iburst prefer` (`/etc/chrony/sources.d/cid.sources`); regla DMZ → srv-bd:514 ampliada a 192.168.30.20 en fw-bun y fw-bun2 | `chronyc sources` → `^* _gateway`; `/var/log/central/srv-correo.log` con "Selected source 192.168.30.1" y PRUEBA-BRECHA1 |
| 2 | 3.2 Desactivar servicios innecesarios | En las 8 máquinas: `systemctl disable --now` de snapd (socket y servicio), ModemManager, multipathd (socket y servicio) y udisks2 | srv-bd: 26 → 22 servicios en ejecución; los 4 `disabled` |
| 3 | 3.3 Registro de aplicaciones | portal1 y portal2: `access_log` y `error_log` de Nginx también a syslog (etiqueta `nginx_portal`), reenviados al central | `/var/log/central/portal2.log`: `nginx_portal: 192.168.20.30 … "GET / HTTP/1.1" 200 … "Monit/5.35.2"` |
| 4 | 3.2 Paneles de administración solo desde la red de gestión | Panel web de Monit en srv-respaldo escucha solo en 127.0.0.1:2812; acceso únicamente con túnel `ssh -N -L 2812:127.0.0.1:2812 kescobar@192.168.20.30` desde la VPN de gestión (doble factor + llave) | Panel con todos los servicios en OK por el túnel; desde pc-usuario `curl http://192.168.20.30:2812` → código 28 (timed out) |
