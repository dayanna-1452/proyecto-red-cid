# Suricata como IDS en fw-bun (CC-32, 2026-12-17)

- **Dónde:** fw-bun, en modo af-packet sobre `enp0s8` (red de usuarios). Ve las tramas antes que nftables, así que detecta también lo que el firewall bloquea.
- **Modo:** IDS (detecta y registra). El bloqueo lo sigue haciendo nftables. Un IPS en línea (NFQUEUE) queda como trabajo futuro (DEC-17), para no cortar servicios si una regla falla.
- **Reglas:** solo las 4 reglas propias de `cid.rules`, sin el conjunto ET. Ahorra memoria en una VM de 1 GB.

  | sid | Detecta |
  |---|---|
  | 9000001 | Escaneo de puertos: más de 20 SYN en 5 s desde una misma IP (threshold both) |
  | 9000002 | Intento de SSH desde la red de usuarios (la administración solo se permite por la VPN) |
  | 9000003 | Intento de conexión a PostgreSQL (192.168.20.20:5432) desde usuarios |
  | 9000004 | URI web con `cmd.exe` (patrón de ataque a aplicaciones web) |

- **Cambios en `/etc/suricata/suricata.yaml`** (copia previa en `/root/suricata.yaml.original`):
  ```
  sed -i '0,/^  - interface: eth0/s//  - interface: enp0s8/' /etc/suricata/suricata.yaml
  sed -i 's|^  - suricata.rules|  - /etc/suricata/rules/cid.rules|' /etc/suricata/suricata.yaml
  suricata -T -c /etc/suricata/suricata.yaml      # verificación antes de arrancar
  systemctl enable suricata && systemctl restart suricata
  ```
- **Registros:**
  - `/var/log/suricata/fast.log`: una línea por alerta.
  - `/var/log/suricata/eve.json`: JSON.
  - Trabajo futuro: enviarlos al registro central con imfile o la salida syslog.
- **Reversión:**
  ```
  systemctl disable --now suricata
  ```
  y restaurar `/root/suricata.yaml.original`.

## Alertas en el registro central (CC-34, 2026-12-17)
- Se agregó una segunda salida `eve-log` con `filetype: syslog` e `identity: suricata-alerta` (ver `eve-syslog-fragmento.yaml`).
- fw-bun ya reenvía todo su syslog a srv-bd (`90-central.conf`), así que las alertas quedan en `/var/log/central/fw-bun.log`, protegidas con `chattr +a`. Ahí se ven junto a FW-DENEGADO, AIDE-ALERTA, fail2ban y ALERTA-CID, ordenadas por hora gracias a NTP. Es la correlación básica que haría un SIEM.
- El primer intento activó el bloque `- syslog:` de la sección `logging:`, que corresponde a los mensajes internos del motor, no a las alertas. Se restauró la copia y se agregó la salida `eve-log` correcta.
- **Consulta en srv-bd:**
  ```
  grep -a suricata-alerta /var/log/central/fw-bun.log | grep -o '"timestamp":"[^"]*"\|"src_ip":"[^"]*"\|"signature":"[^"]*"'
  ```
