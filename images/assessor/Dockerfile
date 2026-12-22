FROM ubuntu:24.04
RUN apt-get update \
 && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
      nmap smbclient redis-tools postgresql-client snmp ssh-audit sshpass \
      openssh-client openssl curl iputils-ping ca-certificates nano less \
 && rm -rf /var/lib/apt/lists/*
COPY check.sh /usr/local/bin/check
RUN chmod +x /usr/local/bin/check
WORKDIR /evidence
CMD ["sleep", "infinity"]
