#!/usr/bin/env bash
# HU-12: compara cada respaldo del RAIDZ con su hash SHA-256 original.
# Instalado en srv-respaldo como /usr/local/bin/zfs_verificar.sh.
set -uo pipefail
cd /zfs/respaldos/facturacion || exit 1
OK=0; MAL=0
for f in *.dump; do
  [ -e "$f" ] || continue
  esperado=$(cut -d' ' -f1 "$f.sha256")
  real=$(sha256sum "$f" | cut -d' ' -f1)
  if [ "$esperado" = "$real" ]; then echo "OK    $f"; OK=$((OK+1)); else echo "MAL   $f"; MAL=$((MAL+1)); fi
done
echo "Archivos OK: $OK  -  con error: $MAL"
