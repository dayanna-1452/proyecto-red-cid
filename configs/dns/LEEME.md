# DNS interno cid.lab (HU-21 / CC-20, aplicado el 2026-12-16)

| Rol | Equipo | IP | Archivos |
|---|---|---|---|
| ns1 (primario) | fw-bun | 192.168.x.2 | named.conf.options, named.conf.local-fw-bun, db.cid.lab, db.192.168 |
| ns2 (secundario) | fw-bun2 | 192.168.x.3 | named.conf.options, named.conf.local-fw-bun2 (zonas copiadas por AXFR) |

- BIND 9.20. Zona directa `cid.lab` e inversa `168.192.in-addr.arpa` (una sola zona para 192.168.0.0/16).
- **Recursión restringida:** `allow-query` y `allow-recursion` solo para la ACL `internas` (10, 20 y 30); el puerto 53 solo se abre en las interfaces internas de nftables (`th dport 53` en input).
- **Transferencias autenticadas:** TSIG `clave-transferencia` (hmac-sha256); el primario solo permite AXFR con la llave y notifica a ns2 firmando con ella. La llave NO se versiona.
- **Clientes:** pc-usuario usa 192.168.10.2 y 192.168.10.3 (desde HU-22 los entrega el DHCP).
- Con `dig` 9.20 la opción `-k archivo` da "permission denied" aun con sudo; para la prueba con llave se usó `-y hmac-sha256:clave-transferencia:<secreto leído del archivo>`.
