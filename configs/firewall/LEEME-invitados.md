# Red de invitados (VLAN 50 de la figura del enunciado / CC-28 y CC-31, aplicado el 2026-12-17)

- **fw-bun**: 5.ª tarjeta de red agregada con VBoxManage (la interfaz gráfica de VirtualBox solo muestra 4):
  `VBoxManage modifyvm "fw-bun" --nic5 intnet --intnet5 invitados --cableconnected5 on` → interfaz **enp0s16**, IP **192.168.50.1/24**
  (`ip addr add` + `netplan set ethernets.enp0s16.addresses=[192.168.50.1/24]`, sin `netplan apply` para no borrar las IP virtuales de keepalived).
- **nftables** (`/etc/nftables.conf`, copia previa en /root/nftables.antes-invitados):
  - `define INV = enp0s16`
  - input: `iifname $INV udp dport 67 accept` (DHCP)
  - forward: `iifname $INV oifname $WAN accept` (solo Internet; todo lo demás cae en `FW-DENEGADO`)
- **Kea DHCP** (fw-bun): interfaz enp0s16 y subred 192.168.50.0/24, rango .100–.200, puerta de enlace .1 y **DNS públicos** 1.1.1.1 / 9.9.9.9
  (los invitados no usan los DNS internos ni ven la zona cid.lab). Las opciones de la red de usuarios pasaron a su propia subred.
- Simplificación aceptada: la red de invitados solo existe en fw-bun (sin VRRP), porque no es un servicio crítico; si fw-bun cae, los invitados pierden Internet y la operación de la empresa no se afecta.

## Incidencias
- `kea-dhcp4 -t` ejecutado a mano responde "Unable to open file" (permisos del binario de verificación); el servicio sí carga el archivo (registro: subred 192.168.50.0/24).
- Las primeras pruebas no recibían IP porque Kea no se había reiniciado con la subred nueva; también faltaba `add` en un `ip addr` manual.

## VLAN 802.1Q real (CC-31, 2026-12-17)
Desde CC-31 la red de invitados ya no va "sin etiqueta": las tramas llevan la etiqueta **802.1Q id 50**.

- **fw-bun**: subinterfaz `vlan50` sobre `enp0s16` (`ip link add link enp0s16 name vlan50 type vlan id 50`), con la IP 192.168.50.1/24. `enp0s16` queda sin IP.
  - Persistencia: `configs/firewall/netplan-vlan50-fw-bun.yaml`, escrito con `netplan set` y validado con `netplan generate`, sin `netplan apply`.
- **nftables**:
  - `define INV = vlan50`.
  - Regla nueva al inicio de input: `iifname "enp0s16" counter log prefix "FW-SIN-VLAN " drop`. Toda trama de invitados **sin etiqueta** se bloquea y se registra.
- **Kea**: escucha en `enp0s8` y `vlan50`, ya no en `enp0s16`. Un equipo sin la etiqueta 50 no recibe IP.
- **pc-usuario** (como invitado): `configs/firewall/pc-usuario-vlan/vlaninv` (`sin` / `con` / `off`) y `50-vlan50.network` (DHCP en vlan50).
- **Copias previas** en fw-bun: `/root/nftables.antes-vlan`, `/root/kea-dhcp4.antes-vlan`, `/root/netplan.antes-vlan/`.
- **Reversión**:
  - restaurar las tres copias;
  - `ip link del vlan50` y volver a poner la IP en `enp0s16`;
  - reiniciar Kea.
- **Incidencias**:
  - El primer intento con `netplan set` campo por campo falló ("vlan50: missing 'link' property"), porque cada `set` se valida por separado. Se resolvió con un solo `set` de la VLAN completa.
  - Las primeras pruebas sin etiqueta no llegaban a fw-bun porque pc-usuario seguía en la red "usuarios". Se cambió el adaptador a "invitados".
  - En la consola de VirtualBox (teclado en inglés) hubo errores al escribir `curl -I https://…`; se usó `curl google.com`.
