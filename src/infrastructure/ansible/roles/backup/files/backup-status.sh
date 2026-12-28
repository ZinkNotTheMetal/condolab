#!/bin/sh
# Managed by Ansible. Writes for node-exporter if a backup task worked. systemd runs this
# after the task, also when it was stopped, and sets SERVICE_RESULT.
set -eu

task=$1
file=/var/lib/node-exporter/backup-$task.prom

success=0
last=$(sed -n 's/^ms01_backup_success_time_seconds{.*} //p' "$file" 2>/dev/null || true)
if [ "${SERVICE_RESULT:-}" = success ]; then
  success=1
  last=$(date +%s)
fi

tmp=$(mktemp "/var/lib/node-exporter/.backup.XXXXXX")
trap 'rm -f "$tmp"' EXIT
cat > "$tmp" <<EOF
# HELP ms01_backup_success If the last run worked.
# TYPE ms01_backup_success gauge
ms01_backup_success{task="$task"} $success
# HELP ms01_backup_success_time_seconds When it last worked. 0 is never.
# TYPE ms01_backup_success_time_seconds gauge
ms01_backup_success_time_seconds{task="$task"} ${last:-0}
EOF
chmod 644 "$tmp"
mv "$tmp" "$file"
