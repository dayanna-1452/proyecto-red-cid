# Proyecto red corporativa descentralizada – Tríada CID

Universidad del Valle – Sede Pacífico · Curso de Ciberseguridad · Segundo parcial
Integrante: Karent Dayanna Escobar Arroyo · Docente: César Yair Murillo

## Laboratorio implementado (VirtualBox)
| Máquina | Papel | Red interna | IP |
|---|---|---|---|
| fw-bun | Firewall/router nftables, servidor NTP | NAT · usuarios · servidores · dmz | DHCP · 192.168.10.1 · 192.168.20.1 · 192.168.30.1 |
| pc-usuario | Estación de usuario | usuarios | 192.168.10.10 |
| srv-bd | PostgreSQL (facturación) | servidores | 192.168.20.20 |
| portal1 / portal2 | Nginx + keepalived (VIP 192.168.30.10) | dmz | 192.168.30.11 / .12 |

Administración: solo SSH desde el anfitrión (`ssh -p 2222 administrador@127.0.0.1`) y desde fw-bun hacia las demás.

## Contenido
| Carpeta | Qué contiene |
|---|---|
| `configs/` | Configuraciones aplicadas: `firewall/` (nftables, netplan), `chrony/`, `postgresql/`, `keepalived/`, `nginx/`. Secretos reemplazados por `<SECRETO>` |
| `scripts/` | Pruebas reproducibles (CP-02, CP-04, CP-08) y respaldo/restauración (Sprint 4) |
| `diagramas/` | `arquitectura_red.drawio` (abrir en app.diagrams.net), PNG y SVG – arquitectura al 2026-12-17 |
| `matrices/` | `Matrices_Proyecto_CID.xlsx` (backlog, riesgos, AV, pruebas, cambios, métricas, burndown) |
| `actas/` | Actas AC-01 a AC-13 |
| `tablero/` | Exportación (CSV) y captura del tablero por corte |
| `evidencias/EV-xx` | Capturas de cada prueba, nombradas `EV-xx_AAAA-MM-DD_descripcion.png` |
| `docs/` | Informe final (Word y PDF), informe del segundo parcial, `Plan_Continuidad.md` (RTO/RPO) y `Guion_Sustentacion.md` |

## Convenciones
- IDs: EP-xx épica, HU-xx historia, TK-xx tarea, R-xx riesgo, AV-xx amenaza/vulnerabilidad, CP-xx prueba, EV-xx evidencia, CC-xx cambio, AC-xx acta, DEC-xx decisión, IMP-xx impedimento.
- Mensaje de commit: `CC-04 HU-01: nftables con denegación por defecto`.
- Antes de cada commit ejecutar `scripts/buscar_secretos.sh`.

## Trazabilidad y estado (2026-12-17)
| HU | Cambio | Prueba | Evidencia | Estado |
|---|---|---|---|---|
| HU-15 | CC-01 | CP-03 | EV-03 | Hecho (2026-12-03) |
| HU-14 | CC-02 | CP-02 | EV-02 | Hecho (aceptada el 2026-12-11) |
| HU-01 | CC-03, CC-04, CC-12 | CP-04 | EV-04 | Hecho (aceptada el 2026-12-11) |
| HU-04 | CC-08 | CP-08 | EV-08 | Hecho (aceptada el 2026-12-11) |
| HU-05 | — | CP-01 | EV-01 | Hecho (aceptada el 2026-12-11) |
| HU-09 | CC-09 | CP-09 | EV-09 | Hecho (2026-12-11, arrastre del Sprint 2) |
| HU-07 | CC-05 | CP-05 | EV-05 | Hecho (2026-12-12) |
| HU-03 | CC-06 | CP-06 | EV-06 | Hecho (2026-12-14) |
| HU-08 | CC-10 | CP-10 | EV-10 | Hecho (2026-12-14) |
| HU-02 | CC-11 | CP-11 | EV-11 | Hecho (2026-12-14) |
| HU-06 | CC-07 (cancelado), CC-30 | CP-37 | EV-36 | Parcial: túnel con Cali hecho (2026-12-17); Guapi como trabajo futuro (DEC-15) |
| HU-13 | CC-18 | CP-17 | EV-17 | Hecho (2026-12-15) |
| HU-11 | CC-19 | CP-18 | EV-18 | Hecho (2026-12-15) |
| HU-12 | CC-17, CC-23 | CP-16, CP-22 | EV-16, EV-22 | Hecho (2026-12-15; réplica a srv-bd 2026-12-16) |
| HU-10 | CC-24 | CP-24 | EV-23 | Hecho (2026-12-16) |
| HU-16 | CC-26 | CP-30 | EV-29 | Hecho (2026-12-17) |
| HU-17 | CC-14 | CP-13 | EV-13 | Hecho (2026-12-14) |
| HU-18 | CC-15 | CP-14 | EV-14 | Hecho (2026-12-15) |
| HU-19 | CC-16 | CP-15 | EV-15 | Hecho (2026-12-15) |
| HU-20 | CC-13 | CP-12 | EV-12 | Hecho (2026-12-14) |
| HU-21 | CC-20 | CP-19 | EV-19 | Hecho (2026-12-16) |
| HU-22 | CC-21 | CP-20 | EV-20 | Hecho (2026-12-16) |
| HU-23 | CC-22 | CP-21 | EV-21 | Hecho (2026-12-16) |
| HU-24 | CC-24 | CP-23 | EV-23 | Hecho (2026-12-16) |
| HU-25 | CC-26 | CP-31 | EV-30 | Hecho (2026-12-17) |
