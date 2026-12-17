# Red de invitados (VLAN 50 de la figura del enunciado / CC-28, aplicado el 2026-12-17)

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
