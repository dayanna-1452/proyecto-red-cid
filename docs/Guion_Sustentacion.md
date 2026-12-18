# Guion de sustentación – Proyecto red corporativa CID
*Duración sugerida: 15–20 min · anfitrión de 8 GB: no se encienden las 8 VM a la vez*

## 0. Antes de empezar (10 min antes)
1. **Encender en este orden**, esperando a que cada una muestre el login:
   1. fw-bun
   2. srv-bd
   3. srv-respaldo (2 GB)
   4. portal1
   5. portal2
   6. pc-usuario

   Son ≈ 7 GB. **fw-bun2** y **srv-correo** se encienden solo en su bloque, apagando antes portal2.
2. **Conectar la VPN de gestión:** OpenVPN Connect con certificado, frase y código TOTP.
3. **Abrir una pestaña de PowerShell por máquina:**
   - `ssh kescobar@192.168.99.1` (fw-bun)
   - `ssh kescobar@192.168.20.20` (srv-bd)
   - `ssh kescobar@192.168.20.30` (srv-respaldo)
   - `ssh kescobar@192.168.10.10` (pc-usuario)
4. **Ejecutar `sudo -v` en cada pestaña.** Confirma la sesión y verifica que fw-bun tenga las VIP:
   ```
   ip -br a | grep "\.1/"
   ```
5. **Tener abiertos:**
   - el repositorio de GitHub;
   - el Excel de matrices (hojas Backlog, Casos_Prueba, Cobertura_Proyecto);
   - este guion.

## 1. Gestión ágil (3 min)
- **Tablero y backlog:** 25 historias y 77 puntos. 74 puntos hechos (96 %); HU-06 queda parcial.
- **Métricas por sprint:** 29 % → 88 % → 100 % → 100 % → 89 %.
- **Trazabilidad de una historia:** HU-01 → CC-04 → CP-04 → EV-04 (hoja Casos_Prueba y carpeta `evidencias/`).
- **Riesgos y decisiones:**
  - R-07 y R-08 materializados (sin laboratorio; semana sin sesiones);
  - DEC-07: herramientas equivalentes;
  - DEC-15 y DEC-17: trabajo futuro.

## 2. Confidencialidad (4 min)
| Control | Dónde | Comando | Qué se ve |
|---|---|---|---|
| Segmentación con denegación por defecto | pc-usuario | `nc -zv -w 2 192.168.20.20 5432` | timeout |
| | fw-bun | `sudo journalctl -k --since "-2 min" \| grep FW-DENEGADO \| tail -2` | el intento registrado |
| TLS en el portal | pc-usuario | `curl -kI https://192.168.30.10` | HTTP/2 200 y redirección 301 desde http |
| VPN con doble factor | Windows | mostrar OpenVPN Connect (pide código TOTP) | sin VPN, `ssh kescobar@192.168.99.1` no llega |
| SSH solo con llave | pc-usuario | `ssh -o PubkeyAuthentication=no kescobar@192.168.20.20` | Permission denied (publickey) |
| Correo cifrado y autenticado | srv-correo | encender en su bloque y mostrar EV-23: `530 Must issue a STARTTLS`, dkim=pass, dmarc=pass | — |
| Túnel con Cali | srv-respaldo | `sudo wg show` y `psql "host=10.99.0.1 dbname=facturacion user=respaldo sslmode=require" -Atc "SELECT inet_client_addr()"` | 10.99.0.2 |
| Cifrado en reposo | srv-bd | `lsblk -f \| grep crypto_LUKS` | volumen LUKS2 |

