# Container updates

Renovate opens a pull request when a new image version is released. Merging it
deploys the update through `doco-cd`.

Renovate runs as a GitHub App on this repository. Its rules are in
`renovate.json`.

## Schedule

New pull requests are created on Saturdays from 00:00 to 05:59 Central. The
**Dependency Dashboard** issue lists every image and any waiting update. Tick a
box there to get an update sooner.

## What merges by itself

Renovate merges minor versions, patches, and rebuilt images. You merge major
versions, and minor versions of n8n.

There are no checks before an automatic merge. If an update breaks an app,
revert its commit on `main`. An app that has already changed its database may not
start on the older version.

## Images that need you

| Image | What to do |
| --- | --- |
| Infisical, with its Postgres and Redis | After a merge, pull `main` and run `just infisical-ms01`. Nothing changes on the host until then |
| Postgres, major version | It cannot read the old data. Export it before you merge |
| n8n, minor version | Merge it only if GitHub does not mark the release as a pre-release |
| `pause`, used by qBittorrent | Never update it. Renovate ignores it |

## Image versions

Write each image as `name:version@sha256:...`. The version tells Renovate what to
look for, and the digest makes sure the same image is always deployed. Do not use
`latest`, because a new major version would then look like a small update.

- use the short LinuxServer tags, such as `4.0.20`. Renovate cannot compare tags
  that end in `-ls10`
- SearXNG has no version numbers, so its tag is a date and a commit
- you can leave out the digest for a new image. Renovate adds it

## Related docs

- [Platform deployment](platform-deployment.md)
- [Apps](../../src/apps/README.md)
