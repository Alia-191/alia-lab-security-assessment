#!/bin/bash
# Starts the service for this server's role, using the files in /config.
set -e
# Copy a config file without Windows line endings and with safe permissions.
put() { tr -d '\r' < "$1" > "$2"; chmod "${3:-644}" "$2"; }

case "$ROLE" in
  files)
    put /config/smb.conf /etc/samba/smb.conf
    printf '%s\n%s\n' "$SMB_PASSWORD" "$SMB_PASSWORD" | smbpasswd -s -a accountant
    exec smbd --foreground --no-process-group --debug-stdout
    ;;
  admin)
    echo "root:$ROOT_PASSWORD" | chpasswd
    put /config/sshd_config /etc/ssh/sshd_config
    if [ -f /config/authorized_keys ]; then
      install -d -m 700 -o itadmin -g itadmin /home/itadmin/.ssh
      put /config/authorized_keys /home/itadmin/.ssh/authorized_keys 600
      chown itadmin:itadmin /home/itadmin/.ssh/authorized_keys
    fi
    # keep the same host keys when the container is recreated
    cp -a /hostkeys/. /etc/ssh/
    ssh-keygen -A
    cp -a /etc/ssh/ssh_host_* /hostkeys/
    mkdir -p /run/sshd /var/run/vsftpd/empty
    if [ "$FTP_ENABLED" = yes ]; then
      put /config/vsftpd.conf /etc/vsftpd.conf
      mkdir -p /srv/ftp/it
      cp /config/ftp/* /srv/ftp/it/
      chmod -R a+rX,go-w /srv/ftp
      vsftpd /etc/vsftpd.conf &
    fi
    exec /usr/sbin/sshd -D -e
    ;;
  monitor)
    put /config/snmpd.conf /etc/snmp/snmpd.conf 600
    exec snmpd -I -smux -f -Lo -C -c /etc/snmp/snmpd.conf udp:161
    ;;
  *) echo "Unknown ROLE: $ROLE"; exit 1 ;;
esac
