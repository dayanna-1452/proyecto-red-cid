#!/usr/bin/env bash
# HU-24 / HU-10 / CC-24 – srv-correo: configuración de Postfix 3.10.6 aplicada con postconf (2026-12-16)
set -e
postconf -e 'myhostname = correo.cid.lab' 'mydomain = cid.lab' 'myorigin = $mydomain' 'mydestination = $myhostname, $mydomain, srv-correo, localhost' 'inet_interfaces = all' 'inet_protocols = ipv4' 'home_mailbox = Maildir/' 'smtpd_banner = $myhostname ESMTP' 'disable_vrfy_command = yes'
# TLS 1.2+; AUTH solo dentro de TLS; autenticación contra Dovecot
postconf -e 'smtpd_tls_cert_file = /etc/ssl/correo/correo.crt' 'smtpd_tls_key_file = /etc/ssl/correo/correo.key' 'smtpd_tls_security_level = may' 'smtpd_tls_protocols = >=TLSv1.2' 'smtpd_tls_mandatory_protocols = >=TLSv1.2' 'smtpd_tls_auth_only = yes' 'smtpd_sasl_type = dovecot' 'smtpd_sasl_path = private/auth'
# Puerto 25: solo correo para cid.lab, con revisión SPF; milters DKIM (8891) y DMARC (8893)
postconf -e 'smtpd_recipient_restrictions = reject_unauth_destination, check_policy_service unix:private/policyd-spf' 'policyd-spf_time_limit = 3600' 'milter_default_action = accept' 'smtpd_milters = inet:127.0.0.1:8891, inet:127.0.0.1:8893' 'non_smtpd_milters = inet:127.0.0.1:8891'
# Puerto 587 (submission): STARTTLS obligatorio y usuario autenticado; lo enviado se firma (ORIGINATING)
postconf -M 'submission/inet=submission inet n - n - - smtpd'
postconf -P 'submission/inet/syslog_name=postfix/submission' 'submission/inet/smtpd_tls_security_level=encrypt' 'submission/inet/smtpd_sasl_auth_enable=yes' 'submission/inet/smtpd_client_restrictions=permit_sasl_authenticated,reject' 'submission/inet/smtpd_recipient_restrictions=permit_sasl_authenticated,reject' 'submission/inet/milter_macro_daemon_name=ORIGINATING'
postconf -M 'policyd-spf/unix=policyd-spf unix - n n - 0 spawn user=policyd-spf argv=/usr/bin/policyd-spf'
chown root:root /var/spool/postfix/etc/resolv.conf
postfix check && systemctl restart postfix
