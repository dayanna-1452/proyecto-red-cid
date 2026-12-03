#!/usr/bin/env bash
# CP-08 (HU-04): mide segundos sin respuesta de la VIP mientras se detiene el nodo 1.
VIP=${1:-192.168.30.10}; FIN=$((SECONDS+120)); caida=""; max=0
echo "Monitoreando https://$VIP/health por 120 s. Detenga el nodo 1 ahora (systemctl stop keepalived nginx)."
while [ $SECONDS -lt $FIN ]; do
  t=$(date +%s.%N)
  r=$(curl -sk -m 1 https://$VIP/health || true)
  if [ -z "$r" ]; then [ -z "$caida" ] && caida=$t && echo "$(date +%T) SIN RESPUESTA"
  else
    if [ -n "$caida" ]; then d=$(awk -v a="$t" -v b="$caida" 'BEGIN{printf "%.1f", a-b}'); echo "$(date +%T) recuperado en ${d}s -> $r"; max=$d; caida=""; fi
  fi
  sleep 0.5
done
echo "Interrupción máxima medida: ${max}s (umbral ≤ 5 s)"
