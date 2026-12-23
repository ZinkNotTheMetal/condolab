# qBittorrent VPN Compose stack

This is the dedicated torrent client step for the condo lab.

## Goal

Run qBittorrent behind Private Internet Access using Gluetun, with the web page
available through Traefik.

## Stack location

The stack definition lives in:

- `src/apps/qbittorrent/`

## Included services

- `Gluetun` for the PIA OpenVPN tunnel and kill-switch behavior
- `qBittorrent` for torrent downloads using Gluetun's network namespace

## Deployment

`doco-cd` deploys this stack when a change is merged to `main`. See
[Apps](../../src/apps/README.md).

## Access pattern

- `https://qbittorrent.zinkzone.tech` through Traefik
- `http://192.168.0.7:8080` directly. It has no `ipvlan` address, because Gluetun
  failed to start on that network in earlier testing

## Login

qBittorrent has its own login, which is kept in its config folder. On a new
install it prints a temporary password at every start until you set one:

1. Run `docker logs qbittorrent-app | grep -i password` on the host.
2. Log in as `admin` and set a password under **Tools > Options > WebUI**.
3. Use the same login in Sonarr, Radarr, and Prowlarr. The host is
   `qbittorrent.zinkzone.tech`, port `443`, with SSL.

## Filesystem expectations

- downloads: `/mnt/Files/Torrent-Data`
- Gluetun state: `/condolab-data-zfs/apps/qbittorrent/gluetun`
- qBittorrent config: `/condolab-data-zfs/apps/qbittorrent/config`

## Notes

- qBittorrent shares the network of Gluetun, so it has no connection without the
  VPN
- the Traefik labels are on Gluetun for the same reason

## Related docs

- [Media Compose stack](media-compose-stack.md)
- [Traefik Compose stack](traefik-compose-stack.md)
- [Monitoring Compose stack](monitoring-compose-stack.md)
