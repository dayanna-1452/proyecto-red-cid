# Matriz de flujos – denegación por defecto (HU-01 / CC-04)
| Origen | Destino | Puerto | Acción |
|---|---|---|---|
| VLAN 10 Usuarios | VIP portal 192.168.30.10 | TCP 443 | Permitir |
| VLAN 10 Usuarios | Correo 192.168.30.25 | TCP 587, 993 | Permitir |
| VLAN 10 Usuarios | VLAN 20 Servidores | Todos | Denegar y registrar |
| VLAN 10 Usuarios | VLAN 99 Gestión | Todos | Denegar y registrar |
| Nodos portal .11/.12 | BD 192.168.20.20 | TCP 5432 | Permitir |
| DMZ | VLAN 10 / VLAN 99 | Todos | Denegar y registrar |
| Internet | Portal / correo (NAT) | TCP 443, 25 | Permitir |
| VLAN 99 Gestión | Todas | TCP 22, 443, 8006 | Permitir |
| Todas | 192.168.99.1 | UDP 123 (NTP) | Permitir |
| Todas | Wazuh 192.168.99.20 | TCP 1514/1515, UDP 514 | Permitir |
| NAS Cali (túnel) | NAS Buenaventura | TCP 22 | Permitir |
| Cualquiera | Cualquiera | Todos | Denegar (regla final, con log) |
