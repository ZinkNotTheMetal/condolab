# Monitoring Compose stack

This is the centralized logging and metrics step for the condo lab.

## Goal

Stand up one monitoring stack that collects Docker container logs from the host,
stores them in Loki, scrapes host and container metrics with Prometheus, and
makes both searchable in Grafana early in the lab build.

## Stack location

The stack definition lives in:

- `src/apps/monitoring/`

## Included services

- `loki` for centralized log storage
- `grafana` for dashboards and log search
- `alloy` for Docker log discovery and forwarding
- `prometheus` for metrics storage
- `node-exporter` for host metrics
- `cadvisor` for container metrics
- `snmp-exporter` for the health and free space of the NAS
- `smartctl-exporter` for the wear and errors of the NVMe drives
- `podman-exporter` for container health, through `socket-proxy`
- `dozzle` for quick live container log inspection
- `garmin` to copy Garmin Connect data into its own Postgres, `garmin-db`

## Deployment

`doco-cd` deploys this stack when a change is merged to `main`. See
[Apps](../../src/apps/README.md).

## How collection works

- application containers write to stdout and stderr as normal
- Alloy reads them from the Podman socket
- Loki stores the logs
- Grafana queries Loki through a provisioned data source
- Prometheus scrapes metrics from node exporter, cAdvisor, Podman exporter, Alloy, and itself
- Grafana queries Prometheus through a provisioned data source

Application stacks do not need their own collector sidecar for this first host.

If you back these paths with ZFS datasets instead of plain directories, keep the
same mount points and apply the same ownership before the first container start.

## Default labels

The collector adds labels intended to make early queries useful:

- `job=docker`
- `container`
- `container_id`
- `compose_project`
- `compose_service`

## Metrics available

- host CPU, memory, disk, and network from `node_exporter`
- container CPU, memory, filesystem, and network from `cadvisor`
- container health and state from `podman-exporter`
- Prometheus and Alloy self-metrics for pipeline troubleshooting

## Provisioned dashboard

Grafana auto-loads an **MS01 Overview** dashboard that includes:

- host CPU, memory, load, and uptime
- top Docker containers by CPU and memory
- warning and error log volume over time
- a logs panel you can open and inspect directly for warning and error events

The **Storage** dashboard shows the health, free space, temperatures and wear of the NAS, the
ZFS pool and the drives of the MS-01.

## How long data is kept

- Loki keeps logs for 90 days, set by `retention_period` in `loki/config.yaml`
- Prometheus keeps metrics for 15 days, which is its default

## Alerts

