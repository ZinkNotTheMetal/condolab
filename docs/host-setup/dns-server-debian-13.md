# DNS server on Debian 13

Installs the Raspberry Pi 3 B+ `dns-server` (`192.168.0.111`) again, with Debian 13 and
Podman. Ansible sets up the host, and `doco-cd` deploys [Pi-hole](pihole-compose-stack.md).

Use a new SD card. The old one is the way back.

## Before you start

- Merge the Ansible changes and pull `main`.
- Write **Raspberry Pi OS Lite (64-bit)**, based on Debian 13, to the new card with
  Raspberry Pi Imager. This is Debian with the kernel and firmware for the Pi. In the
  settings, use:
  - hostname `dns-server`
  - user `william`, with the same password as on the MS-01, because Ansible uses one sudo
    password for both
  - SSH with your public key
  - no Wi-Fi

## Switch

1. Set the DNS server in UniFi to `8.8.8.8`. The `zinkzone.tech` addresses do not work
   until Pi-hole is back.
2. Stop Pi-hole, save its data, and turn the Pi off:

   ```bash
   ssh william@192.168.0.111 docker stop healthchecks-dns-app pihole-app
   ssh william@192.168.0.111 'sudo tar -C /opt/condolab -czf - pihole' > ~/pihole-backup.tar.gz
   tar -tzf ~/pihole-backup.tar.gz | grep gravity.db
   ssh william@192.168.0.111 sudo poweroff
   ```

3. Swap the card and turn the Pi on. It keeps its address, because its network card is the
   same.
4. Forget the old SSH host key and set up the host. The dev container has its own copy of
   `known_hosts`, so run the first command there too:

   ```bash
   ssh-keygen -R 192.168.0.111
   just ansible-dns-server
   ssh -t william@192.168.0.111 sudo reboot
   ```

5. Restore the data before `doco-cd` starts Pi-hole:

   ```bash
   scp ~/pihole-backup.tar.gz william@192.168.0.111:
   ssh -t william@192.168.0.111 'sudo tar -C /opt/condolab -xzf pihole-backup.tar.gz && rm pihole-backup.tar.gz'
   ```

6. Run `just doco-cd`, so `doco-cd` trusts the new host key. It checks for work every
   3 minutes. See `docker logs doco-cd-app` on the MS-01 if the containers do not appear.
7. Run the [Pi-hole checks](pihole-compose-stack.md#check), then set the DNS server in
   UniFi back to `192.168.0.111`.

To go back, put the old card in, run `ssh-keygen -R 192.168.0.111` and
`just doco-cd`, and start the two containers with `docker start`.

## Updates

Security updates from Debian, and all updates from Raspberry Pi, install every day. Run
`just ansible-dns-server` to install everything else. The Pi never restarts by itself, so
restart it after a kernel update. DNS is down until it is back.

## Port 53

Pi-hole uses port 53 on every address of the Pi. Podman needs the same port for the DNS of
its own networks, so apps on this host must use `network_mode: host`.

## Related docs

- [Pi-hole Compose stack](pihole-compose-stack.md)
- [Platform deployment](platform-deployment.md)
