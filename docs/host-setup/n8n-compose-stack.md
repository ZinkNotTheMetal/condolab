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

## Workflows

The workflows are in `src/apps/n8n/workflows/`, without logins. `doco-cd` does not load
them, so import them by hand. After a change in n8n, export the workflow and update the file.

| File | What it does |
| --- | --- |
| `ms01-restart.json` | Creates a Todoist task when a new kernel is waiting for a restart of the MS-01, and completes it after the restart |
| `service-tokens.json` | Looks at the Cloudflare service tokens every Monday, and creates a Todoist task 30 days before one expires |
| `workflow-failed.json` | Sends a Pushover notification when another workflow fails |

The tasks are found again by their labels, `ms01-restart` and `service-token`, so keep the
labels. If you complete the restart task without a restart, it comes back within about a day.
Complete a token task only after you renewed the token, or it comes back the next Monday.

### Set up the workflows

1. In Infisical, add `N8N_WEBHOOK_TOKEN` to the `apps` project under Production. Generate it
   with `openssl rand -hex 32`. Grafana uses it to sign in to n8n.
2. In Cloudflare, create an API token with only the account permission **Access: Service
   Tokens > Read**.
3. In n8n, add these credentials:

   | Type | Name | Value |
   | --- | --- | --- |
   | Todoist API | `Todoist` | The API token from the Todoist settings, under **Integrations > Developer** |
   | Header Auth | `Grafana webhook` | Name `Authorization`, value `Bearer ` and then `N8N_WEBHOOK_TOKEN` |
   | Bearer Auth | `Cloudflare service tokens` | The Cloudflare API token |

4. Import `ms01-restart.json` and `service-tokens.json`. Select the credential in each node that needs one, and the Todoist
   project in both **Create task** nodes.
5. In **Service token expiry**, enter the Cloudflare account ID in the **Settings** node.
6. Run **Service token expiry** once by hand, then publish both workflows.
7. Set up the notifications below.

To test the connection from Grafana, open **Alerting > Contact points** and test
`n8n restart task`. It must succeed, and creates no task.

### When a workflow fails

`Workflow failed` sends the name of the workflow, the step, the error and a link to an iPhone.
The link only opens at home or on the VPN. An error can contain data from the workflow.

1. In Pushover, create an application named `n8n`. In n8n, add a **Pushover API** credential
   with the API token of that application.
2. Import `workflow-failed.json`. In **Send to Pushover**, select the credential and enter
   the user key of the Pushover account, which is `PUSHOVER_WZ_USERKEY` in Infisical.
3. Publish it.

**Do this for every new workflow:** open its settings, select `Workflow failed` as the **Error
workflow**, save, and publish. n8n does not do this by itself.

It only reports runs that start by themselves, not runs that you start in the editor. It
cannot report that n8n is down, or that a workflow never started.

## Related docs

- [Monitoring Compose stack](monitoring-compose-stack.md#restart-check)

- [Traefik Compose stack](traefik-compose-stack.md)
- [Ollama Compose stack](ollama-compose-stack.md)
