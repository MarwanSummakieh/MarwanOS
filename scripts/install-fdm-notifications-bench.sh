#!/usr/bin/env bash
set -euo pipefail
test "$(id -u)" = 0
stage=/var/tmp/fdm-notifications-20261005
target=/var/pc1/notifications-20261005
shell=/var/pc1/controller-setup-20261005/pc1-shell
app=/var/home/player/.local/share/pc1/portable/fdm-controller-20261005
test -s "$stage/server.py"
test -s "$stage/pc1-shell"
test -s "$stage/FDM.exe"
test ! -e "$shell.before-notifications"
test ! -e "$app/FDM.before-controller-only.exe"
chmod 0755 "$stage/pc1-shell"
runuser -u player -- env PC1_BROWSER_ENGINE_ROOT=/usr/lib/pc1/browser-engine \
    LD_LIBRARY_PATH=/usr/lib/pc1/browser-engine XDG_RUNTIME_DIR=/run/user/1000 \
    "$stage/pc1-shell" --headless --audio-driver Dummy --quit-after 4 \
    > "$stage/shell-preflight.log" 2>&1
! grep -qE 'SCRIPT ERROR|Parse Error|Failed to load script|Failed loading resource' "$stage/shell-preflight.log"
grep -q 'home rail ready' "$stage/shell-preflight.log"
install -d -m 0755 "$target" /etc/systemd/user
install -m 0644 "$stage/server.py" "$target/server.py"
python3 -m py_compile "$target/server.py"
sed "s@/usr/lib/pc1/notifications/server.py@$target/server.py@" \
    "$stage/pc1-notifications.service" > /etc/systemd/user/pc1-notifications.service
systemctl --global enable pc1-notifications.service
runuser -u player -- env XDG_RUNTIME_DIR=/run/user/1000 \
    DBUS_SESSION_BUS_ADDRESS=unix:path=/run/user/1000/bus systemctl --user daemon-reload
runuser -u player -- env XDG_RUNTIME_DIR=/run/user/1000 \
    DBUS_SESSION_BUS_ADDRESS=unix:path=/run/user/1000/bus systemctl --user start pc1-notifications.service
runuser -u player -- python3 - <<'PY'
import json
from pathlib import Path
path=Path('/var/home/player/.local/share/pc1/windows/apps/local-fdm-controller-20261005.json')
entry=json.loads(path.read_text())
entry['exec'].insert(3, 'FDM_NOTIFICATION_DIR=Z:\\var\\home\\player\\.local\\share\\pc1\\notification-events')
temporary=path.with_suffix('.tmp')
temporary.write_text(json.dumps(entry,indent=2))
temporary.replace(path)
PY
systemctl stop fdm-controller-validation-20261005.service
cp -a "$app/FDM.exe" "$app/FDM.before-controller-only.exe"
install -o player -g player -m 0644 "$stage/FDM.exe" "$app/FDM.exe"
cp -a "$shell" "$shell.before-notifications"
install -m 0755 "$stage/pc1-shell" "$shell.new"
chcon --reference="$shell" "$shell.new"
mv "$shell.new" "$shell"
umount -l /usr/lib/pc1/shell/pc1-shell
mount --bind "$shell" /usr/lib/pc1/shell/pc1-shell
pkill -TERM -u player -f '^/usr/lib/pc1/shell/pc1-shell$'
systemd-run --unit=fdm-controller-validation-20261005 --uid=player \
    --working-directory="$app" --setenv=HOME=/var/home/player --setenv=DISPLAY=:0 \
    --setenv=XDG_RUNTIME_DIR=/run/user/1000 \
    --setenv=DBUS_SESSION_BUS_ADDRESS=unix:path=/run/user/1000/bus \
    --setenv=FDM_CONTROLLER_PORTABLE=1 --setenv=FDM_CONTROLLER_UI=1 \
    --setenv='FDM_DOWNLOAD_DIR=Z:\var\home\player\Downloads\' \
    --setenv='FDM_NOTIFICATION_DIR=Z:\var\home\player\.local\share\pc1\notification-events' \
    /usr/lib/pc1/windows/manager.py launch local-fdm-controller-20261005
sha256sum "$app/FDM.exe" "$app/fdmbtsupp.dll"
