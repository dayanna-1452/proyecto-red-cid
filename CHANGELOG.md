# Control de cambios (CC-xx)
Formato: `CC-xx | fecha | historia | descripción | impacto | reversión | estado | commit`

- CC-01 | 2026-12-03 | HU-15 | Creación del repositorio y estructura | Bajo | Eliminar repositorio | Aplicado | 359b947
- CC-02 | 2026-12-03 | HU-14 | chrony en fw-bun como servidor NTP; clientes apuntan a su puerta de enlace | Bajo | Restaurar chrony.conf anterior | Aplicado | 0ad25f2
- CC-03 | 2026-12-03 | HU-01 | Redes internas usuarios/servidores/dmz y netplan de fw-bun con ip_forward | Alto | Instantánea de VM y netplan anterior | Aplicado | e592804
- CC-04 | 2026-12-03 | HU-01 | nftables con denegación por defecto y registro FW-DENEGADO | Alto | nft flush ruleset desde la consola y cargar versión anterior | Aplicado | f3cb51d
- CC-12 | 2026-12-03 | HU-01 | PostgreSQL: pg_hba solo DMZ con scram-sha-256 | Medio | Restaurar postgresql.conf y pg_hba.conf | Aplicado | b6a28c6
- CC-13 | 2026-12-14 | HU-20 | LUKS2 en srv-bd (/var/lib/postgresql) y srv-respaldo (/respaldos) con archivo de llave y frase de recuperación | Alto | Copia sin cifrar conservada hasta comprobar el reinicio; restaurar fstab/crypttab | Aplicado | configs/luks
- CC-14 | 2026-12-14 | HU-17 | Réplica en streaming de srv-bd hacia srv-respaldo (instancia 18/replica, puerto 5433, sobre LUKS2); rol replicador, regla pg_hba y slot replica_respaldo | Medio | Detener 18/replica, borrar el slot y la regla pg_hba | Aplicado | configs/postgresql/replicacion.md
- CC-15 | 2026-12-15 | HU-18 | Procedimiento de failover: scripts/promover_replica.sh en srv-respaldo y dependencia de montaje de /respaldos para la réplica | Medio | Detener la réplica promovida, arrancar srv-bd y reconstruir la réplica con pg_basebackup | Aplicado | configs/postgresql/replicacion.md
- CC-16 | 2026-12-15 | HU-19 | Segundo firewall fw-bun2 (clon de fw-bun) con keepalived/VRRP: IP virtuales .1 en usuarios, servidores y DMZ; fw-bun .2 (MASTER) y fw-bun2 .3 (BACKUP); regla nftables para VRRP | Alto | Detener keepalived y devolver la .1 al netplan de fw-bun; apagar fw-bun2 | Aplicado | configs/keepalived/keepalived-fw-bun.conf, keepalived-fw-bun2.conf; configs/firewall/LEEME-fw-bun2.md
- CC-17 | 2026-12-15 | HU-12 | ZFS RAIDZ1 "tanque" con 3 discos en srv-respaldo, dataset cifrado tanque/respaldos, copia + snapshot diario 02:15 y scrub semanal | Medio | zfs destroy -r tanque/respaldos y zpool destroy tanque; retirar cron y servicio (los respaldos originales siguen en /respaldos) | Aplicado | configs/zfs/LEEME.md
- CC-18 | 2026-12-15 | HU-13 | Monit en srv-respaldo (cada 30 s, alerta tras 2 fallos) con alerta.sh → registro central (ALERTA-CID) y push ntfy; reenvío rsyslog de srv-respaldo; regla nftables srv-respaldo → portales 443 en fw-bun y fw-bun2 | Bajo | Detener monit, retirar conf.d/cid y la regla del firewall | Aplicado | configs/monit/LEEME.md
- CC-08 | 2026-12-03 | HU-04 | keepalived con VIP 192.168.30.10 (portal1 MASTER, portal2 BACKUP) | Medio | Detener keepalived; IP fija en portal1 | Aplicado | e68ff3c, 8e0d815
- CC-09 | 2026-12-11 | HU-09 | Certificado de CA interna y TLS 1.2+ en ambos nodos (sitio portal, raíz /var/www/html) | Bajo | Instantánea de portal1/portal2; reactivar el sitio default | Aplicado | 47423a0
- CC-05 | 2026-12-12 | HU-07 | rsyslog central en 192.168.20.20 (TCP 514); fw-bun, portal1 y portal2 envían todo; regla nftables DMZ -> 192.168.20.20:514 | Medio | Instantánea de VM; borrar /etc/rsyslog.d/10-central.conf y 90-central.conf y la regla 514 | Aplicado | configs/rsyslog
- CC-06 | 2026-12-14 | HU-03 | AIDE 0.19.2 en portal1 y portal2 (aide-cid.conf, 37 rutas críticas) con revisión cada 15 min hacia el registro central | Bajo | Desinstalar AIDE y borrar /etc/cron.d/aide-cid | Aplicado | configs/aide
- CC-10 | 2026-12-14 | HU-08 | srv-respaldo (192.168.20.30) con pg_dump diario de facturacion y hash SHA-256 (cron 02:00); rol de solo lectura respaldo y regla pg_hba solo desde 192.168.20.30 | Medio | Deshabilitar /etc/cron.d/backup_pg y quitar la regla pg_hba | Aplicado | configs/respaldo
- CC-11 | 2026-12-14 | HU-02 | PostgreSQL local en srv-respaldo (solo localhost) y verify_restore.sh para restaurar en ambiente aislado | Bajo | Desinstalar postgresql en srv-respaldo y borrar facturacion_restore | Aplicado | scripts/verify_restore.sh
- CC-07 | — | HU-06 | Túneles WireGuard a Cali y Guapi | Medio | — | Cancelado (DEC-08)

