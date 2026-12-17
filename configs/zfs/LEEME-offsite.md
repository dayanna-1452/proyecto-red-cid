# Copia fuera de sitio (regla 3-2-1, requerimiento 3.3 / CC-29, 2026-12-17)

| Copia | Dónde | Medio |
|---|---|---|
| 1 | srv-bd: base de datos facturacion (LUKS) | disco de srv-bd |
| 2 | srv-respaldo: pg_dump + SHA-256 en /respaldos (LUKS) y RAIDZ cifrado `tanque/respaldos` con snapshots | discos de srv-respaldo |
| 2b | srv-bd: réplica ZFS cifrada e inmutable (`destino/copias/respaldos`) | disco propio de srv-bd |
| **3 (fuera de sitio)** | **OneDrive** de la usuaria (`OneDrive\CID-offsite`), sincronizado con la nube | almacenamiento en la nube |

## Procedimiento
1. srv-respaldo: `zfs send -w <último snapshot de tanque/respaldos> > /tmp/offsite_respaldos.zfs` (envío *raw*: el flujo sale cifrado con AES-256-GCM, sin la llave) + `sha256sum`.
2. Windows: `scp kescobar@192.168.20.30:/tmp/offsite_respaldos.zfs* $env:OneDrive\CID-offsite\` (por la VPN de gestión con la llave de kescobar).
3. Verificación: `Get-FileHash` igual al SHA-256 de origen; búsqueda de texto ("factura", "INSERT", "COPY") en el archivo → 0 coincidencias.
4. Prueba de restauración: devolver el archivo, `zfs receive -u tanque/prueba-offsite` (keystatus unavailable), `zfs load-key -L file:///etc/zfs/llaves/tanque.key`, montar y comparar el SHA-256 de cada archivo con el snapshot original → idénticos; luego `zfs destroy -r tanque/prueba-offsite`.

## Notas
- La llave de ZFS **no** sale de srv-respaldo: la copia en la nube es ilegible sin ella. La llave debe custodiarse aparte (por ejemplo, impresa o en un gestor de contraseñas), porque sin ella la copia externa no sirve.
- En producción el paso 1–2 se programaría (rclone hacia un almacenamiento de objetos o envío ZFS a otra sede); en el laboratorio se hace bajo demanda.
