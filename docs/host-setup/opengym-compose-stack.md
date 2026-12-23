# openGym Compose stack

Workout tracker at `https://gym.zinkzone.tech`, with apps for iPhone, Apple Watch
and Garmin watches.

## Stack location

- `src/apps/opengym/`

`doco-cd` deploys this stack when a change is merged to `main`. See
[Apps](../../src/apps/README.md).

## First sign-in

1. Open `https://gym.zinkzone.tech` and create a profile with a passkey. The
   first profile becomes the admin, so do this right after the first deployment.
2. Under **Settings > Account > Passkeys**, add a second passkey, unless the first
   one is saved in a password manager. Password sign-in is off.

There are no secrets in Infisical. openGym creates its own session key in its data
folder.

Passkeys only work on this hostname. Changing it means signing up again. There is
no direct IP address for the same reason.

## Phone and watch

The phone must reach the home network to pair and to sync. Away from home it keeps
working, and syncs the next time the VPN is connected.

1. In the browser, open **Settings > Account > Pair the mobile app**.
2. Enter the code in the phone app.
3. For a Garmin watch, open **Settings > Watches > Garmin** in the phone app.

Garmin support is new. Log a short workout first to check that it syncs.

## Data

Everything is in `/condolab-data-zfs/apps/opengym/data`: profiles, passkeys,
workouts, uploads and the session key.

## Podman

- the web container is not root, so it listens on port `8080` instead of `80`
- `RESOLVER` is the DNS address of the `proxy` network. Update it if
  `podman_proxy_subnet` changes

## Related docs

- [Traefik Compose stack](traefik-compose-stack.md)
- [Container updates](container-updates.md)
