# Servidor de correo srv-correo (HU-24 + HU-10 / CC-24, aplicado el 2026-12-16)

**Máquina:** srv-correo, clon enlazado de base-ubuntu (1 GB, red interna DMZ), **192.168.30.20**; nombres correo.cid.lab y srv-correo.cid.lab.
Ubuntu 26.04 · Postfix 3.10.6 · Dovecot 2.4.2 · OpenDKIM 2.11.0 · OpenDMARC 1.4.2 · postfix-policyd-spf-python.

## Archivos
| Archivo | Destino en srv-correo |
|---|---|
| postfix-postconf.sh | comandos `postconf` aplicados (main.cf / master.cf) |
| dovecot-99-cid.conf | /etc/dovecot/conf.d/99-cid.conf |
| opendkim.conf · opendmarc.conf | /etc/opendkim.conf · /etc/opendmarc.conf |
| opendkim.service.d-cid.conf · opendmarc.service.d-cid.conf | /etc/systemd/system/<servicio>.service.d/cid.conf |
| netplan-srv-correo.yaml | /etc/netplan/01-lab.yaml |
| registros-dns.txt | agregado a db.cid.lab y db.192.168 en fw-bun (fw-bun2 los recibe por AXFR con TSIG) |

No se versionan: llave DKIM privada (`/etc/opendkim/keys/correo.private`), llave TLS (`/etc/ssl/correo/correo.key`), contraseñas de usuario1 y usuario2.

## Controles
- **Cifrado en tránsito (HU-24):** 587 con STARTTLS obligatorio (`smtpd_tls_security_level=encrypt`), 993 IMAPS (`ssl = required`); TLS ≥ 1.2 en ambos; el 143 no se abre (`port = 0`).
- **Autenticación (HU-24):** SASL de Dovecot (usuarios del sistema), AUTH solo dentro de TLS (`smtpd_tls_auth_only`), sin autenticación en claro (`auth_allow_cleartext = no`); en el 587 sin usuario → rechazo.
- **Firewall (fw-bun y fw-bun2):** `iifname $USR oifname $DMZ ip daddr 192.168.30.20 tcp dport { 587, 993 } accept`; el 25 y el 143 desde usuarios caen en `FW-DENEGADO`.
- **Antisuplantación (HU-10):** SPF `v=spf1 ip4:192.168.30.20 -all`; DKIM RSA 2048, selector `correo`, firma de todo lo enviado autenticado (`MTA ORIGINATING`); DMARC `p=reject; adkim=s; aspf=s`. Lo que llega por el 25 se revisa: policyd-spf (Received-SPF), OpenDKIM (dkim=) y OpenDMARC (dmarc=).

## Incidencias de la instalación
- El netplan heredado de base-ubuntu buscaba la tarjeta por la MAC original ("Cannot find unique matching interface"); se movió a /root/netplan-base y se desactivó la red de cloud-init (/etc/cloud/cloud.cfg.d/99-sin-red.cfg). La consola de VirtualBox usa teclado de EE. UU.: la IP inicial se puso con `ip addr add` y el resto por SSH.
- Dovecot 2.4 no reconoce `~/` en `mail_path` y con `mail_inbox_path` vacío creó `.INBOX`; corregido con `%{home}/Maildir` en ambas opciones.
- La prueba de recepción (C5) reenvía por el 25 el mensaje ya entregado; hubo que quitar `Delivered-To` porque Postfix lo detecta como bucle (5.4.6).

## Limitaciones
- Certificado autofirmado (CN correo.cid.lab); en producción, CA interna o pública.
- Un solo MX (no hay segundo servidor de correo por memoria del anfitrión); sin envío real a Internet (el NAT de VirtualBox no entrega por el 25).
- `dkim=pass … unprotected`: la zona cid.lab no está firmada con DNSSEC.
- Sin antivirus/antispam de contenido (rspamd/ClamAV) por memoria.
