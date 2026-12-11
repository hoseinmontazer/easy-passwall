**English** · [فارسی](README.fa.md)

# easy-passwall

A minimal, one-button, large-text web app (PWA) to switch [PassWall / PassWall2](https://github.com/xiaorouji/openwrt-passwall2) on and off from any phone — no LuCI, no technical knowledge needed. It runs on the router itself (`uhttpd` + two small CGI shell scripts). No cloud, no extra packages.

> The interface is in **Persian (RTL)**. All user-facing strings live in `www/easy/index.html` and `www/easy/settings.html`, so translating is a matter of editing those two files.

## Features

**Main screen (for everyday users)**
- One big on/off button and a single plain-language status line, colour-coded: green (connected), grey (off), orange (connecting), red (not on home Wi-Fi)
- Real connectivity check performed from the phone, not just "service enabled"
- "Not working? Help" sheet:
  - **Restart** – restarts PassWall
  - **Try another route** – switches servers one by one in the background and *tests each one*, keeping the first that actually works. Shows progress, and restores the original server if none work
- Optional 4-digit PIN
- Installable PWA (full install needs HTTPS, see below)

**Settings screen (for the person who maintains it)**
Open it with the **⚙️ Settings** button in the top corner of the main screen (long-pressing the title for 1.5 s also works, or go to `/easy/settings.html`). Destructive actions ask for confirmation, and if a PIN is set the settings API requires it too.
- Add / remove **subscriptions**, and update servers from them with one tap
- Add single servers by pasting links (`vless://`, `vmess://`, `trojan://`, `ss://`, … one per line)
- List servers and pick one manually (unnamed `-xyz` / `host:port` entries and duplicate names are hidden; one tap shows them all). The same filter is used by "Try another route"
- Set, change or remove the PIN
- Change the connectivity-check URL

Works with **PassWall2** (tested on OpenWrt 24.10) and PassWall 1 (supported in code, untested).

## Requirements
- OpenWrt with PassWall or PassWall2 installed
- `uhttpd` with CGI enabled (the OpenWrt default) and `jsonfilter` (default)
- SSH access to the router from your computer

## Install

```sh
ROUTER=192.168.1.1 SSH_PORT=22 ./install.sh        # add SSHPASS=... for password auth, otherwise SSH keys are used
```

Then open `http://<router-ip>/easy/` on the phone.

### Installable PWA (HTTPS)

Browsers only offer "Install app" for a trusted HTTPS origin. On a LAN IP the way to get that is your own certificate authority:

```sh
./scripts/make-certs.sh 192.168.1.1          # creates certs/ (CA + server certificate)
ROUTER=192.168.1.1 ./install.sh --https      # installs the server cert into uhttpd
```

Then, **once per phone**, install the CA:
1. Download `http://<router-ip>/easy/ca.crt`
2. Android: *Settings → Security → Encryption & credentials → Install a certificate → CA certificate* (exact menu names vary by vendor; a screen lock is required). iOS: install the profile, then enable it under *Settings → General → About → Certificate Trust Settings*.
3. Open `https://<router-ip>/easy/` → browser menu → **Install app**.

Notes:
- The server certificate is valid for 825 days. Re-run the two commands above to renew.
- `certs/` is git-ignored. **Never share `certs/ca.key`.**

### PIN

From the settings screen, or from your computer:

```sh
./scripts/set-pin.sh 1234        # set a 4-digit PIN
./scripts/set-pin.sh --clear     # remove it
```

### Configuration file

`/etc/easy-pw.conf` on the router:

| Key | Meaning |
|---|---|
| `PIN_HASH` | SHA-256 of `easy-pw:<PIN>` (managed by the app / script) |
| `MAX_TRIES` | Max servers "Try another route" will test before giving up (default `6`; with large subscriptions each test takes 10–25 s) |
| `CHECK_URL` | URL used to test connectivity. Default `https://www.google.com/generate_204`. If Google is *not* blocked on your network, use a URL that is reachable only through the proxy, otherwise a broken server will look healthy. |

## How it works

| Piece | Path |
|---|---|
| PWA (UI, service worker, manifest) | `www/easy/` |
| Control API: `?a=on`, `off`, `restart`, `next` (smart server search) | `www/cgi-bin/easy-pw` |
| Settings API: `sub_add`, `sub_del`, `sub_update`, `node_add`, `set_node`, `set_pin`, `set_check` | `www/cgi-bin/easy-pw-admin` |
| Helper scripts | `install.sh`, `scripts/` |

The PIN is sent in an `Authorization: Bearer` header (uhttpd drops custom headers before CGI). The settings API never returns full subscription URLs — only the host name — because they usually contain secret tokens.

## Security notes
- The PIN is a convenience lock against accidental or casual use on the LAN, **not** strong authentication. With no PIN set, anyone on your Wi-Fi can use the app.
- Do not expose the router's web port to the internet.
- Use HTTPS so the PIN and requests aren't sent in clear text on the LAN.

## Limitations
- "Try another route" depends on `wget` on the router being able to fetch `CHECK_URL` through the proxy. If your router's own traffic does not go through the proxy (PassWall's *localhost proxy* disabled), the test can't tell good servers from bad ones.
- Subscription update uses PassWall's own `subscribe.lua`; behaviour (node renaming, filtering) is whatever your PassWall version does.

- On some routers `curl` is broken because `curl` and `libcurl4` versions don't match (`symbol not found` errors), which makes subscription updates fail. Fix: `opkg update && opkg install libcurl4`.
- Newer Xray releases (e.g. 26.x) refuse to start when a node has `allowInsecure` set. After every subscription update or link import the app detects this and turns `allowInsecure` off on all nodes and subscriptions; new subscriptions are created with it off. If you manage nodes by hand and PassWall suddenly proxies nothing, check `xray run -test -c /tmp/etc/passwall2/acl/default/global.json`.

## License
MIT
