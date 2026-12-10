#!/bin/sh
# Set (or clear) the 4-digit PIN:   ./scripts/set-pin.sh 1234     |     ./scripts/set-pin.sh --clear
set -e
cd "$(dirname "$0")/.."; . scripts/lib.sh
if [ "$1" = "--clear" ]; then H=""; else
  case "$1" in [0-9][0-9][0-9][0-9]) ;; *) echo "PIN must be exactly 4 digits"; exit 1;; esac
  H=$(printf '%s' "easy-pw:$1" | sha256sum | cut -d' ' -f1)
fi
rs "touch /etc/easy-pw.conf; sed -i '/^PIN_HASH=/d' /etc/easy-pw.conf; echo 'PIN_HASH=\"$H\"' >> /etc/easy-pw.conf"
echo "PIN updated."
