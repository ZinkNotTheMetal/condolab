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
3. On the same page, turn on **Enable reverse proxy support** and set the trusted
   proxies to `10.90.0.0/24`, the `proxy` network. Without this, one app with a
   wrong password locks everyone out of `https://qbittorrent.zinkzone.tech` for an
   hour.
4. Turn on **Bypass authentication for clients in whitelisted IP subnets** and add
   `192.168.200.0/24`, so Sonarr, Radarr, and Prowlarr do not need the login.
5. In those apps, the host is `qbittorrent.zinkzone.tech`, port `443`, with SSL.

## Filesystem expectations

- downloads: `/mnt/Files/Torrent-Data`
- Gluetun state: `/condolab-data-zfs/apps/qbittorrent/gluetun`
- qBittorrent config: `/condolab-data-zfs/apps/qbittorrent/config`

## Notes

- `qbittorrent-network` does nothing except hold the network that Gluetun and
  qBittorrent share. Podman cannot replace a container while another one uses its
  network, so without it every Gluetun update would fail
- the port and Traefik labels are on `qbittorrent-network` for the same reason
- the Gluetun firewall stays active while Gluetun is replaced, so qBittorrent has
  no connection without the VPN

## Alert

Gluetun reconnects by itself when the VPN fails. If it stays unhealthy for 5 minutes, Grafana
sends **Container unhealthy** through Pushover. See
[Monitoring](monitoring-compose-stack.md#alerts).

## Troubleshooting

- **Gluetun reports `TLS key negotiation failed`:** its list of VPN servers is
  out of date. Update it on the host, then restart Gluetun:

  ```bash
  docker run --rm -v /condolab-data-zfs/apps/qbittorrent/gluetun:/gluetun \
    qmcgaw/gluetun:v3.41.3 update -enduser \
    -providers "private internet access"
  ```

- **No connection after `qbittorrent-network` restarted:** the other two still
  use the old network. Restart `qbittorrent-gluetun`, then `qbittorrent-app`.

## Related docs

- [Media Compose stack](media-compose-stack.md)
- [Traefik Compose stack](traefik-compose-stack.md)
- [Monitoring Compose stack](monitoring-compose-stack.md)
