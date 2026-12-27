# Healthchecks

Tells [Healthchecks.io](https://healthchecks.io) every 2 minutes that the MS-01 is running.
When the pings stop, Healthchecks.io sends an alert to Pushover, and another when they
return. It runs outside the condo, so it also works when the internet or power is down.

## Settings in Healthchecks.io

These are not in Git:

- **Schedule:** simple, with a period of 5 minutes and a grace time of 7 minutes
- **Pushover:** emergency priority for down, normal for up

The ping URL is `HEALTHCHECK_PINGURL_MS01` in Infisical. Keep it private, because anyone who
has it can send pings.

## Test

Stop the container on the MS-01. The alert arrives after about 12 minutes. Start it again
for the recovery message:

```bash
sudo podman stop healthchecks-app
sudo podman start healthchecks-app
```

## Notes

- an alert means the MS-01, Podman, the internet or the power is down
- before planned maintenance, stop the container, then pause the check in Healthchecks.io.
  The next ping resumes it
