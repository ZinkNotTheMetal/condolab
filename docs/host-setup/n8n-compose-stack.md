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
| `trip-packing-list.json` | Copies a Todoist packing template 3 days before a trip in Trek, and adds the weather every morning |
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

### Packing lists for trips

Every morning at 8:00, `Trip packing list` reads the trips in Trek. Three days before a trip,
it copies the Todoist template and names the new project `Pack for` and the trip. The project
description gets the dates, the number of days and a weather briefing. Then it fills in these
tasks, which it finds by how their titles start:

| Task in the template | What happens |
| --- | --- |
| `Check Weather` | Gets the days until the trip, the forecast for each day, and a summary by Ollama. Due the day before the trip |
| `Cold Weather?` | Gets a yes or no with the lowest temperature. Yes is 62 °F or colder. Removed above 62 °F |
| `Freezing Weather?` | The same, but yes is below 32 °F. Removed above 36 °F |
| `Bad Weather?: Rain Coat` | Gets a yes or no with the highest chance of rain. Yes is 40% or more. Removed below 20% without snow |
| `Flight: Check-in` | Due the day before the flight, if Trek has a booking of the type flight |
| `Not flying?` | Removed if Trek has a flight |
| `5 days?` | Removed if the trip is shorter than 5 days |
| `International` | Every task that starts like this is removed if the trip is in the United States: all places are close together and in one of its time zones, and it is not a cruise. They come back if the trip changes |

Each of these is only removed once, so a task that you add again stays. Those for the weather
are removed when the forecast covers the whole trip. If it turns cold, freezing or rainy later, they come back.

The weather is updated every morning until the trip starts. If the trip moves, the due dates
move too. To change what is on the list, change the template, but keep the start of these titles.

1. In Trek, open **Settings > Integrations** on a computer. Under **API Keys**, create a key
   named `n8n`. It only needs `trips`, `days`, `places`, `reservations` and `accommodations`.
   It is shown once.
2. In n8n, save it as a **Bearer Auth** credential named `Trek`.
3. Import `trip-packing-list.json`. Select `Trek` in **Read trips** and **Read trip**, and
   `Todoist` in **Read projects**, **Copy the template**, **Read tasks**, **Change tasks** and
   **Describe the project**.
4. In **Settings**, enter the ID of the template as `templateId`. It starts with `UT_`.
   `daysBefore` sets how early the list is created.
5. Select the error workflow, and publish.

- The weather comes from [Open-Meteo](https://open-meteo.com), which only gets the coordinates.
  It is for one place: the hotel, or the middle of all places. It is not right for a trip
  with stops that are far apart
- A list that you delete or archive does not come back. n8n only remembers this for runs that
  start by themselves
- Todoist Free allows 5 projects. If there is no room, the workflow fails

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
- [Trek Compose stack](trek-compose-stack.md)

- [Traefik Compose stack](traefik-compose-stack.md)
- [Ollama Compose stack](ollama-compose-stack.md)