## 2026-12-11
- Revisión diferida del Sprint 2 (AC-07): HU-05, HU-14, HU-01 y HU-04 aceptadas y pasadas a Hecho; issues #1, #3, #4 y #8 cerrados.
- Registrado IMP-02 (sin sesiones del 4 al 10-dic, riesgo R-08 materializado).
- Burndown actualizado: 14 puntos pendientes (HU-09 y Sprint 3). Informe y matrices al corte 2026-12-11.
- DEC-10: backlog completado con HU-17 a HU-25 y épica EP-07 (replicación y failover de BD, HA del perímetro, cifrado en reposo, DNS, DHCP, filtrado web, correo, SSH con llaves), fuera del incremento. Informe con tabla de cobertura de los 11 controles mínimos del proyecto.
- DEC-11: plan hasta la entrega del 19-dic en tres sprints. Sprint 3 (9-12 dic): HU-09, HU-07, HU-03. Sprint 4 (13-16 dic): HU-08, HU-02, HU-12, HU-20, HU-17, HU-18, HU-19. Sprint 5 (17-19 dic): HU-13, HU-11 y, si hay capacidad, HU-21 a HU-25, HU-10 y HU-16. HU-06 queda fuera. Anfitrión corregido a 8 GB de RAM.
- HU-09 implementada y probada (CC-09, CP-09 cumple): solo TLS 1.2/1.3 en 192.168.30.11 y .12, TLS 1.1 rechazado y redirección 301 a HTTPS. Evidencia EV-09; issue #9 cerrado. Sprint 3: 2 de 8 puntos.
- Sprint 2 cerrado con 15/17 puntos (88 %); HU-09 cuenta como arrastre en el Sprint 3 (AC-07, AC-08).
- Issues #5 (HU-07) y #6 (HU-03) alineados con DEC-07 (rsyslog y AIDE) y con el Sprint 3; issue #12 (HU-11) con dependencia HU-01 y Sprint 5 (DEC-11).
- Matrices e informe al cierre del Sprint 2: HU-09 Hecho, TK-23/TK-24 hechas, CP-09 cumple, CC-09 aplicado, AC-08 realizada, IMP-02 actualizado, métricas (Sprint 3: 2/8; periodo: 19/31) y burndown (12 puntos restantes al 11-dic). TK-25 a TK-27 y CP-10/CP-11 pasan al Sprint 4 (DEC-11). PDF regenerado.

## 2026-12-12
- HU-07 implementada y probada (CC-05, CP-05 cumple): rsyslog central en srv-bd; evento SSH fallido de portal1 visible con host, usuario y hora sincronizada en 50 s. Evidencia EV-05; issue #5 cerrado. Sprint 3: 5 de 8 puntos.
- Matrices e informe al corte del 12-dic: HU-07 Hecho (TK-13, TK-14, CP-05, CC-05, AV-07, R-05 tratado, flujo 514), cobertura (3 de 11 controles completos), métricas (Sprint 3: 5/8; periodo: 22/31) y burndown (9 puntos). Corregido en el informe: CP-05/CP-06 quedaban marcados en Sprint 4 por error; ahora CP-10/CP-11 son los del Sprint 4.
- AC-09 (planeación del Sprint 3) escrita; AC-10 en borrador hasta CP-06. configs/aide con la configuración planificada de HU-03 (CC-06).

