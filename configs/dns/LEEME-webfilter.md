# Filtrado web por categorías (HU-23 / CC-22, aplicado el 2026-12-16)

**Mecanismo:** RPZ (Response Policy Zone) de BIND 9.20 en los DNS internos fw-bun (primario) y fw-bun2 (secundario). Un dominio listado en `rpz.cid.lab` responde **NXDOMAIN**, así que el navegador no llega al sitio.

| Archivo | Equipo | Destino |
|---|---|---|
| db.rpz | fw-bun | /etc/bind/db.rpz |
| named.conf.options (`response-policy { zone "rpz.cid.lab"; };`) | ambos | /etc/bind/named.conf.options |
| named.conf.local-fw-bun / -fw-bun2 (zona rpz + `logging` canal `bloqueos`) | cada uno | /etc/bind/named.conf.local |

**Categorías** (ampliables agregando líneas `dominio CNAME .` y `*.dominio CNAME .`, subiendo la serie del SOA y `rndc reload`; fw-bun2 recibe el cambio por NOTIFY + AXFR firmado con TSIG):
- Apuestas: bet365.com, betplay.com.co
- Malware y phishing: malware.wicar.org, testsafebrowsing.appspot.com
- Descargas P2P: thepiratebay.org

**Evitar el salto del filtro:** en el forward de ambos firewalls, antes de la salida a Internet, `iifname $USR oifname $WAN … th dport { 53, 853 } log prefix "FW-DNS-EXTERNO " drop` (DNS y DNS sobre TLS hacia Internet bloqueados y registrados). El DNS propio del firewall sigue usando sus forwarders porque sale por la cadena output.

**Registro:** cada bloqueo se escribe en syslog (facility local0) con cliente, dominio, acción y regla: `rpz QNAME NXDOMAIN rewrite … via … rpz.cid.lab`.

**Notas y limitaciones**
- En fw-bun2 aparece `refresh: unexpected rcode (REFUSED)`: la zona rpz solo admite consultas locales (`allow-query { localhost; }`) y la consulta SOA de control se rechaza; fw-bun2 pasa a la transferencia firmada, que se completa (`Transfer status: success`). Es inofensivo; para eliminarlo se puede agregar 192.168.20.3 al `allow-query` de la zona en fw-bun.
- El filtrado es por nombre (DNS). No inspecciona HTTPS ni bloquea el acceso por IP directa ni DNS sobre HTTPS (DoH, puerto 443); un proxy con inspección (Squid + listas por categoría) o un NGFW cubriría esos casos. Se documenta como limitación del laboratorio.
- La primera vez, al agregar la zona en fw-bun2, el `tee -a` no guardó el bloque (named-checkconf: "response-policy zone 'rpz.cid.lab' is not a primary or secondary zone"); se agregó con `printf … | sudo tee -a`.
