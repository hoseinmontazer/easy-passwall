#!/bin/sh
# Create a private CA + a server cert for the router IP (needed for a fully installable PWA).
#   ./scripts/make-certs.sh 192.168.1.1
# Install certs/ca.crt on each phone ONCE (Android: Settings > Security > Install a certificate > CA certificate).
set -e
IP=${1:?usage: make-certs.sh <router-ip>}
cd "$(dirname "$0")/.."; mkdir -p certs; cd certs; umask 077
[ -f ca.key ] || {
  openssl ecparam -genkey -name prime256v1 -noout -out ca.key
  openssl req -x509 -new -key ca.key -sha256 -days 3650 -subj "/CN=Home Router CA" \
    -addext "basicConstraints=critical,CA:TRUE" -addext "keyUsage=critical,keyCertSign,cRLSign" -out ca.crt
}
openssl ecparam -genkey -name prime256v1 -noout -out router.key
openssl req -new -key router.key -subj "/CN=$IP" -out router.csr
printf "basicConstraints=CA:FALSE\nkeyUsage=digitalSignature\nextendedKeyUsage=serverAuth\nsubjectAltName=IP:$IP,DNS:openwrt.lan\n" > ext.cnf
openssl x509 -req -in router.csr -CA ca.crt -CAkey ca.key -CAcreateserial -days 825 -sha256 -extfile ext.cnf -out router.crt
cp ca.crt ../www/easy/ca.crt
echo "Done. Next: ./install.sh --https   (valid 825 days; re-run to renew)"
