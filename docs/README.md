# Docs

Primary documentation for the condo lab.

## Recommended reading order

### Overview

- [Condo lab diagram](diagram/README.md)

### Host setup

- [MS-01 Debian 13 install](host-setup/ms-01-debian-13-install.md)
- [MS-01 Ansible bootstrap](host-setup/ms-01-ansible-bootstrap.md)
- [Platform deployment](host-setup/platform-deployment.md)
- [Infisical Compose stack](host-setup/infisical-compose-stack.md)
- [Traefik Compose stack](host-setup/traefik-compose-stack.md)
- [Monitoring Compose stack](host-setup/monitoring-compose-stack.md)
- [Plex Compose stack](host-setup/plex-compose-stack.md)
- [Ollama Compose stack](host-setup/ollama-compose-stack.md)
- [SearXNG Compose stack](host-setup/searxng-compose-stack.md)
- [DNS server on Debian 13](host-setup/dns-server-debian-13.md)
- [Pi-hole Compose stack](host-setup/pihole-compose-stack.md)
- [Container updates](host-setup/container-updates.md)
- [CloudBeaver Compose stack](host-setup/cloudbeaver-compose-stack.md)
- [n8n Compose stack](host-setup/n8n-compose-stack.md)
- [openGym Compose stack](host-setup/opengym-compose-stack.md)
- [Trek Compose stack](host-setup/trek-compose-stack.md)
- [ZFS](host-setup/zfs.md)
- [Backup](host-setup/backup.md)

### Standards

- [Naming conventions and standards](standards/naming-conventions.md)

### Developer information

- [Developer docs index](developer/README.md)
- [Dev container for Ansible](developer/devcontainer-ansible.md)

## Notes

- Put the diagram and its guide under `docs/diagram/`.
- Put host runbooks and operational setup steps under `docs/host-setup/`.
- Put standards that other issues should reference under `docs/standards/`.
- Put contributor and tooling guidance under `docs/developer/`.

For the MS-01, the expected early sequence is:

1. install Debian and confirm SSH access
2. run the Ansible bootstrap
3. deploy Infisical and doco-cd with the Ansible platform role
4. stand up the Traefik edge stack
5. stand up the monitoring stack for centralized logs
6. stand up the Plex stack for NAS-backed media playback
7. optionally stand up the Ollama experimental stack for local inference
   management
8. optionally stand up the SearXNG stack for private metasearch and future AI
   search backends
9. optionally stand up the CloudBeaver stack for browser-based database access
10. continue with standards and service-specific setup
