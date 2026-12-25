# Container updates

Renovate opens a pull request when a new image version is released. Merging it
deploys the update through `doco-cd`.

Renovate runs as a GitHub App on this repository. Its rules are in
`renovate.json`.

## Schedule

New pull requests are created every night from 00:00 to 05:59 Central, and on
Saturdays for SearXNG, which has a release most days.

Renovate waits until a release is 7 days old, so a bad one has time to be
noticed. This also delays security fixes. The **Dependency Dashboard** issue
lists every image and any waiting update. Tick a box there to get an update
sooner.

## What merges by itself

Renovate merges minor versions, patches and rebuilt images from Docker Hub. You
merge major versions, minor versions of n8n, and everything from GHCR and Quay.

GHCR and Quay do not give Renovate a release date, so it cannot wait 7 days.
Check the age of the release yourself before you merge.

## Checks

`.github/workflows/checks.yml` runs on every pull request. It checks the Compose
files, Terraform and Ansible, and looks for secrets. It does not start the apps,
so an update can pass and still break one. If that happens, revert its commit on
`main`. An app that has already changed its database may not start on the older
version.

If the secrets check finds something that is not a secret, add its fingerprint to
`.gitleaksignore`. A real secret is public once it is pushed, so replace it.

## Images that need you

| Image | What to do |
| --- | --- |
| Infisical, with its Postgres and Redis | After a merge, pull `main` and run `just infisical-ms01`. Nothing changes on the host until then |
| Postgres, major version | It cannot read the old data. Export it before you merge |
| n8n, minor version | Merge it only if GitHub does not mark the release as a pre-release |
| `doco-cd` and openGym | Read the release notes and check the release date before you merge |
| `pause`, used by qBittorrent | Never update it. Renovate ignores it |

## Image versions

Write each image as `name:version`. Do not use `latest`, because Renovate cannot
tell which version it is.

- use Docker Hub when the image is there, because it has release dates. For
  LinuxServer that is `docker.io/linuxserver`, not `lscr.io`
- `doco-cd` and the apps with a Cloudflare Tunnel also have a digest, as
  `name:version@sha256:...`. It keeps the image the same even if someone replaces
  the version. Renovate updates both
- use the short LinuxServer tags, such as `4.0.20`. Renovate cannot compare tags
  that end in `-ls10`
- SearXNG has no version numbers, so its tag is a date and a commit
- a rebuilt image with the same version is only picked up for images with a
  digest. Other apps get it with the next version

## Related docs

- [Platform deployment](platform-deployment.md)
- [Apps](../../src/apps/README.md)
