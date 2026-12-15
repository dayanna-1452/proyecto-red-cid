#!/usr/bin/env bash
# HU-13 / CC-18: envía la alerta de Monit al registro central y al celular (ntfy).
# Instalado en srv-respaldo como /usr/local/bin/alerta.sh. El tema de ntfy está en /etc/monit/ntfy_topic (NO versionado).
MSG="${MONIT_SERVICE:-?}: ${MONIT_DESCRIPTION:-sin detalle} (${MONIT_EVENT:-?})"
logger -t ALERTA-CID "$MSG"
curl -s -m 10 -H "Title: Alerta CID" -d "$MSG" "https://ntfy.sh/$(cat /etc/monit/ntfy_topic)" > /dev/null || true
