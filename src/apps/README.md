# Apps

`doco-cd` deploys every folder here to the MS-01, except
[Pi-hole](../../docs/host-setup/pihole-compose-stack.md) and
[its health check](healthchecks-dns/README.md), which run on the
Raspberry Pi. A merge to `main` is the
deployment, and a revert is the rollback. It checks for changes every three
minutes.

## Add an app

1. Create `src/apps/<app>/compose.yaml`. Set `name` at the top.
2. Create `src/apps/<app>/.doco-cd.yml` with the same `name`.
3. Add any secrets to the `apps` project in Infisical, under Production. List
   them in `.doco-cd.yml` under `external_secrets`, and use them in the Compose
   file as `${NAME}`. A missing secret stops the deployment of that app.

Do not use `.env` files. They are not in Git, so `doco-cd` cannot see them.

Deleting a folder removes the containers of that app. Data in
`/condolab-data-zfs` is kept.

## Updates

Renovate opens a pull request for each new version. See
[Container updates](../../docs/host-setup/container-updates.md).

## Names

Folder, project, and data folder share the app name. Containers are
`<app>-<service>`, and the main service is called `app`. See
[Naming conventions](../../docs/standards/naming-conventions.md).

## Networks

- `proxy` connects Traefik to every app with a web page. Apps on it can reach
  each other by container name, such as `http://searxng-app:8080`.
- `trek`, `opengym` and `plex` each belong to one app that is open to the internet.
  Only that app and Traefik are on it, and a firewall blocks everything but the
  internet.
- `default` is private to one app. Databases and caches stay there.
- `ipvlan` gives a container its own address on `192.168.200.0/24`, so you can
  open it directly without Traefik. Podman does not resolve container names on
  it, and containers cannot reach the MS-01 itself over it.
- Set `internal: true` on `default` when a container also has an `ipvlan`
  address. Otherwise that address does not answer reliably. A container that is
  only on an internal network has no internet access.

To publish an app, join `proxy` and `ipvlan`, pick a free address, and add the
Traefik labels. See
[Traefik](traefik/README.md).

An app that is open to the internet never joins `proxy`. See
[Public apps](../../docs/host-setup/traefik-compose-stack.md#public-apps).

| Address | App |
| --- | --- |
| `http://192.168.200.9:8191` | FlareSolverr |
| `http://192.168.200.11:8989` | Sonarr |
| `http://192.168.200.13:9696` | Prowlarr |
| `http://192.168.200.14:5055` | Seerr |
| `http://192.168.200.15:7878` | Radarr |
| `http://192.168.200.16:8080` | SearXNG |
| `http://192.168.200.17:3000` | Grafana |
| `http://192.168.200.18:8080` | Dozzle |
| `http://192.168.200.19:11434` | Ollama |
| `http://192.168.200.20:8978` | CloudBeaver |
| `http://192.168.200.22:5678` | n8n |
| `https://192.168.200.200` | Traefik |
| `http://192.168.200.201:8080` | Infisical |
| `http://192.168.0.7:8080` | qBittorrent |
| `http://192.168.0.7:32400` | Plex |
| `http://192.168.0.111/admin` | Pi-hole |

These only work through their hostname:

- DocuSeal: `https://sign.zinkzone.tech`
- openGym: `https://gym.zinkzone.tech`
- Trek: `https://trek.zinkzone.tech`
