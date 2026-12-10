# passwall-easy

**EN** — A minimal one-button, large-text, Persian/RTL web app (PWA) to switch [PassWall / PassWall2](https://github.com/xiaorouji/openwrt-passwall2) on and off from any phone, without touching LuCI. Runs on the router itself (uhttpd + a tiny CGI script). No cloud, no dependencies.

**FA** — یک اپ سادهٔ وب (PWA) با یک دکمهٔ بزرگ برای روشن و خاموش کردن PassWall روی OpenWrt، بدون نیاز به ورود به LuCI و تنظیمات پیچیده. مستقیم روی خود روتر اجرا می‌شود.

## Features
- Big on/off button, plain Persian messages, colour-coded state (green / grey / orange / red)
- Real connectivity test from the phone (not just "service enabled")
- "Not working? Help" → restart, or try the next server (node)
- Optional 4-digit PIN
- Installable PWA (HTTPS with your own CA)
- Works with PassWall2 (tested, OpenWrt 24.10) and PassWall 1 (untested)

## Install
Requires SSH access to the router and `uhttpd` with CGI (default in OpenWrt).

```sh
ROUTER=192.168.1.1 SSH_PORT=22 ./install.sh        # use SSHPASS=... for password auth
```
Open `http://ROUTER/easy/` on the phone.

### Full PWA install (HTTPS)
Browsers only offer "Install app" on trusted HTTPS.
```sh
./scripts/make-certs.sh 192.168.1.1
ROUTER=192.168.1.1 ./install.sh --https
```
Then on each phone: download `http://ROUTER/easy/ca.crt` → Android *Settings → Security → Encryption & credentials → Install a certificate → CA certificate*. Open `https://ROUTER/easy/` → ⋮ → Install app.
The server cert is valid 825 days; re-run both commands to renew. **Never share `certs/ca.key`.**

### PIN
```sh
./scripts/set-pin.sh 1234      # or --clear
```
Config lives in `/etc/easy-pw.conf` (`PIN_HASH`, `CHECK_URL`). Change `CHECK_URL` if Google isn't blocked in your network — pick a URL that is reachable only through the proxy.

## Security notes
The PIN is a convenience lock against accidental/casual use on the LAN, not strong authentication. Don't expose the router's web port to the internet.

## Layout
`www/easy/` PWA · `www/cgi-bin/easy-pw` API (`?a=on|off|restart|next`) · `scripts/` helpers · `install.sh`

License: MIT
