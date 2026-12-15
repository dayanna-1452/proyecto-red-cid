#!/bin/sh
# HU-13: devuelve 0 solo si el RAIDZ tanque está sano (usado por Monit en srv-respaldo)
/usr/sbin/zpool status -x tanque | grep -q "is healthy"