## 3. Integridad (4 min)
| Control | Dónde | Comando | Qué se ve |
|---|---|---|---|
| Registro central de solo agregar | srv-bd | `lsattr /var/log/central/*.log \| head -3` | atributo `a` |
| | | `sudo rm /var/log/central/fw-bun.log` | Operation not permitted |
| Detección de cambios (AIDE) con alerta | portal1 | `echo demo \| sudo tee /var/www/html/demo.html && sudo /usr/local/bin/aide-alerta.sh`; luego borrar el archivo y regenerar la base (`aide --init` + `mv cid.db.new cid.db`) | llega "Alerta CID - integridad" al celular |
| Hora sincronizada | srv-bd | `chronyc tracking \| grep "System time"` | desfase en ms |
| Réplica con hash | srv-respaldo | `ls -l /respaldos/*.sha256 \| tail -1 && sha256sum -c $(ls /respaldos/*.sha256 \| tail -1)` | OK |
| IDS (Suricata) | fw-bun | `sudo tail -n 5 /var/log/suricata/fast.log` tras `sudo nmap -sS -Pn -T4 --max-retries 0 -p 1-300 192.168.20.20` desde pc-usuario | las alertas |
| Correlación en el registro central ("¿y el SIEM?") | srv-bd | `sudo grep -a -h -E "192.168.10.10\|AIDE-ALERTA" /var/log/central/fw-bun.log /var/log/central/portal1.log \| grep -a -E "CID\|FW-DENEGADO\|AIDE-ALERTA" \| tail -10` | alertas del IDS, bloqueos y AIDE ordenados por hora |

## 4. Disponibilidad (5 min)
| Control | Pasos | Qué se ve |
|---|---|---|
| Portal en alta disponibilidad | 1. En pc-usuario: `while true; do curl -sk https://192.168.30.10 \| head -c 30; echo; sleep 0.5; done`<br>2. Apagar portal1 en VirtualBox<br>3. Ctrl + C | < 4 s sin respuesta |
| Firewall redundante | 1. Encender fw-bun2 (apagar antes portal2)<br>2. En pc-usuario: `ping 192.168.30.10` (pasa por el gateway .1)<br>3. Apagar fw-bun | ≈ 3,6 s de corte |
| Failover de la BD | No repetirlo en vivo: deja la réplica promovida. Mostrar EV-14 y `scripts/promover_replica.sh` | 81 s |
| Monitoreo con alertas | En portal2: `sudo systemctl stop nginx` | llega la notificación ntfy al celular en < 1 min; luego `start` |
| RAIDZ con repuesto | En srv-respaldo: `zpool status tanque` | ONLINE y repuesto AVAIL |
| Copia fuera de sitio | Mostrar OneDrive\CID-offsite y EV-35 | — |
| Protección DoS | Mostrar EV-29 (75 respuestas 429; 316 FW-DOS) | — |

## 5. Servicios de la sección 3.1 (2 min)
| Servicio | Comando en pc-usuario | Qué se ve |
|---|---|---|
| DNS interno | `dig +short portal.cid.lab` | — |
| Filtrado web | `dig +short bet365.com` | NXDOMAIN |
| DHCP con reserva | `ip -br a` | .10 |
| SMB3 cifrado | `smbclient //192.168.20.30/compartido -U kescobar -c ls` | — |
| Web balanceada | `for i in 1 2 3 4; do curl -sk https://192.168.30.10/ \| grep -o "portal[12]"; done` | alterna portal1 y portal2 |
| Invitados en VLAN 802.1Q | Mostrar EV-37 (sin etiqueta no hay IP; con etiqueta 50 solo Internet) | — |

## 6. Cierre (1 min)
- **Cobertura:** 11 de 11 controles mínimos. Hoja Cobertura_Proyecto.
- **Limitaciones y trabajo futuro (DEC-17):**
  - Guapi;
  - pfsync/conntrackd;
  - RADIUS o CA de SSH;
  - segundo MX y antispam;
  - SMART;
  - IPS en línea (Suricata queda como IDS).
- **Lección principal:** cada control vale solo si tiene una prueba repetible y una evidencia.

## Si algo falla en vivo
- **No conecta por SSH:**
  1. Revisar la VPN.
  2. Revisar que fw-bun tenga las VIP (`ip -br a`).
  3. Usar la consola de VirtualBox con `administrador`.
- **Una VM no responde:** mostrar la evidencia equivalente (EV-xx) en `evidencias/`.
- **Falta memoria:** apagar portal2 y srv-correo.
