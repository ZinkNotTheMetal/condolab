# Healthchecks for DNS

Tells [Healthchecks.io](https://healthchecks.io) every minute that Pi-hole answers DNS
lookups. It runs on the Raspberry Pi `dns-server`, next to
[Pi-hole](../../../docs/host-setup/pihole-compose-stack.md). When Pi-hole does not answer, it
sends no ping, and Healthchecks.io sends an alert to Pushover.

The check for the MS-01 is in [Healthchecks](../healthchecks/README.md).

## Settings in Healthchecks.io

These are not in Git:

- **Schedule:** simple, with a period of 2 minutes and a grace time of 3 minutes. This is
  shorter than for the MS-01, because the whole network needs DNS
- **Pushover:** emergency priority for down, normal for up

The ping URL is `HEALTHCHECK_PINGURL_DNS` in Infisical. Keep it private, because anyone who
has it can send pings.

## What an alert means

| MS-01 | DNS | Look at |
| --- | --- | --- |
| down | down | the internet or the power |
| down | up | the MS-01 |
| up | down | the Raspberry Pi or Pi-hole |

The DNS alert arrives about 7 minutes before the one for the MS-01, so wait for both before
you decide.

## Test

Stop the container on the Pi. The alert arrives after about 5 minutes. Start it again for
the recovery message:

```bash
ssh william@192.168.0.111 docker stop healthchecks-dns-app
ssh william@192.168.0.111 docker start healthchecks-dns-app
```

This does not stop Pi-hole, so DNS keeps working. If the check is down, the log shows whether
Pi-hole did not answer:

```bash
ssh william@192.168.0.111 docker logs --tail 20 healthchecks-dns-app
```
