# SMB3 cifrado en srv-respaldo (requerimiento 3.2 / CC-28, aplicado el 2026-12-17)

- Samba 4.23.6. En `/etc/samba/smb.conf`, sección `[global]` (copia original en /root/smb.conf.original):
  ```
  server min protocol = SMB3
  smb encrypt = required
  disable netbios = yes
  ```
- Carpeta compartida:
  ```
  [compartido]
     path = /srv/compartido
     valid users = kescobar
     read only = no
     smb encrypt = required
  ```
- Usuario Samba `kescobar` (`smbpasswd -a`, contraseña propia, no versionada); nmbd desactivado.
- Firewall (fw-bun y fw-bun2): `iifname $USR oifname $SRV ip daddr 192.168.20.30 tcp dport 445 accept`.
- Resultado: solo SMB3 y siempre cifrado (AES-128-GCM) y firmado; aunque el cliente pida no cifrar, el servidor impone el cifrado.
