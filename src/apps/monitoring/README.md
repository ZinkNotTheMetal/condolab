# Monitoring Docker Compose stack

Centralized logging and metrics stack for the condo lab.

## Includes

- `loki` for log storage
- `grafana` for log exploration and dashboards
- `alloy` for Docker log collection and forwarding
- `prometheus` for metrics storage and queries
- `node-exporter` for host CPU, memory, filesystem, and network metrics
- `cadvisor` for container CPU, memory, filesystem, and network metrics
- `podman-exporter` and `socket-proxy` for container health
- `dozzle` for fast operator log inspection from the Docker socket
- `intel-gpu-exporter` for Intel iGPU metrics
- `garmin` and `garmin-db` for Garmin health and training data

## Why

This stack gives the lab one place to inspect logs across Compose workloads so
early platform services can be debugged before more apps are added.

## Files

- `compose.yaml`
- `.doco-cd.yml`
- `loki/config.yaml`
- `alloy/config.alloy`
- `grafana/provisioning/datasources/loki.yaml`
- `grafana/provisioning/datasources/prometheus.yaml`
- `grafana/provisioning/dashboards/monitoring.yaml`
- `grafana/provisioning/alerting/`
- `grafana/dashboards/ms01-overview.json`
- `prometheus/prometheus.yml`

## Usage

`doco-cd` deploys this stack when a change is merged to `main`. See
[Apps](../README.md).

## Notes

- Alloy reads container logs through the Podman socket at `/var/run/docker.sock`
- this stack uses one central collector for the host, not one collector per app
  stack
- Grafana is routed through Traefik as `https://grafana.zinkzone.tech`
- Dozzle is routed through Traefik as `https://dozzle.zinkzone.tech`
- Loki remains internal to the monitoring stack
- Loki writes as UID `10001` and Grafana writes as UID `472`, so the backing
  directories or ZFS datasets must be owned by those users before first start
- Prometheus stores metrics under `/condolab-data-zfs/apps/monitoring/prometheus`
- Node exporter and cAdvisor are internal-only and scraped by Prometheus
- Prometheus scrapes `intel-gpu-exporter` directly on the internal monitoring
  network
- Dozzle keeps the Docker socket read-only because the goal is log inspection,
  not container control

## Collected labels

- `container`
- `container_id`
- `compose_project`
- `compose_service`
- `job=docker`

## Metrics available

- host CPU and memory via `node_exporter`
- host disk and network via `node_exporter`
- per-container CPU and memory via `cadvisor`
- per-container filesystem and network via `cadvisor`
- Intel iGPU utilization and memory metrics via `intel-gpu-exporter`

## Grafana usage

- use **Explore → Loki** for logs, for example `{job="docker"}`
- use **Explore → Prometheus** for metrics, for example:
  - `rate(node_cpu_seconds_total{mode!="idle"}[5m])`
  - `node_memory_MemAvailable_bytes`
  - `rate(container_cpu_usage_seconds_total[5m])`
  - `container_memory_working_set_bytes`
- Grafana auto-provisions the **MS01 Overview** dashboard with host metrics,
  top container usage, and an error and warning log timeline
