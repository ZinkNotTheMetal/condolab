#!/bin/sh
# Managed by Ansible. Writes for node-exporter if the MS-01 needs a restart for a new kernel.
set -eu

dir=/var/lib/node-exporter
batch=$(needrestart -b -k) || batch=""
value() { printf '%s\n' "$batch" | sed -n "s/^NEEDRESTART-$1: *//p"; }

running=$(uname -r)
new=$(value KEXP)
# 0 is unknown, 1 is up to date, 2 and 3 mean that a new kernel is waiting.
status=$(value KSTA)

# Without this module for the new kernel, the pool does not mount after a restart.
zfs=missing
if [ -n "$new" ] && modinfo -k "$new" zfs >/dev/null 2>&1; then
  zfs=ready
fi

tmp=$(mktemp "$dir/.restart.XXXXXX")
trap 'rm -f "$tmp"' EXIT
cat > "$tmp" <<EOF
# HELP ms01_kernel_status 0 is unknown, 1 is up to date, 2 and 3 mean that a new kernel is waiting.
# TYPE ms01_kernel_status gauge
ms01_kernel_status ${status:-0}
# HELP ms01_kernel_info The running and the new kernel, and if the ZFS module is ready for the new one.
# TYPE ms01_kernel_info gauge
ms01_kernel_info{running="$running",new="${new:-unknown}",zfs="$zfs"} 1
# HELP ms01_kernel_check_time_seconds When this was last checked.
# TYPE ms01_kernel_check_time_seconds gauge
ms01_kernel_check_time_seconds $(date +%s)
EOF
chmod 644 "$tmp"
mv "$tmp" "$dir/restart.prom"
