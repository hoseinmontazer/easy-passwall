#!/bin/sh
# Install easy-passwall on an OpenWrt router.
#   ROUTER=192.168.1.1 SSH_PORT=22 ./install.sh [--https]
# --https also installs certs/router.{crt,key} (create them with scripts/make-certs.sh)
set -e
cd "$(dirname "$0")"; . scripts/lib.sh
tar -C www -cf - easy cgi-bin/easy-pw cgi-bin/easy-pw-admin | rs 'tar -C /www -xf - && chmod +x /www/cgi-bin/easy-pw /www/cgi-bin/easy-pw-admin'
rs '[ -f /etc/easy-pw.conf ] || printf "PIN_HASH=\"\"\nCHECK_URL=\"https://www.google.com/generate_204\"\n" > /etc/easy-pw.conf'
if [ "$1" = "--https" ]; then
  [ -f certs/router.crt ] || { echo "run scripts/make-certs.sh first"; exit 1; }
  rs 'cp /etc/uhttpd.crt /etc/uhttpd.crt.bak; cp /etc/uhttpd.key /etc/uhttpd.key.bak' || true
  rs 'cat > /etc/uhttpd.crt' < certs/router.crt
  rs 'cat > /etc/uhttpd.key && chmod 600 /etc/uhttpd.key' < certs/router.key
  rs '/etc/init.d/uhttpd restart'
fi
echo "OK  ->  http://$ROUTER/easy/   (https://$ROUTER/easy/ after installing certs/ca.crt on the phone)"