Grafana sends alerts to an iPhone through [Pushover](https://pushover.net). The rules,
contact points, and policies are in
`src/apps/monitoring/grafana/provisioning/alerting/`, so they cannot be changed in
Grafana itself.

| Alert | When |
| --- | --- |
| Monitoring target down | Prometheus gets no data from a target, or Grafana gets none from Prometheus, for 5 minutes |
| MS-01 restarted | The MS-01 started within the last 15 minutes. It has no recovery message |
| ZFS pool not online | The pool `condolab` is degraded, failed or gone for 1 minute. Emergency priority |
| MS-01 CPU hot | The average over 10 minutes stays above 92 °C for 5 minutes |
| MS-01 NVMe drive hot | The average over 10 minutes stays above 75 °C for 5 minutes |
| Container missing | A container that ran in the last 3 days has not been running for 10 minutes |
| Storage 80% full | The NAS, the ZFS pool or the boot drive, for 10 minutes |
| Storage 90% full | The same, with emergency priority |
| NAS does not answer | No answer over SNMP for 10 minutes. Emergency priority |
| NAS RAID problem | Degraded or crashed for 1 minute. Emergency priority |
| NAS drive failing | A drive is failing for 1 minute. Emergency priority |
| NAS drive hot | The average over 10 minutes stays above 55 °C for 5 minutes |
| NAS hardware problem | A fan, the power supply, the system or the health of a drive has a problem for 5 minutes |
| NAS share not mounted | The NAS answers, but a share is not mounted on the MS-01 for 10 minutes |
| NVMe drive failing | The drive reports a critical problem for 1 minute. Emergency priority |
| NVMe drive worn | 80% of the rated life is used |
| NVMe drive errors | The drive could not read or write some data in the last day |
| Container unhealthy | The health check of a running container keeps failing for 5 minutes. For `qbittorrent-gluetun`, this means that the VPN is down |
| MS-01 needs a restart | A new kernel is waiting. It creates a Todoist task instead of a message |
| Backup failed | The [backup to the NAS](backup.md) or its weekly check failed, or did not run |
| Restart check failed | The check below did not work for an hour, or is older than 2 days |

An alert that stays active is sent again after a day. Links in an alert only open at
home or on the VPN.

An emergency alert repeats every minute for an hour, until you confirm it on the phone.

**Container missing** learns the containers by itself, so a new app needs no change here:

- it ignores containers that are not part of a Compose project, and projects that start with
  `t-`, which are for tests
- after you remove or rename an app, it alerts until the old container has been gone for
  3 days. Add a silence in Grafana for that name
- a container that stays down for 3 days is forgotten, and sends a wrong recovery message

**Container unhealthy** covers every container with a health check, so a new app only needs
one in its Compose file. It ignores names that start with `t-`. These have no health check:

- `qbittorrent-network` only holds a network
- `monitoring-garmin`
- `healthchecks-app`, which has its own alert in Healthchecks.io

The container socket gives full control over the MS-01, so `podman-exporter` does not get it.
`socket-proxy` only lets it list containers, read their resource use, and follow events.

Grafana runs on the MS-01, so it cannot report that the MS-01 or the internet is down.

It needs three secrets in the `apps` project in Infisical, under Production:

- `PUSHOVER_WZ_USERKEY` is the user key of the Pushover account
- `PUSHOVER_APITOKEN_GRAFANA` is the API token of the Pushover application for Grafana
- `N8N_WEBHOOK_TOKEN` is for the [n8n workflow](n8n-compose-stack.md#set-up-the-workflows) that
  creates the restart task

Add all of them before you deploy. Without them, the monitoring stack is not deployed.

To send a test, open **Alerting > Contact points** in Grafana and test `Pushover`.

To add an alert, add a rule to `rules.yaml` with a `summary`, which becomes the message.
The label `type: event` is for something that happens once, and leaves out the recovery
message. The label `priority: emergency` is for outages and data risk.

### Restart check

Security updates install every day, but the MS-01 only uses a new kernel after a restart. A
timer checks this every day at 08:00 and 2 minutes after a start. It also checks if the ZFS
module is ready for the new kernel, because the apps do not start without it.

Set it up from your computer with `just restart-check-ms01`. `node-exporter` reads the result
from `/var/lib/node-exporter/restart.prom`. To check again right away, run
`sudo systemctl start restart-check` on the MS-01.

## NAS

Prometheus reads the Synology NAS every minute through `snmp-exporter`, with SNMPv3. These
settings are in DSM under **Control Panel > Terminal & SNMP > SNMP**, not in Git:

- SNMPv3 on, with SHA, and SNMP privacy on, with AES
- SNMPv1 and SNMPv2c off, because they send everything unencrypted
- if the firewall is on, UDP port 161 open to `192.168.0.7` only

The login is in the `apps` project in Infisical, under Production:
`SYNOLOGY_SNMP_USERNAME`, `SYNOLOGY_SNMP_AUTH_PASSWORD` and `SYNOLOGY_SNMP_PRIV_PASSWORD`.
Without them, the monitoring stack is not deployed.

The size of the ZFS pool is written in `rules.yaml` and `storage.json`, because no metric has
it. Change it after you replace the drives with larger ones.

A new NVMe drive or NAS share needs to be added by hand: the drive in `compose.yaml`, and the
share in the rule **NAS share not mounted**.

## Garmin

[Garmin Grafana](https://github.com/arpanghosh8453/garmin-grafana) checks Garmin
Connect every five minutes and saves new data. Grafana shows it in **Garmin Stats**
and **Garmin Strength Training Dashboard**, in metric units.

It signs in with the Garmin account through an unofficial route, so a change at
Garmin can break it. The login token gives access to the account. It is only in
`/condolab-data-zfs/apps/monitoring/garmin` on the MS-01 and lasts up to a year.

Before the first deployment:

1. Add `GARMIN_CONNECT_USERNAME`, `GARMIN_CONNECT_PASSWORD`, and
   `GARMIN_POSTGRES_PASSWORD` to the `apps` project in Infisical, under Production.
   The last one is a new password for the database.
2. Create the token folder on the MS-01:

   ```bash
   sudo install -d -m 700 -o 1000 -g 1000 /condolab-data-zfs/apps/monitoring/garmin
   ```

The container signs in once when it starts without a token. If Garmin wants a
two-factor code, or the token expires, sign in on the MS-01:

```bash
podman exec -it monitoring-garmin python login.py
```

The first run loads the last seven days. To load older data, set a start date. It
takes at least five seconds per day of data and can run next to the normal updates:

```bash
podman exec -d -e MANUAL_START_DATE=2026-01-01 monitoring-garmin python garmin_grafana/garmin_fetch.py
```

Garmin archives minute-by-minute data after six months, so older days only have
daily totals and activities.

The dashboards are copies from version 0.6.0. Renovate updates the container but not
these files. Training readiness, training status, endurance score, and hill score
are saved too, but have no panels yet.

## Access pattern

- Grafana is routed through Traefik as `https://grafana.zinkzone.tech`
- Dozzle is routed through Traefik as `https://dozzle.zinkzone.tech`
- Loki stays private inside the monitoring stack network
- Prometheus, Alloy, node exporter, cAdvisor, and Podman exporter stay private inside the
  monitoring stack network
- Grafana and Dozzle also have their own addresses, listed in
  [Apps](../../src/apps/README.md)

## Update behavior

Change the image version in `compose.yaml` and merge it to `main`.

## Related docs

- [Traefik Compose stack](traefik-compose-stack.md)
- [Infisical Compose stack](infisical-compose-stack.md)
- [Naming conventions and standards](../standards/naming-conventions.md)
