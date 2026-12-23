# Infisical Compose stack

This is part of the platform layer that Ansible deploys before any application
stack, including Traefik.

## Goal

Stand up a small self-hosted Infisical deployment so machine-managed secrets can
move out of scattered local `.env` files and into one managed platform.

## Stack location

The stack definition lives in:

- `src/platform/infisical/`

## Included services

- `backend` for Infisical
- `db` for PostgreSQL
- `redis` for Redis

## Setup flow

Ansible deploys this stack from `/opt/condolab/infisical` on the host. Follow
[Platform deployment](platform-deployment.md) and do not start it by hand.

Never delete `/condolab-data-zfs/databases/infisical/postgres` on an existing
host. It holds every stored secret.

## Networking

- `backend` joins the external `docker_ipvlan` network created by Ansible
- `db` and `redis` remain on an internal Compose network so they are not exposed
  on the LAN
- do not publish host ports for `backend`; Traefik terminates TLS and forwards
  traffic over the shared `ipvlan` network

## Notes

- do not commit the real `.env`
- keep the Infisical encryption and auth secrets backed up outside the stack
- back up PostgreSQL data before upgrades or major changes
- the Postgres 18 container expects the host mount at `/var/lib/postgresql`
- ensure the external `ipvlan` Docker network exists before first start
- the default stack labels route Infisical as `https://secrets.zinkzone.tech`
- if Pi-hole or another DNS server is used, point the chosen hostname at the
  Traefik `ipvlan` IP rather than the container IP

## Related docs

- [Platform deployment](platform-deployment.md)
- [Traefik Compose stack](traefik-compose-stack.md)
- [MS-01 Debian 13 install](ms-01-debian-13-install.md)
- [MS-01 Ansible bootstrap](ms-01-ansible-bootstrap.md)
- [Naming conventions and standards](../standards/naming-conventions.md)
