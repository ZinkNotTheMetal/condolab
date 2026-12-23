# Infisical Docker Compose stack

Minimal self-hosted Infisical stack for the condo lab.

## Includes

- `backend` for the Infisical application
- `db` for PostgreSQL
- `redis` for cache and queueing

## Why

This is the next operational step after the MS-01 host baseline is installed and
bootstrapped. It gives the lab a single place for machine-managed secrets before
broader service rollout begins.

## Files

- `compose.yaml`
- `.env.example`

## Usage

Ansible deploys this stack with `just infisical-ms01`. See
[Platform deployment](../../../docs/host-setup/platform-deployment.md).

## Notes

- the real `.env` is written from Ansible Vault to `/opt/condolab/infisical`
- protect the file with restrictive permissions
- back up the PostgreSQL data and the Infisical encryption material together
- Postgres 18 and later expect the host mount at `/var/lib/postgresql`
- the `backend` service joins the external `docker_ipvlan` network so Traefik
  can reach it over the shared lab network while `db` and `redis` stay on the
  internal app network
- ensure the external `ipvlan` network already exists before starting the stack
- the default labels publish Infisical on `https://secrets.zinkzone.tech`
