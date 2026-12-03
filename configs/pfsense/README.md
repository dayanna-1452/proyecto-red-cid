# pfSense (HU-01, HU-14, HU-06)
- Exportar respaldo **antes** de cada cambio: Diagnostics > Backup & Restore > Download configuration.
  Guardarlo FUERA del repositorio (contiene hashes y llaves). El .gitignore bloquea `config-*.xml`.
- En este repositorio solo se versiona la matriz de reglas (`reglas_firewall.md`) y capturas sin datos sensibles.
