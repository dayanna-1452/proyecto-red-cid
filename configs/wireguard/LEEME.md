# Túnel WireGuard Buenaventura ↔ Cali (HU-06 / CC-30, 2026-12-17)

En el laboratorio, **srv-respaldo** hace de **sede Cali** y **fw-bun** de firewall de **Buenaventura**. El túnel permite que Cali consulte y respalde la base de datos de Buenaventura sin que PostgreSQL viaje en claro por la red.

```
  CALI (srv-respaldo)                        BUENAVENTURA (fw-bun)
  wg0 = 10.99.0.2   ═══ WireGuard UDP 51820 ═══   wg0 = 10.99.0.1 ──DNAT 5432──► srv-bd 192.168.20.20
```

| Elemento | Valor |
|---|---|
| Red del túnel | 10.99.0.0/30 |
| fw-bun | wg0 10.99.0.1, escucha UDP 51820 |
| srv-respaldo (Cali) | wg0 10.99.0.2, Endpoint 192.168.20.2:51820, keepalive 25 s |
| Cifrado | Curve25519 + ChaCha20-Poly1305 (WireGuard); además TLS 1.3 de PostgreSQL dentro del túnel |
| Servicio | wg-quick@wg0 habilitado en las dos máquinas (arranca solo) |

## Reglas
- **nftables (fw-bun):**
  - input: `iifname $SRV ip saddr 192.168.20.30 udp dport 51820 accept`.
  - forward: `iifname "wg0" oifname $SRV ip saddr 10.99.0.2 ip daddr 192.168.20.20 tcp dport 5432 accept`. Desde el túnel, Cali solo llega a PostgreSQL de srv-bd.
  - nat prerouting: `iifname "wg0" ip daddr 10.99.0.1 tcp dport 5432 dnat to 192.168.20.20`.
  - Copia previa en `/root/nftables.antes-wireguard`.
- **pg_hba (srv-bd):** `hostssl facturacion respaldo 10.99.0.2/32 scram-sha-256`. El DNAT no cambia el origen, así que PostgreSQL ve la IP del túnel (10.99.0.2).

## Llaves
- Cada máquina generó su par con `wg genkey | tee /etc/wireguard/privada.key | wg pubkey`, con `umask 077`. **La llave privada nunca sale de la máquina** y no está en el repositorio.
- Solo se intercambiaron las llaves públicas (scp por la VPN de gestión). Las plantillas `wg0-*.conf` tienen la privada sustituida por un marcador.

## Limitaciones
- El túnel termina en fw-bun (Endpoint 192.168.20.2, su IP real). fw-bun2 no tiene wg0: si fw-bun cae, el túnel se interrumpe hasta que vuelva. En producción el endpoint sería la IP pública del sitio, con wg0 en los dos firewalls o en la IP virtual.
- Guapi no está representada (sin VM; límite de 8 GB de RAM). Se añadiría como otro `[Peer]` (10.99.0.6/30) con la misma plantilla.
- Cali simulada en la misma red "servidores": el túnel viaja por la red interna del laboratorio y no por Internet. La prueba demuestra el cifrado (solo UDP 51820 visible) y el control de acceso, no la latencia WAN.
