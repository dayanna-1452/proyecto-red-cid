# VPN de gestión con doble factor (HU-11 / CC-19, aplicada el 2026-12-15)

| Elemento | Valor |
|---|---|
| Servidor | OpenVPN 2.6 en fw-bun (`openvpn-server@gestion`), UDP 1194; VirtualBox reenvía 127.0.0.1:1194/UDP del anfitrión |
| Red de gestión | 192.168.99.0/24 (fw-bun = .1; clientes desde .2) |
| Rutas enviadas | 192.168.10.0/24, 192.168.20.0/24, 192.168.30.0/24 |
| Cifrado | TLS ≥ 1.2 (negociado TLS 1.3), ECDHE X25519, datos AES-256-GCM, tls-crypt |
| Factor 1 | Certificado de cliente `administrador` (CA propia CA-VPN-CID, easy-rsa 3.2.5) con llave privada cifrada por frase secreta |
| Factor 2 | Código TOTP de 6 dígitos (Google Authenticator) validado por PAM (`pam_google_authenticator`, sin reutilización, 3 intentos / 30 s) |
| Cliente | OpenVPN Connect 3.9 en Windows |

## Firewall (configs/firewall/nftables.conf, fw-bun y fw-bun2)
- Se eliminó `iifname $WAN tcp dport 22 accept`: ya no hay SSH desde el anfitrión/Internet (127.0.0.1:2222 y :2223 dejan de responder).
- `iifname $WAN udp dport 1194 accept` (solo fw-bun): entrada de la VPN.
- `ip saddr 192.168.99.0/24 tcp dport 22 accept`: SSH a los firewalls solo desde la red de gestión.
- `iifname "tun0" oifname { USR, SRV, DMZ } ip saddr 192.168.99.0/24 tcp dport 22 accept`: desde la VPN solo SSH hacia las tres redes; sin salida a Internet ni otros puertos.
- Desde la red de usuarios no hay SSH a servidores ni firewalls (política por defecto: denegar).
- fw-bun2: ruta `192.168.99.0/24 via 192.168.20.2` en netplan (enp0s9) para responder a la VPN.

## Problemas encontrados en la implementación
1. `easyrsa build-client-full` falló porque la frase quedaba vacía al pegar el comando; se creó con `--passout=env:FRASE` (frase leída con `read -s`, mínimo 8 caracteres).
2. `pam_google_authenticator` no podía leer `~/.google_authenticator`: la unidad `openvpn-server@.service` tiene `ProtectHome=true`. El secreto se movió a `/etc/openvpn/google-auth/administrador` (root, 600) y PAM usa `secret=/etc/openvpn/google-auth/${USER} user=root`.

## Acceso administrativo desde ahora
Conectar la VPN (usuario `administrador` + código del celular + frase secreta) y luego `ssh administrador@<IP>`: fw-bun 192.168.99.1, fw-bun2 192.168.20.3, srv-bd 192.168.20.20, srv-respaldo 192.168.20.30, portal1/2 192.168.30.11/12, pc-usuario 192.168.10.10. Respaldo: consola de VirtualBox.

## Limitaciones
- La VPN termina solo en fw-bun: si fw-bun cae, la administración remota se hace por la consola de VirtualBox (fw-bun2 no tiene servidor VPN).
- La CA de la VPN (llave sin frase) está en fw-bun (~/ca-vpn); en producción iría fuera de línea.
- Los códigos de emergencia del TOTP quedan en el archivo del secreto; deben guardarse fuera del sistema.
