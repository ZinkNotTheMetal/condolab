# n8n Compose stack

Workflow automation for testing ideas.

## Stack location

- `src/apps/n8n/`

## Deployment

`doco-cd` deploys this stack when a change is merged to `main`. See
[Apps](../../src/apps/README.md).

It needs two secrets in Infisical, in the `apps` project under Production:

- `N8N_ENCRYPTION_KEY`, which protects the logins saved in n8n. Do not change it
  later, or n8n cannot read them any more
- `N8N_POSTGRES_PASSWORD`

Generate each one with `openssl rand -hex 32`.

## Access pattern

- `https://n8n.zinkzone.tech` through Traefik
- `http://192.168.200.22:5678` directly

The first visit creates the owner account.

## Storage

- files: `/condolab-data-zfs/apps/n8n/data`
- database: `/condolab-data-zfs/databases/n8n/postgres`

On a new host, create the files folder first and give it to user `1000`.
Otherwise n8n cannot write to it and keeps restarting:

```bash
sudo install -d -o 1000 -g 1000 /condolab-data-zfs/apps/n8n/data
```

## Related docs

- [Traefik Compose stack](traefik-compose-stack.md)
- [Ollama Compose stack](ollama-compose-stack.md)
