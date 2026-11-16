#!/usr/bin/env bash
#
# mount-ms01-nfs.sh
#
# Standalone mount helper for the MS-01 (ms01-01) host.
#
# This mirrors the NFS behaviour of the Ansible `common` role so you can mount
# all required shares without running the full bootstrap playbook. It is
# idempotent and safe to re-run.
#
# Source of truth:
#   src/infrastructure/ansible/inventory/group_vars/homelab.yml
#   src/infrastructure/ansible/roles/common/tasks/main.yml
#
# Shares mounted (NFS server 192.168.0.195):
#   /volume1/Backups -> /mnt/Backups
#   /volume1/Media   -> /mnt/Media
#   /volume1/Files   -> /mnt/Files
#
# Usage (on the server):
#   sudo ./mount-ms01-nfs.sh
#
set -euo pipefail

# --- Configuration (kept in sync with group_vars/homelab.yml) ----------------
NFS_SERVER="192.168.0.195"
FSTAB_OPTIONS="defaults,_netdev"

# remote_path|local_path pairs.
NFS_MOUNTS=(
  "/volume1/Backups|/mnt/Backups"
  "/volume1/Media|/mnt/Media"
  "/volume1/Files|/mnt/Files"
)

FSTAB="/etc/fstab"

# --- Helpers -----------------------------------------------------------------
log()  { printf '[mount-ms01] %s\n' "$*"; }
warn() { printf '[mount-ms01] WARN: %s\n' "$*" >&2; }
die()  { printf '[mount-ms01] ERROR: %s\n' "$*" >&2; exit 1; }

require_root() {
  if [[ "${EUID}" -ne 0 ]]; then
    die "This script must be run as root. Re-run with: sudo $0"
  fi
}

ensure_nfs_client() {
  if command -v mount.nfs >/dev/null 2>&1; then
    return
  fi
  log "nfs-common not found; installing..."
  if command -v apt-get >/dev/null 2>&1; then
    DEBIAN_FRONTEND=noninteractive apt-get update -qq
    DEBIAN_FRONTEND=noninteractive apt-get install -y nfs-common
  else
    die "Could not auto-install the NFS client. Install 'nfs-common' manually."
  fi
}

# Assert that an already-mounted path points at the expected source. Mirrors the
# "Assert existing NFS mount sources match inventory" Ansible task.
assert_mount_source() {
  local local_path="$1" expected_device="$2"
  local current_device
  current_device="$(findmnt -n -o SOURCE --target "${local_path}" 2>/dev/null || true)"

  if [[ -z "${current_device}" ]]; then
    return 0  # Nothing mounted here yet.
  fi

  # findmnt may report the mountpoint of the share itself; only compare when the
  # mountpoint equals our target path.
  local mounted_target
  mounted_target="$(findmnt -n -o TARGET --target "${local_path}" 2>/dev/null || true)"
  if [[ "${mounted_target}" != "${local_path}" ]]; then
    return 0
  fi

  if [[ "${current_device}" != "${expected_device}" ]]; then
    die "${local_path} is already mounted from ${current_device} (expected ${expected_device}). Unmount it or update the configuration before re-running."
  fi
}

ensure_fstab_entry() {
  local remote_path="$1" local_path="$2"
  local device="${NFS_SERVER}:${remote_path}"
  local line="${device} ${local_path} nfs ${FSTAB_OPTIONS} 0 0"

  # Match on "<server>:<remote>   <local>   nfs" like the Ansible lineinfile regexp.
  if grep -Eq "^${device//\//\\/}[[:space:]]+${local_path//\//\\/}[[:space:]]+nfs[[:space:]]+" "${FSTAB}"; then
    # Entry present; normalise it in case options changed.
    local tmp
    tmp="$(mktemp)"
    grep -Ev "^${device//\//\\/}[[:space:]]+${local_path//\//\\/}[[:space:]]+nfs[[:space:]]+" "${FSTAB}" > "${tmp}"
    printf '%s\n' "${line}" >> "${tmp}"
    install -m 0644 -o root -g root "${tmp}" "${FSTAB}"
    rm -f "${tmp}"
    log "Updated fstab entry for ${local_path}"
  else
    printf '%s\n' "${line}" >> "${FSTAB}"
    chmod 0644 "${FSTAB}"
    log "Added fstab entry for ${local_path}"
  fi
}

mount_if_needed() {
  local local_path="$1"
  if mountpoint -q "${local_path}"; then
    log "Already mounted: ${local_path}"
    return
  fi
  log "Mounting ${local_path}..."
  mount "${local_path}"
  log "Mounted ${local_path}"
}

# --- Main --------------------------------------------------------------------
main() {
  require_root
  ensure_nfs_client

  for entry in "${NFS_MOUNTS[@]}"; do
    local remote_path="${entry%%|*}"
    local local_path="${entry##*|}"
    local device="${NFS_SERVER}:${remote_path}"

    log "Processing ${device} -> ${local_path}"

    # Ensure the mount directory exists (0755).
    if [[ ! -d "${local_path}" ]]; then
      install -d -m 0755 "${local_path}"
      log "Created mount directory ${local_path}"
    fi

    assert_mount_source "${local_path}" "${device}"
    ensure_fstab_entry "${remote_path}" "${local_path}"
    mount_if_needed "${local_path}"
  done

  log "All NFS shares processed. Current NFS mounts:"
  findmnt -t nfs,nfs4 || true
}

main "$@"
