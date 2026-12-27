# Pi-hole Compose stack

Pi-hole blocks ads for the whole network and answers every `zinkzone.tech` name.
It runs on the Raspberry Pi `dns-server` (`192.168.0.111`), and `doco-cd` deploys
it there from the MS-01 over SSH.

## Files

- `src/apps/pihole/compose.yaml`
- `src/apps/pihole/.doco-cd.yml`, where `context: dns-server` selects the Pi
- `src/apps/traefik/config/dynamic/pihole.yaml`, the route for the web page

Settings in the Compose file cannot be changed on the web page. The blocklists
are stored in `/opt/condolab/pihole` on the Pi.

## App addresses

Pi-hole sends every name under `zinkzone.tech` to Traefik at `192.168.200.200`.
A new app only needs its Traefik labels, not a DNS record.

This also covers apps with a public Cloudflare record, such as Trek and openGym. Pi-hole
never asks Cloudflare about a name under `zinkzone.tech`, so devices at home always go to
Traefik. A name that only exists in Cloudflare does not work at home. `zinkzone.tech`
itself still uses public DNS.

## Set up

1. Add `PIHOLE_PASSWORD` to the `apps` project in Infisical, under Production.
2. Make sure your SSH key works for `william@192.168.0.111`.
3. Run `just doco-cd-ms01`. It creates an SSH key for `doco-cd` and allows it on
   the Pi. The key can only reach the container engine, but that is as powerful
   as a root login.
4. Merge to `main`.

The Pi must use a DNS server other than the UniFi gateway or itself, because the
gateway refuses its lookups:

```bash
sudo nmcli con modify "Wired connection 1" ipv4.ignore-auto-dns yes ipv4.dns "1.1.1.1 9.9.9.9" ipv6.ignore-auto-dns yes
sudo nmcli device reapply eth0
```

### Turn the connection off

Set `platform_doco_cd_remote_enabled` to `false` in
`src/infrastructure/ansible/inventory/host_vars/ms01-01.yml` and run
`just doco-cd-ms01`. This deletes the key and the Docker context from the MS-01.
Pi-hole keeps running, but `doco-cd` can no longer update it.

Remove `src/apps/pihole` and `src/apps/healthchecks-dns` from `main` as well, or `doco-cd`
reports an error for them.
Also delete the `doco-cd` line from `~/.ssh/authorized_keys` on the Pi.

## Blocklists

A new installation only has the default list. Turn it off under **Lists** and add:

- `https://cdn.jsdelivr.net/gh/hagezi/dns-blocklists@latest/adblock/pro.plus.txt`
- `https://cdn.jsdelivr.net/gh/hagezi/dns-blocklists@latest/adblock/tif.medium.txt`

Under **Domains**, allow `googleadservices.com` and `www.googleadservices.com`.
Without them, sponsored Google links do not open. Then run
**Tools > Update Gravity**.

The lists update every Sunday. The full threat list is too large for the 1 GB of
memory on this Pi.

If a site breaks, find the blocked name in the **Query Log** and allow it. If that
happens often, use `pro.txt` instead of `pro.plus.txt`. It blocks less. Do not use
both.

## Check

```bash
dig +short @192.168.0.111 googleads.g.doubleclick.net   # 0.0.0.0
dig +short @192.168.0.111 search.zinkzone.tech          # 192.168.200.200
```

The web page is `https://pihole.zinkzone.tech`. If Traefik or DNS is down, use
`http://192.168.0.111/admin`.

## Recover

- **No DNS on the network:** set the DNS server in UniFi to `8.8.8.8`. The
  `zinkzone.tech` addresses do not work until Pi-hole is back.
- **Pi was reinstalled:** run `just doco-cd-ms01` again for the new SSH host key.
  Remove the old one from your own `known_hosts` first with
  `ssh-keygen -R 192.168.0.111`.

## Related docs

- [Healthchecks for DNS](../../src/apps/healthchecks-dns/README.md)
- [Platform deployment](platform-deployment.md)
- [Container updates](container-updates.md)