## 2026-12-14
- HU-03 implementada y probada (CC-06, CP-06 cumple): cambio controlado en /etc/nginx/nginx.conf detectado por la revisión programada en 14 min 55 s y enviado al registro central. Evidencia EV-06; issue #6 cerrado. Sprint 3 cerrado con 8/8 puntos (HU-03 terminada después del corte del 12-dic).
- Matrices e informe al cierre del Sprint 3: HU-03 Hecho (TK-15, TK-16, CP-06, CC-06, AV-04 tratado), cobertura (4 de 11 controles completos), métricas (Sprint 3: 8/8; periodo: 25/31 al 14-dic) y actas AC-10/AC-11. El burndown se mantiene al corte del 12-dic (9 puntos); HU-03 se registra como terminada el 14-dic. PDF regenerado.
- HU-08 implementada y probada (CC-10, CP-10 cumple): srv-respaldo instalada (simula Cali); copia de facturacion con antigüedad de 2 min 19 s y sha256sum -c OK. Evidencia EV-10; issue #10 cerrado. Sprint 4: 3 de 25 puntos.
- HU-02 implementada y probada (CC-11, CP-11 cumple): restauración en srv-respaldo sin red; hash OK, RTO 1 s, RPO 26 min y 500 registros = 500 originales. Evidencia EV-11; issue #11 cerrado. Periodo del parcial completo: 31/31; Sprint 4: 6 de 25.
- Matrices e informe al 14-dic: HU-08 y HU-02 Hecho (TK-25 a TK-27, CP-10, CP-11, CC-10, CC-11, AV-05, R-03 tratado, ACT-14 en srv-respaldo), 5 de 11 controles completos, periodo del parcial 31/31 y Sprint 4 en 6 de 25; srv-respaldo agregada a la tabla de máquinas; TK-28 y TK-29 hechas. PDF regenerado.
- HU-20 implementada y probada (CC-13, CP-12 cumple): datos de PostgreSQL y respaldos en LUKS2; sin la llave 0 coincidencias de texto conocido, con la llave 1500 y 38. Evidencia EV-12; issue #20 cerrado.
- HU-17 implementada y probada (CC-14, CP-13 cumple): factura 501 replicada con replay_lag 0,025 s, data_checksums on en ambos y réplica en recuperación. Evidencia EV-13; issue #17 cerrado. Sprint 4: 14 de 25; proyecto: 39 de 56.
- Matrices (Casos_Prueba CP-12 y CP-13, Control_Cambios CC-13 y CC-14, backlog y cobertura) e informe/PDF actualizados con HU-20 y HU-17: 7 de 11 controles completos.
- HU-18 implementada y probada (CC-15, CP-14 cumple): falla 16:13:10 UTC, escrituras aceptadas 16:14:31 (81 s; promoción en 3 s); factura 502 conservada (RPO 0). Réplica reconstruida y de nuevo en recuperación con 502 registros. Evidencia EV-14; issue #18 cerrado. Sprint 4: 17 de 25; proyecto: 42 de 56.
- HU-19 implementada y probada (CC-16, CP-15 cumple): al apagar fw-bun de golpe, fw-bun2 pasa a MASTER a las 17:41:41 UTC y pc-usuario sigue saliendo a Internet con una interrupción de ≈ 3,6 s (17 respuestas perdidas a 0,2 s; umbral 5 s). Al volver fw-bun recupera la IP virtual (17:51:42). Evidencia EV-15; issue #19 cerrado. Sprint 4: 22 de 25; proyecto: 47 de 56.
- Matrices (CP-14/CP-15, CC-15/CC-16, inventario ACT-15 fw-bun2, flujo VRRP y SSH 2223, cobertura) e informe/PDF actualizados con HU-18 y HU-19: 9 de 11 controles completos.
- HU-12 implementada y probada (CC-17, CP-16 cumple): con un disco retirado el pool queda DEGRADED y los 2 respaldos siguen íntegros; al reconectarlo ZFS hace resilver y corrige 1 bloque; scrub final sin errores; borrado y rollback del snapshot con hash idéntico. SMART no disponible en discos virtuales (limitación documentada). Evidencia EV-16; issue #13 cerrado. Sprint 4 cerrado: 25 de 25; proyecto: 50 de 56.
- Matrices (CP-16, CC-17, backlog, cobertura y métricas) e informe/PDF actualizados con HU-12: Sprint 4 cerrado con 25 de 25.
- HU-13 implementada y probada (CC-18, CP-17 cumple): con nginx detenido en portal1 a las 22:21:15 UTC, la alerta llegó al registro central y al celular a las 22:22:09 (54 s; umbral 2 min); el portal siguió disponible por la IP virtual. Una primera prueba dio 2 min 28 s por el intervalo de 120 s sin corregir; se ajustó a 30 s. Evidencia EV-17; issue #15 cerrado. Sprint 5: 3 de 6 comprometidos; proyecto: 53 de 56; 10 de 11 controles.
- Matrices (CP-17, CC-18, backlog, cobertura, flujo de monitoreo y métricas) e informe/PDF actualizados con HU-13: 10 de 11 controles completos.
