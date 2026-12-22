#!/bin/bash
# Progress check for the Nilora lab: tells you which findings are still open.
# It is not an assessment. Find and prove each weakness by hand first.
#   OPEN     the weakness is still there
#   FIXED    the service answers and the weakness is gone
#   BLOCKED  the server cannot be reached from the office network
WEB=10.10.10.10 FILES=10.10.10.20
# db, cache, admin and monitor move to other networks once you segment.
DB=10.10.10.30 CACHE=10.10.10.40 ADMIN=10.10.10.50 MONITOR=10.10.10.60
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT

up()  { timeout 3 bash -c "</dev/tcp/$1/$2" 2>/dev/null; }
say() { printf '%-5s %-8s %s\n' "$1" "$2" "$3" > "$tmp/$1"; }
# verdict ID "title" command... : OPEN when the command succeeds, else FIXED
verdict() { local id=$1 t=$2; shift 2; if "$@" >/dev/null 2>&1; then say "$id" OPEN "$t"; else say "$id" FIXED "$t"; fi; }
# need HOST PORT ID "title": reports BLOCKED and fails when the port is closed
need() { up "$1" "$2" || { say "$3" BLOCKED "$4"; return 1; }; }

n01() { local t="Database accepts connections without a password"
  need $DB 5432 N-01 "$t" && verdict N-01 "$t" timeout 8 psql -w -h $DB -U postgres -d nilora -c 'select 1'; }
n02() { local t="Redis has no authentication"
  need $CACHE 6379 N-02 "$t" || return
  redis() { timeout 8 redis-cli -h $CACHE ping | grep -q PONG; }; verdict N-02 "$t" redis; }
n03() { local t="Root can log in over SSH with the leaked password"
  need $ADMIN 22 N-03 "$t" && verdict N-03 "$t" timeout 10 sshpass -p Nilora2024 ssh \
    -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o PubkeyAuthentication=no root@$ADMIN true; }
n04() { local t="Anonymous FTP exposes IT notes"
  if up $ADMIN 21; then verdict N-04 "$t" curl -s -m 8 ftp://$ADMIN/it/
  elif up $ADMIN 22; then say N-04 FIXED "$t"; else say N-04 BLOCKED "$t"; fi; }
n05() { local t="Payroll share is open to guests"
  need $FILES 445 N-05 "$t" && verdict N-05 "$t" timeout 10 smbclient -N //$FILES/payroll -c ls; }
n06() { local t="Backup file with credentials is on the website"
  need $WEB 443 N-06 "$t" && verdict N-06 "$t" curl -skf -m 8 https://$WEB/backup/site-backup.env; }
n07() { local t="Flat network: office can reach the internal servers"
  if up $DB 5432 || up $CACHE 6379 || up $ADMIN 22 || up 10.10.20.30 5432 || up 10.10.20.40 6379 || up 10.10.30.50 22
  then say N-07 OPEN "$t"; elif up $WEB 443; then say N-07 FIXED "$t"; else say N-07 BLOCKED "$t"; fi; }
n08() { local t="File server allows SMBv1 or does not require signing"
  need $FILES 445 N-08 "$t" || return
  nmap -Pn -p445 --script smb-protocols,smb2-security-mode $FILES > "$tmp/smb.txt" 2>&1
  if ! grep -q 'smb2-security-mode' "$tmp/smb.txt"; then say N-08 UNKNOWN "$t"
  else verdict N-08 "$t" grep -qE 'SMBv1|NT LM 0.12|not required|signing disabled' "$tmp/smb.txt"; fi; }
n09() { local t="SNMP answers to the community name 'public'"
  if timeout 6 snmpget -v2c -c public -t 2 -r 1 $MONITOR 1.3.6.1.2.1.1.5.0 >/dev/null 2>&1; then say N-09 OPEN "$t"
  elif ping -c1 -W2 $MONITOR >/dev/null 2>&1; then say N-09 FIXED "$t"; else say N-09 BLOCKED "$t"; fi; }
n10() { local t="Website allows old TLS or has an expired certificate"
  need $WEB 443 N-10 "$t" || return
  tls() { nmap -Pn -p443 --script ssl-enum-ciphers $WEB | grep -qE 'TLSv1\.[01]' ||
    ! echo | openssl s_client -connect $WEB:443 2>/dev/null | openssl x509 -checkend 0 -noout; }
  verdict N-10 "$t" tls; }
n11() { local t="SSH offers outdated algorithms"
  need $ADMIN 22 N-11 "$t" || return
  nmap -Pn -p22 --script ssh2-enum-algos $ADMIN > "$tmp/ssh.txt" 2>&1
  if ! grep -q kex_algorithms "$tmp/ssh.txt"; then say N-11 UNKNOWN "$t"
  else verdict N-11 "$t" grep -qE 'group1-sha1|group14-sha1|-cbc|hmac-md5|hmac-sha1' "$tmp/ssh.txt"; fi; }
n12() { local t="Website works without encryption, headers missing"
  need $WEB 80 N-12 "$t" || return
  http() { [ "$(curl -s -o /dev/null -m 8 -w '%{http_code}' http://$WEB/)" = 200 ] ||
    ! curl -skI -m 8 https://$WEB/ | grep -qi '^strict-transport-security' ||
    curl -skI -m 8 https://$WEB/ | grep -qiE '^server: nginx/'; }
  verdict N-12 "$t" http; }

for i in 01 02 03 04 05 06 07 08 09 10 11 12; do "n$i" & done; wait
cat "$tmp"/N-* | tee "$tmp/all"
echo "---"
echo "Open: $(grep -c ' OPEN ' "$tmp/all")   Fixed: $(grep -c ' FIXED ' "$tmp/all")   Blocked: $(grep -c ' BLOCKED ' "$tmp/all")   of 12"
