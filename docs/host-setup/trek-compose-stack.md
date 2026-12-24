# Trek Compose stack

[Trek](https://github.com/liketrek/TREK) plans trips, with bookings, costs, and
packing lists. It runs on the MS-01 at `https://trek.zinkzone.tech`, and is only
reachable at home or on the VPN.

- **Stack:** `src/apps/trek/`
- **Data:** `/condolab-data-zfs/apps/trek/data` (SQLite database) and
  `/condolab-data-zfs/apps/trek/uploads`

`doco-cd` deploys it when a change is merged to `main`. See
[Apps](../../src/apps/README.md).

## Secrets

They are in the `apps` project in Infisical, under Production:

- `TREK_ENCRYPTION_KEY` encrypts the keys and passwords saved in Trek. Do not
  change it after the first start.
- `UNSPLASH_ACCESSKEY_TREK` is for trip cover and place images.

## First sign-in

The first start creates `admin@trek.local` and prints its password in the log. The
log is also saved in Loki, so change the password right away:

```bash
podman logs trek-app 2>&1 | grep Password:
```

## Secure it

1. Set up two-factor authentication under **Settings > Account**.
2. Turn off **Password Registration** under **Admin > Settings > Authentication
   Methods**. It is on by default, and lets anyone who can reach Trek create an account.
   Invite links still work.
3. To sign in with a passkey, turn on **Enable passkey login** under **Admin >
   Settings**, then add one under **Settings > Account**.

## Phone app

Install **TREK Travel Planner** from the App Store or Google Play and enter
`trek.zinkzone.tech`.

## Notes

- `FORCE_HTTPS` is on, so Trek only works through the hostname. It has no address of
  its own.
- Place searches go to Trek's servers. Set `TREK_PLACES_ENABLED: "false"` to use
  OpenStreetMap instead.
- Road trip, Journey, and the AI features are off until you turn them on in the admin
  panel.
