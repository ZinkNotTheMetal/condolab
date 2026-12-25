# Condo lab diagram

A map of the condo lab, from the internet connection to every app. It is made with
[homelab-diagram](https://github.com/Goblinmine/homelab-diagram).

![Diagram of the condo lab](condolab.png)

The diagram is one file, `condolab.homelab.json`. Update it in the same pull request
as the change it shows, such as a new app or a new device.

## Open it

1. Go to the [online editor](https://goblinmine.github.io/homelab-diagram/). There is
   nothing to install, and the diagram stays in the browser.
2. Click **Open file…** and choose `docs/diagram/condolab.homelab.json`.

The editor also keeps its own copy in the browser. Open the file again after pulling
changes, or you edit an old version.

## Change it

- drag a card to move it. Cables follow by themselves
- drag new devices in from the list on the left
- **More → Arrange everything automatically** tidies up the whole diagram

Then:

1. Check **Problems** in the **Inventory** view.
2. Click **Save file** and replace `docs/diagram/condolab.homelab.json` with it.
3. Click **Export image**, keep **Redact private details** on, and replace
   `docs/diagram/condolab.png`.

## Keep it public-safe

This repository is public, and the file is not redacted. **Redact private details**
only changes exported pictures. Do not add:

- real Wi-Fi names. Use names such as `Trusted Wi-Fi`
- VPN types, public IP addresses, or serial numbers
- passwords, or notes about where they are kept

## Related docs

- [Apps](../../src/apps/README.md)
- [MS-01 Ansible bootstrap](../host-setup/ms-01-ansible-bootstrap.md)
- [Pi-hole Compose stack](../host-setup/pihole-compose-stack.md)
