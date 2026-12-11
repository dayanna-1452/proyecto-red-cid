# Control de cambios (CC-xx)
Formato: `CC-xx | fecha | historia | descripción | impacto | reversión | estado | commit`

- CC-01 | 2026-12-03 | HU-15 | Creación del repositorio y estructura | Bajo | Eliminar repositorio | Aplicado | 359b947
- CC-02 | 2026-12-03 | HU-14 | chrony en fw-bun como servidor NTP; clientes apuntan a su puerta de enlace | Bajo | Restaurar chrony.conf anterior | Aplicado | 0ad25f2
- CC-03 | 2026-12-03 | HU-01 | Redes internas usuarios/servidores/dmz y netplan de fw-bun con ip_forward | Alto | Instantánea de VM y netplan anterior | Aplicado | e592804
- CC-04 | 2026-12-03 | HU-01 | nftables con denegación por defecto y registro FW-DENEGADO | Alto | nft flush ruleset desde la consola y cargar versión anterior | Aplicado | f3cb51d
- CC-12 | 2026-12-03 | HU-01 | PostgreSQL: pg_hba solo DMZ con scram-sha-256 | Medio | Restaurar postgresql.conf y pg_hba.conf | Aplicado | b6a28c6
- CC-08 | 2026-12-03 | HU-04 | keepalived con VIP 192.168.30.10 (portal1 MASTER, portal2 BACKUP) | Medio | Detener keepalived; IP fija en portal1 | Aplicado | e68ff3c, 8e0d815
- CC-09 | 2026-12-05 | HU-09 | Certificado de CA interna y TLS 1.2+ en ambos nodos | Bajo | Restaurar portal.conf | Planificado
- CC-05 | 2026-12-09 | HU-07 | rsyslog central en 192.168.20.20 | Medio | Instantánea de VM | Planificado
- CC-06 | 2026-12-10 | HU-03 | AIDE en los nodos del portal | Bajo | Desinstalar AIDE | Planificado
- CC-10 | 2026-12-10 | HU-08 | pg_dump con hash SHA-256 hacia equipo de respaldo | Medio | Deshabilitar tarea | Planificado
- CC-11 | 2026-12-11 | HU-02 | Procedimiento de restauración | Bajo | No aplica | Planificado
- CC-07 | — | HU-06 | Túneles WireGuard a Cali y Guapi | Medio | — | Cancelado (DEC-08)

## 2026-12-11
- Revisión diferida del Sprint 2 (AC-07): HU-05, HU-14, HU-01 y HU-04 aceptadas y pasadas a Hecho; issues #1, #3, #4 y #8 cerrados.
- Registrado IMP-02 (sin sesiones del 4 al 10-dic, riesgo R-08 materializado).
- Burndown actualizado: 14 puntos pendientes (HU-09 y Sprint 3). Informe y matrices al corte 2026-12-11.
- DEC-10: backlog completado con HU-17 a HU-25 y épica EP-07 (replicación y failover de BD, HA del perímetro, cifrado en reposo, DNS, DHCP, filtrado web, correo, SSH con llaves), fuera del incremento. Informe con tabla de cobertura de los 11 controles mínimos del proyecto.
- DEC-11: plan hasta la entrega del 19-dic en tres sprints. Sprint 3 (9-12 dic): HU-09, HU-07, HU-03. Sprint 4 (13-16 dic): HU-08, HU-02, HU-12, HU-20, HU-17, HU-18, HU-19. Sprint 5 (17-19 dic): HU-13, HU-11 y, si hay capacidad, HU-21 a HU-25, HU-10 y HU-16. HU-06 queda fuera. Anfitrión corregido a 8 GB de RAM.
