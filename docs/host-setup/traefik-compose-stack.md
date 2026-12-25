# Traefik Compose stack

This is the networking step that gives later Compose workloads one consistent
reverse proxy entrypoint.

## Goal

Stand up a shared Traefik edge stack with TLS enabled from the start so Pi-hole
can point friendly service names at one HTTPS endpoint on the lab network.

## Stack location

The stack definition lives in:

- `src/apps/traefik/`

## Included behavior

- listens on ports `80` and `443`
- redirects HTTP traffic to HTTPS
- enables TLS on the `websecure` entrypoint
- discovers opted-in Docker workloads only
- provides a shared `security-headers@file` middleware for routed apps
- has the address `192.168.200.200` on the `ipvlan` network, and reaches the apps
  over the shared `proxy` network
- reaches Trek, openGym and Plex over [their own networks](#public-apps)
- only answers the home network, the VPN, and apps on `proxy`, with the
  `home-only@file` middleware
- reads the containers through `traefik-socket-proxy`, which only allows listing and
  inspecting them. With the socket itself, Traefik could control the whole MS-01

## Deployment

`doco-cd` deploys this stack when a change is merged to `main`. See
[Apps](../../src/apps/README.md).

## TLS note

Traefik is configured to use Let's Encrypt through the Cloudflare DNS challenge.
Once the resolver can read `CF_TRAEFIK_API_TOKEN` and `ACME_TRAEFIK_EMAIL`, new
routers on `websecure` can obtain trusted certificates without opening the app
directly to the internet.

The resolver now lives in Traefik's static `traefik.yaml` configuration instead
of CLI flags so startup logs clearly show whether the `cloudflare` resolver was
loaded.

Store these secrets in Infisical:

- `CF_TRAEFIK_API_TOKEN` for Cloudflare DNS updates
- `ACME_TRAEFIK_EMAIL` for Let's Encrypt registration

## App integration pattern

Each app stack should:

- join the external `proxy` network
- keep internal-only services on a private app network
- opt in with `traefik.enable=true`
- define a host rule that matches the intended DNS record
- set `traefik.http.routers.<name>.tls.certresolver=cloudflare` when you want
  the router to request a certificate explicitly
- set `traefik.http.services.<name>.loadbalancer.server.port` when the app does
  not expose the right port automatically

## Public apps

Trek and openGym are open to the internet through Cloudflare Tunnels, and Plex through a
port on the router. If one of them is broken into, it can reach the internet, but not the
MS-01, the home network, or other apps:

- each has its own network, shared only with Traefik
- a firewall on the MS-01 blocks every private address from those networks
- Traefik refuses requests that come from those networks

To add another public app:

1. Add its network to `podman_public_networks` in
   `src/infrastructure/ansible/inventory/host_vars/ms01-01.yml`, and run
   `just ansible-ms01`.
2. Add that network to Traefik in `src/apps/traefik/compose.yaml`.
3. In the app, use only that network, and set `traefik.docker.network` to its name.

Do step 1 before you merge the others. Without the network, Traefik does not start.

Check it from inside an app. The first command works, and the others fail:

```bash
docker exec trek-app wget -qO- -T 5 https://example.com
docker exec trek-app wget -qO- -T 5 http://ollama-app:11434
docker exec trek-app wget -qO- -T 5 http://192.168.200.19:11434
docker exec trek-app wget -qO- -T 5 http://192.168.0.195:5000
```

## DNS and naming

- keep service hostnames aligned with the naming standard, such as
  `traefik.zinkzone.tech` or `secrets.zinkzone.tech`
- prefer stable DNS names over container names or host-specific addresses
- point Pi-hole records for routed apps at the Traefik `ipvlan` address

## Related docs

- [Infisical Compose stack](infisical-compose-stack.md)
- [Naming conventions and standards](../standards/naming-conventions.md)
