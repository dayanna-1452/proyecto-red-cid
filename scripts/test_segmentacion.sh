#!/usr/bin/env bash
# CP-04 (HU-01): ejecutar desde un equipo de la VLAN 10. Requiere nc y nmap.
BD=192.168.20.20; VIP=192.168.30.10
echo "== $(date '+%F %T') Prueba negativa usuarios -> BD =="
if nc -zv -w 3 $BD 5432 2>&1; then echo "RESULTADO: FALLA (la BD es alcanzable)"; else echo "RESULTADO: OK (conexión denegada)"; fi
nmap -Pn -p 5432,445,3389,22 $BD
echo "== Prueba positiva usuarios -> portal =="
curl -sk -o /dev/null -w "HTTP %{http_code}\n" https://$VIP/health
