#!/bin/bash
set -e

if [ "$EUID" -ne 0 ]; then
  echo "Run this script as root." >&2
  exit 1
fi

if [ "$#" -ne 2 ]; then
  echo "Usage: $0 log_directory group" >&2
  exit 1
fi

if [[ ! "$1" =~ ^/[A-Za-z0-9._/-]+$ ]]; then
  echo "Log directory must be an absolute path without whitespace or glob characters." >&2
  exit 1
fi

log_directory=$1
group=$2

if ! getent group "$group" >/dev/null; then
  echo "Group does not exist: $group" >&2
  exit 1
fi

mkdir -p "$log_directory"
chgrp "$group" "$log_directory"
chown root:$2 "$1"
chmod 2750 $1

policy=/etc/logrotate.d/app
temporary_policy=$(mktemp /etc/logrotate.d/.app.XXXXXX)
trap 'rm -f "$temporary_policy"' EXIT

cat > "$temporary_policy" <<EOF
$log_directory/*.log {
    daily
    rotate 7
    missingok
    notifempty
    compress
    create 0640 root $group
}
EOF

chown root:root "$temporary_policy"
chmod 0644 "$temporary_policy"
mv "$temporary_policy" "$policy"
