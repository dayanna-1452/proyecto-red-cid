# Proyecto red corporativa descentralizada – Tríada CID

Universidad del Valle – Sede Pacífico · Curso de Ciberseguridad · Segundo parcial
Integrante: Karent Dayanna Escobar Arroyo · Docente: César Yair Murillo

## Contenido
| Carpeta | Qué contiene |
|---|---|
| `configs/` | Configuraciones de pfSense, keepalived, Nginx, chrony, Wazuh y WireGuard (**solo plantillas, sin secretos**) |
| `scripts/` | Pruebas reproducibles (CP-xx) y respaldo/restauración |
| `diagramas/` | `arquitectura_red.drawio` (abrir en app.diagrams.net) |
| `matrices/` | `Matrices_Proyecto_CID.xlsx` (backlog, riesgos, AV, pruebas, cambios, métricas, burndown) |
| `actas/` | Actas AC-01 a AC-11 |
| `tablero/` | Exportación y capturas del tablero por sprint |
| `evidencias/EV-xx` | Capturas y salidas de cada prueba, nombradas `EV-xx_AAAA-MM-DD_descripcion.png` |
| `docs/` | Informe Word y PDF |

## Convenciones
- IDs: EP-xx épica, HU-xx historia, TK-xx tarea, R-xx riesgo, AV-xx amenaza/vulnerabilidad, CP-xx prueba, EV-xx evidencia, CC-xx cambio, AC-xx acta.
- Mensaje de commit: `CC-03 HU-01: crea VLAN 10/20/30/99`.
- Antes de cada `git push` ejecutar `scripts/buscar_secretos.sh`.

## Trazabilidad
| HU | Cambio | Prueba | Evidencia |
|---|---|---|---|
| HU-05 | — | CP-01 | EV-01 |
| HU-14 | CC-02 | CP-02 | EV-02 |
| HU-15 | CC-01 | CP-03 | EV-03 |
| HU-01 | CC-03, CC-04 | CP-04 | EV-04 |
| HU-07 | CC-05 | CP-05 | EV-05 |
| HU-03 | CC-06 | CP-06 | EV-06 |
| HU-06 | CC-07 | CP-07 | EV-07 |
| HU-04 | CC-08 | CP-08 | EV-08 |
| HU-09 | CC-09 | CP-09 | EV-09 |
| HU-08 | CC-10 | CP-10 | EV-10 |
| HU-02 | CC-11 | CP-11 | EV-11 |
