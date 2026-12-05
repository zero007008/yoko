#!/bin/sh
set -eu

SFTP_USER="${SFTP_USER:-yoko}"
SFTP_PASSWORD="${SFTP_PASSWORD:-}"
SFTP_UID="${SFTP_UID:-1000}"
SFTP_GID="${SFTP_GID:-1000}"
DATA_DIR="${DATA_DIR:-/data}"

case "$SFTP_USER" in
  ""|*[!a-zA-Z0-9_-]*)
    echo "SFTP_USER must contain only letters, numbers, _ or -." >&2
    exit 1
    ;;
esac

case "$SFTP_UID:$SFTP_GID" in
  *[!0-9:]*)
    echo "SFTP_UID and SFTP_GID must be numeric." >&2
    exit 1
    ;;
esac

if [ -z "$SFTP_PASSWORD" ]; then
  echo "SFTP_PASSWORD is required. Set it in the hosting environment variables." >&2
  exit 1
fi

mkdir -p /run/sshd "$DATA_DIR"
ssh-keygen -A

if ! getent group sftpusers >/dev/null 2>&1; then
  addgroup -S -g "$SFTP_GID" sftpusers
fi

if ! id "$SFTP_USER" >/dev/null 2>&1; then
  adduser -D -H -u "$SFTP_UID" -h "$DATA_DIR/$SFTP_USER" -s /sbin/nologin -G sftpusers "$SFTP_USER"
fi

printf '%s:%s\n' "$SFTP_USER" "$SFTP_PASSWORD" | chpasswd

USER_HOME="$DATA_DIR/$SFTP_USER"
mkdir -p "$USER_HOME/upload"
chown root:root "$USER_HOME"
chmod 0755 "$USER_HOME"
chown "$SFTP_USER:sftpusers" "$USER_HOME/upload"
chmod 0755 "$USER_HOME/upload"

exec /usr/sbin/sshd -D -e
