#!/usr/bin/env bash
# CP-08 (HU-04): ejecutar en pc-usuario. Mientras corre, apagar portal1 en VirtualBox
# (Cerrar -> Apagar la máquina) y contar las líneas SIN-RESPUESTA. Comando usado en EV-08 (2026-12-03).
VIP=${1:-192.168.30.10}
hostname
for i in $(seq 1 40); do
  echo "$(date +%T) $(curl -s -m 2 http://$VIP || echo SIN-RESPUESTA)"
  sleep 1
done
# Luego en portal2:  ip -4 addr show enp0s3 | grep inet; sudo journalctl -u keepalived | grep -i state | tail -3
