# Perímetro: equivalencia con pfSense, CARP y pfsync (DEC-12, 2026-12-15)

El enunciado propone pfSense con CARP y pfsync y aclara que todas las herramientas pueden sustituirse por equivalentes. En el laboratorio el perímetro se construyó con Ubuntu Server 26.04 y nftables (DEC-07) y su alta disponibilidad con dos firewalls y keepalived/VRRP (DEC-12).

**Motivos:** pfSense exige registro para descargarse y otro sistema base; Ubuntu reutiliza la misma imagen de todas las máquinas, funciona con 1 GB por nodo dentro de los 8 GB del anfitrión y deja las reglas como texto versionado en Git (HU-15). Lo que se evalúa es el control (IP virtual del gateway que conmuta), y se demuestra igual.

| Función en pfSense | Implementación en el laboratorio | Prueba | Diferencia o limitación |
|---|---|---|---|
| Reglas por interfaz con denegación por defecto | nftables: cadenas input y forward con `policy drop` y reglas por interfaz (usuarios, servidores, DMZ, WAN) | CP-01 / CP-04 | Misma función; reglas en texto y versionadas |
| NAT de salida | nftables, tabla `nat`: masquerade por la WAN | Salida a Internet de pc-usuario (EV-15) | La WAN es la NAT de VirtualBox; no se publican servicios hacia fuera |
| Registro de eventos del firewall | `log prefix FW-DENEGADO` reenviado al registro central de srv-bd (HU-07) | EV-05 | Sin interfaz gráfica: consulta con grep o journalctl |
| CARP (IP virtual del gateway) | keepalived/VRRP en fw-bun (MASTER 110) y fw-bun2 (BACKUP 100); `vrrp_sync_group` con las tres IP .1 | CP-15: corte ≈ 3,6 s y retorno automático | Mismo principio (anuncios cada 1 s, prioridad, preempción); VRRP es el estándar del IETF y CARP su equivalente libre |
| Sincronización de configuración | Mismo `nftables.conf` y keepalived (con estado y prioridad propios) en ambos nodos; fw-bun2 nació como clon | `configs/firewall`, `configs/keepalived` | Los cambios se aplican en los dos nodos a mano |
| pfsync (tabla de estados) | **No implementado** (equivalente: conntrackd) | — | Las conexiones abiertas se reabren tras la conmutación |
| VPN de administración | OpenVPN en fw-bun con certificado + código TOTP (HU-11) | CP-18 | Solo en fw-bun |

## Limitación declarada (riesgo aceptado)
Sin el equivalente de pfsync, al conmutar fw-bun2 no conoce las conexiones abiertas en fw-bun: esas sesiones (una descarga, una sesión SSH larga) se cortan y deben reabrirse; las conexiones nuevas pasan de inmediato, como muestra el ping de CP-15 (corte ≈ 3,6 s). El equivalente en Linux es `conntrackd` en modo FTFW sobre un enlace entre ambos firewalls; queda como mejora, con impacto bajo en la disponibilidad del laboratorio.
