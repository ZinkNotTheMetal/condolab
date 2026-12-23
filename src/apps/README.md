# Apps

`doco-cd` deploys every folder here to the MS-01. A merge to `main` is the
deployment, and a revert is the rollback. It checks for changes every three
minutes.

## Add an app

1. Create `src/apps/<app>/compose.yaml`. Set `name` at the top.
2. Create `src/apps/<app>/.doco-cd.yml` with the same `name`.
3. Add any secrets to the `apps` project in Infisical, under Production. List
   them in `.doco-cd.yml` under `external_secrets`, and use them in the Compose
   file as `${NAME}`. A missing secret stops the deployment of that app.

Do not use `.env` files. They are not in Git, so `doco-cd` cannot see them.

Deleting a folder removes the containers of that app. Data in
`/condolab-data-zfs` is kept.

## Names

Folder, project, and data folder share the app name. Containers are
`<app>-<service>`, and the main service is called `app`. See
[Naming conventions](../../docs/standards/naming-conventions.md).

## Networks

- `proxy` connects Traefik to every app with a web page. Apps on it can reach
  each other by container name, such as `http://searxng-app:8080`.
- `default` is private to one app. Databases and caches stay there.
- `ipvlan` gives a container its own address on `192.168.200.0/24`. Only Traefik
  uses it, at `192.168.200.200`.
- Do not set `internal: true` on a network of a container that needs the
  internet. Podman does not resolve internet names there.

To publish an app, join `proxy` and add the Traefik labels. See
[Traefik](traefik/README.md).
