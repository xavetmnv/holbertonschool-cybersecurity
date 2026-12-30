#!/bin/bash
set -e

if [ "$EUID" -ne 0 ]; then
  echo "Run this script as root." >&2
  exit 1
fi

if [ "$#" -ne 1 ] || [[ ! "$1" =~ ^[a-z_][a-z0-9_-]*\$?$ ]] || ! id "$1" >/dev/null 2>&1; then
  echo "Usage: $0 auditor_username" >&2
  exit 1
fi

wrapper=/usr/local/bin/audit-read-secret
sudoers=/etc/sudoers.d/audit-read-secret
tmp_wrapper=$(mktemp /usr/local/bin/.audit-read-secret.XXXXXX)
tmp_sudoers=$(mktemp /etc/sudoers.d/.audit-read-secret.XXXXXX)
trap 'rm -f "$tmp_wrapper" "$tmp_sudoers"' EXIT

cat > "$tmp_wrapper" <<'EOF'
#!/bin/bash
exec /bin/cat /var/www/html/secret_config.php
EOF

chown root:root "$tmp_wrapper"
chmod 0755 "$tmp_wrapper"
printf '%s ALL=(root) NOPASSWD: %s ""\n' "$1" "$wrapper" > "$tmp_sudoers"
chown root:root "$tmp_sudoers"
chmod 0440 "$tmp_sudoers"
visudo -cf "$tmp_sudoers"
mv "$tmp_wrapper" "$wrapper"
mv "$tmp_sudoers" "$sudoers"