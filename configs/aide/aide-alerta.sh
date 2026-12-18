#!/bin/sh
# HU-03 / CC-33 – Revisión AIDE: el reporte va siempre al registro central (AIDE-CID)
# y, si hay diferencias o error, un aviso al celular por ntfy (como las alertas de Monit).
# Instalado en portal1 y portal2 como /usr/local/bin/aide-alerta.sh (755). El tema de ntfy está en
# /etc/aide/ntfy_topic (600, root, NO versionado; copiado de /etc/monit/ntfy_topic de srv-respaldo).
OUT=$(/usr/bin/aide --config=/etc/aide/aide-cid.conf --check 2>&1); RC=$?
printf '%s\n' "$OUT" | /usr/bin/logger -t AIDE-CID
[ "$RC" -eq 0 ] && exit 0
RUTAS=$(printf '%s\n' "$OUT" | grep -oE '^[fdl][^:]*: /[^ ]+' | sed 's/^[^:]*: //' | sort -u | head -5 | tr '\n' ' ')
MSG="AIDE en $(hostname): cambios no autorizados (codigo $RC): ${RUTAS:-ver registro central}"
/usr/bin/logger -t AIDE-ALERTA "$MSG"
/usr/bin/curl -s -m 10 -H "Title: Alerta CID - integridad" -H "Priority: high" -d "$MSG" "https://ntfy.sh/$(cat /etc/aide/ntfy_topic)" > /dev/null || true
