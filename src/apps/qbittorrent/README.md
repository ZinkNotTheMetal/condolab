# qBittorrent stack

qBittorrent behind a Private Internet Access VPN.

## Includes

- `gluetun` for the VPN connection and firewall
- `app` for qBittorrent
- `network`, which holds the network that the other two share

## Files

- `compose.yaml`
- `.doco-cd.yml`

## Usage

`doco-cd` deploys this stack when a change is merged to `main`. See
[Apps](../README.md) and
[qBittorrent Compose stack](../../../docs/host-setup/qbittorrent-compose-stack.md)
for the login and paths.
