#!/usr/bin/env bash
# CP-03 (HU-15): busca secretos en todo el historial. Debe imprimir "0 coincidencias".
# Se excluye PGPASSWORD="$(sudo awk … .pgpass)": no es un secreto, lee la contraseña del archivo .pgpass de la máquina al ejecutarse.
n=$(git grep -n -i -E 'password *=|BEGIN .*PRIVATE KEY|token *=|PrivateKey *= *[A-Za-z0-9+/]{40}' $(git rev-list --all) -- . ':!scripts/buscar_secretos.sh' | grep -v -E 'PGPASSWORD="\$\(sudo awk ' | wc -l)
echo "$n coincidencias"; [ "$n" -eq 0 ]
