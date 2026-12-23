# CloudBeaver Compose stack

This is the web database administration step for Condolab.

## Goal

Stand up one browser-based database console behind Traefik so trusted lab
clients can manage Postgres, SQL Server, and other supported engines without
switching between separate admin tools.

## Stack location

- `src/apps/cloudbeaver/`

## Included behavior

- runs CloudBeaver behind Traefik as `https://query.zinkzone.tech`
- stores the CloudBeaver workspace under `/condolab-data-zfs/apps/cloudbeaver/workspace`
- joins the shared `proxy` network for Traefik routing

## Deployment

`doco-cd` deploys this stack when a change is merged to `main`. See
[Apps](../../src/apps/README.md).

## Operational notes

- CloudBeaver uses a persistent workspace instead of a separate database for the
  initial homelab deployment because that keeps the stack small and easy to
  recover
- keep the route private or authenticated at the network edge because the first
  run creates the admin account in the web UI
- this stack is most useful when the lab needs one tool that can handle both
  Postgres and SQL Server

## Related docs

- [Traefik Compose stack](traefik-compose-stack.md)
- [Monitoring Compose stack](monitoring-compose-stack.md)
- [Naming conventions and standards](../standards/naming-conventions.md)
