# Control de cambios (CC-xx)
Formato: `CC-xx | fecha | historia | descripción | impacto | reversión | estado | commit`

- CC-01 | 2026-11-29 | HU-15 | Creación del repositorio y estructura | Bajo | Eliminar repositorio | Aplicado
- CC-02 | 2026-11-30 | HU-14 | Servidor NTP en pfSense y chrony en servidores | Bajo | Restaurar chrony.conf anterior | Aplicado
- CC-03 | 2026-12-04 | HU-01 | Creación de VLAN 10, 20, 30 y 99 | Alto | Restaurar XML de pfSense | Planificado
- CC-04 | 2026-12-05 | HU-01 | Reglas con denegación por defecto | Alto | Restaurar XML de pfSense | Planificado
- CC-05 | 2026-12-05 | HU-07 | Wazuh manager, agentes y syslog de pfSense | Medio | Snapshot de VM | Planificado
- CC-06 | 2026-12-06 | HU-03 | FIM en tiempo real | Bajo | Revertir ossec.conf | Planificado
- CC-07 | 2026-12-06 | HU-06 | Túneles WireGuard a Cali y Guapi | Medio | Deshabilitar interfaz wg | Planificado
- CC-08 | 2026-12-09 | HU-04 | keepalived con VIP 192.168.30.10 | Medio | Detener keepalived | Planificado
- CC-09 | 2026-12-10 | HU-09 | TLS 1.2+ en ambos nodos | Bajo | Restaurar portal.conf | Planificado
- CC-10 | 2026-12-10 | HU-08 | Replicación ZFS a Cali y pg_dump | Medio | Deshabilitar replicación | Planificado
- CC-11 | 2026-12-11 | HU-02 | Procedimiento de restauración | Bajo | No aplica | Planificado
