#!/usr/bin/env bash
# CP-02 (HU-14): ejecutar en cada equipo interno; la fuente debe ser su puerta de enlace con ^*
hostname; date '+%F %T %Z'; chronyc sources -n; chronyc tracking | grep -E "Reference ID|System time|Last offset"
