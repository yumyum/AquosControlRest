#! /usr/bin/env bash
# Install the systemd units, substituting the current user and paths.
# Usage: ./etc/install.sh [app_dir]
# The SSH forward target is read from /etc/aquos-ssh-forward.env
# (see etc/aquos-ssh-forward.env_sample). It is created from the sample
# only when it does not exist yet, so local settings are preserved.
set -euo pipefail

APP_DIR="${1:-$(cd "$(dirname "$0")/.." && pwd)}"
# When run via sudo, install for the invoking user, not root.
TARGET_USER="${SUDO_USER:-$USER}"
TARGET_HOME="$(getent passwd "$TARGET_USER" | cut -d: -f6)"
NODE_BIN="$(command -v node || echo "$TARGET_HOME/.local/bin/node")"

for unit in aquos_control_rest.service aquos-ssh-forward.service; do
  sed -e "s|__USER__|$TARGET_USER|g" \
      -e "s|__HOME__|$TARGET_HOME|g" \
      -e "s|__APP_DIR__|$APP_DIR|g" \
      -e "s|__NODE__|$NODE_BIN|g" \
      "$APP_DIR/etc/$unit" | sudo tee "/etc/systemd/system/$unit" > /dev/null
  echo "installed /etc/systemd/system/$unit"
done

if [ ! -f /etc/aquos-control-rest.env ]; then
  sudo cp "$APP_DIR/etc/aquos-control-rest.env_sample" /etc/aquos-control-rest.env
  echo "created /etc/aquos-control-rest.env from sample; set API_TOKEN to enable authentication"
fi

if [ ! -f /etc/aquos-ssh-forward.env ]; then
  sudo cp "$APP_DIR/etc/aquos-ssh-forward.env_sample" /etc/aquos-ssh-forward.env
  echo "created /etc/aquos-ssh-forward.env from sample; edit it before starting aquos-ssh-forward"
fi

sudo systemctl daemon-reload
sudo systemctl enable aquos_control_rest.service aquos-ssh-forward.service
echo "done. start with: sudo systemctl start aquos_control_rest.service aquos-ssh-forward.service"
