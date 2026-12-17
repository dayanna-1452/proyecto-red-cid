# Plan de continuidad del negocio y recuperación (RTO/RPO) – red CID
*Versión 2026-12-17 · responsable: Karent Dayanna Escobar Arroyo · valores medidos en el laboratorio VirtualBox*

## 1. Servicios críticos y objetivos

| Proceso | Servicio que lo soporta | RTO objetivo | RPO objetivo |
|---|---|---|---|
| Facturación | PostgreSQL en srv-bd (réplica en srv-respaldo) | ≤ 5 min (falla del servidor) · ≤ 60 min (restauración) | ≤ 1 min (réplica) · ≤ 24 h (respaldo) |
| Portal de clientes | Nginx en portal1 / portal2 detrás de la VIP .10 | ≤ 5 s | 0 (contenido estático versionado) |
| Correo corporativo | Postfix/Dovecot en srv-correo | ≤ 4 h (sin redundancia, ver limitaciones) | ≤ 24 h |
| Perímetro y servicios de red | fw-bun / fw-bun2 (VRRP, DNS, DHCP) | ≤ 5 s | 0 |

## 2. Escenarios, mecanismo y resultado medido

| Escenario | Mecanismo | RTO medido | RPO medido | Prueba |
|---|---|---|---|---|
| Cae un nodo del portal | keepalived mueve la VIP .10; balanceo upstream | < 4 s | 0 | CP-08, CP-34 |
| Cae el firewall principal | fw-bun2 toma las VIP .1 (VRRP), DNS ns2 y DHCP con la misma reserva | ≈ 3,6 s | 0 | CP-15, CP-19, CP-20 |
| Cae el servidor de base de datos | `scripts/promover_replica.sh` en srv-respaldo | 81 s hasta aceptar escrituras (promoción 3 s) | 0 (factura 502 presente; replay_lag 0,025 s) | CP-13, CP-14 |
| Retardo de la réplica | Monit alerta si supera 60 s (ntfy + registro central) | alerta en < 2 ciclos | — | CP-28 |
| Borrado, corrupción o ransomware en la BD | Restauración del pg_dump con SHA-256 en entorno aislado | 1 s (base de prueba de 500 registros) | 26 min | CP-10, CP-11 |
| Borrado de las copias en srv-respaldo | Réplica ZFS cifrada e inmutable (hold) en srv-bd | Minutos (zfs send de vuelta) | ≤ 24 h | CP-22 |
| Falla de un disco de respaldo | RAIDZ1 + repuesto en caliente; scrub semanal | 0 (sin interrupción; resilver 3 s) | 0 | CP-16, CP-29 |
| Pérdida total del sitio | Copia fuera de sitio cifrada en OneDrive + configuraciones en GitHub | ≤ 4 h estimado (recrear VM desde la plantilla y restaurar) | ≤ 24 h (último snapshot exportado) | CP-36 |
| Caída del enlace con Cali | WireGuard con keepalive de 25 s; se restablece solo | Automático al volver el enlace | 0 | CP-37 |

## 3. Activación y procedimiento
1. **Detección:**
   - Llega una alerta de Monit (ntfy y registro central, `ALERTA-CID`), o
   - un usuario reporta una falla.
   La responsable confirma desde la VPN de gestión (`ssh kescobar@…`).
2. **Clasificación:** ¿qué servicio está afectado y si hay pérdida de datos? Se usa la tabla de la sección 2.
3. **Recuperación:**
   - **Portal y firewall:** automática. Solo se verifica la VIP: `ip -br a | grep "\.1/"` en el firewall activo y `curl -k https://192.168.30.10`.
   - **Base de datos:**
     1. En srv-respaldo: `sudo scripts/promover_replica.sh`.
     2. Apuntar los portales a 192.168.20.30.
     3. Reconstruir la réplica cuando vuelva srv-bd.
   - **Datos dañados:** `scripts/verify_restore.sh` con el último dump cuyo hash sea válido. Si no hay ninguno, se usa el snapshot ZFS o la réplica de srv-bd.
   - **Sitio completo:**
     1. Recrear las VM desde la plantilla y las configuraciones de `configs/`.
     2. Traer el snapshot desde OneDrive y hacer `zfs receive` + `zfs load-key` (la llave se custodia aparte).
4. **Comunicación:** se registra el incidente (hora de falla, hora de recuperación, causa) en el control de cambios y en un acta.
5. **Vuelta a la normalidad y lecciones:** se repite la prueba asociada (CP-xx) y se actualizan el riesgo y este plan.

## 4. Mantenimiento del plan
- **Pruebas:**
  - Restauración del respaldo cada mes.
  - Failover de la BD y del firewall cada trimestre.
  - Exportación fuera de sitio cada semana. En el laboratorio se hace bajo demanda; en producción se programaría.
- **Revisión:** el plan se revisa después de cada cambio de infraestructura (CC-xx) o de cada incidente.

## 5. Limitaciones conocidas
- Sin pfsync/conntrackd: las conexiones abiertas se cortan al cambiar de firewall, aunque las nuevas pasan de inmediato.
- Correo con un solo MX: si cae srv-correo, el correo externo queda en cola en el remitente hasta su reintento.
- La exportación fuera de sitio es manual y el túnel con Cali termina solo en fw-bun.
- Los RTO de la BD se midieron con una base pequeña (≈ 500 registros); con datos reales la restauración tardaría más.
