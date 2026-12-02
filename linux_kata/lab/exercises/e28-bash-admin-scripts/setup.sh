#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"

fresh_dirs
crontab -r -u student 2>/dev/null
for u in kata-e28-broken kata-e28-idle; do
    systemctl reset-failed $u.service &>/dev/null
    rm -f /etc/systemd/system/$u.service
done

# Units for svc-check.sh: one failed, one never started
cat > /etc/systemd/system/kata-e28-broken.service <<'UNIT'
[Unit]
Description=e28: a service that fails
[Service]
Type=oneshot
ExecStart=/bin/false
UNIT
cat > /etc/systemd/system/kata-e28-idle.service <<'UNIT'
[Unit]
Description=e28: a service nobody started
[Service]
Type=oneshot
ExecStart=/bin/true
UNIT
systemctl daemon-reload
systemctl start kata-e28-broken.service &>/dev/null

# Releases for deploy.sh
cd $P
mkdir -p dist releases
for v in 1.0 1.1 2.0; do
    d=$(mktemp -d)
    mkdir -p "$d/bin"
    echo "${v/2.0/1.9}" > "$d/VERSION"          # the 2.0 tarball is mislabelled
    printf '#!/bin/sh\necho "app %s"\n' "$v" > "$d/bin/app"
    chmod 755 "$d/bin/app"
    tar -czf dist/app-$v.tar.gz -C "$d" .
    rm -rf "$d"
done

# Empty scripts to fill in
for s in disk-alert users svc-check deploy prune setconf; do
    printf '#!/usr/bin/env bash\n' > $s.sh
    chmod 755 $s.sh
done
give_to_student
