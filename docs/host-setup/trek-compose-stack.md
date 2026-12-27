# Trek Compose stack

[Trek](https://github.com/liketrek/TREK) plans trips, with bookings, costs, and
packing lists. It runs on the MS-01 at `https://trek.zinkzone.tech`. At home and on
the VPN that address goes to Traefik. Everywhere else it goes through a Cloudflare
Tunnel, so no router port is open.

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
- `CF_TUNNEL_TOKEN_TREK` connects the tunnel. Anyone with it can run the
  tunnel, so treat it like a password.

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

## Access from outside

[Terraform](../../src/infrastructure/terraform/cloudflare/README.md) manages the tunnel,
the Cloudflare sign-in, and the DNS record. On a new installation, do these in order, so
Trek is never public without protection:

1. Set `public` to `false` for Trek in `apps.tf` and run `just cloudflare apply`. It
   creates the tunnel and the sign-in, but no route.
2. The end of the output shows `CF_TUNNEL_TOKEN_TREK` with its value. Save it in
   Infisical, then deploy Trek. `just cloudflare output` shows it again.
3. In Trek, finish [Secure it](#secure-it).
4. Set `public` back to `true` and run `just cloudflare apply` again.

Two sign-ins protect Trek from outside:

- **Cloudflare** only lets the addresses in `TREK_ALLOWED_EMAIL` through. Use a passkey,
  or a one-time code by email. It asks again after 30 days. To add a passkey, select
  **Sign in with a passkey** and then **Don't have a passkey? Set one up**.
- **Trek** has its own accounts. Turn on **Enable passkey login** under **Admin >
  Settings** to use a passkey there too.

The Trek app shows both sign-ins. Use the emailed code for Cloudflare there, because its
passkey only works in a browser. Google sign-in does not work inside the app either.

Check it on a phone with Wi-Fi and the VPN off. Cloudflare must ask for a sign-in
before Trek appears.

At home, Pi-hole must only answer with Traefik. The second command prints nothing:

```bash
dig +short @192.168.0.111 trek.zinkzone.tech         # 192.168.200.200
dig +short @192.168.0.111 trek.zinkzone.tech AAAA
```

`cloudflared` also refuses requests that did not pass the Cloudflare sign-in. If Trek stops
working only from outside, set `check_access_token` to `false` in `apps.tf` and apply.

To stop outside access, set `public` to `false` and apply. Trek keeps working at
home and on the VPN.

## Phone app

Install **TREK Travel Planner** from the App Store or Google Play and enter
`trek.zinkzone.tech`. The app shows the Cloudflare sign-in when it is needed.

## Packing lists

[n8n](n8n-compose-stack.md#packing-lists-for-trips) creates a packing list in Todoist before
each trip. It reads the trips with an API key that cannot change anything. Trek cannot reach
n8n.

## Notes

- Trek is on its own network, and cannot reach the home network or other apps. See
  [Public apps](traefik-compose-stack.md#public-apps).
- `FORCE_HTTPS` is on, so Trek only works through the hostname. It has no address of
  its own.
- Place searches go to Trek's servers. Set `TREK_PLACES_ENABLED: "false"` to use
  OpenStreetMap instead.
- Road trip, Journey, and the AI features are off until you turn them on in the admin
  panel.
