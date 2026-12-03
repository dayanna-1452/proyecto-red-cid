#!/usr/bin/env bash
# CP-04 (HU-01): ejecutar en pc-usuario (192.168.10.10). Comandos usados en EV-04 (2026-12-03).
BD=192.168.20.20; VIP=192.168.30.10
hostname; date
echo "== Negativa: usuarios -> BD (debe fallar) =="
ping -c 2 -W 2 $BD
nc -zv -w 3 $BD 5432
nc -zv -w 3 $BD 22
echo "== Positiva: usuarios -> portal por HTTP (debe responder) =="
curl -s http://$VIP
echo "== Negativa: usuarios -> SSH del portal (debe fallar) =="
nc -zv -w 3 $VIP 22
# En portal1:  nc -zv -w 3 192.168.20.20 5432        -> succeeded
# En fw-bun:   sudo journalctl -k | grep FW-DENEGADO | tail -5
