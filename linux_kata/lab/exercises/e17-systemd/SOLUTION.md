# Solution: systemd

```bash
A=~/answers/e17

# 1. the unit file
sudo tee /etc/systemd/system/kata-quotes.service > /dev/null <<'UNIT'
[Unit]
Description=Kata quotes HTTP service
After=network.target

[Service]
User=quotes
ExecStart=/usr/local/bin/kata-quotes
Restart=on-failure

[Install]
WantedBy=multi-user.target
UNIT
sudo systemctl daemon-reload
sudo systemctl enable --now kata-quotes
systemctl status kata-quotes
sleep 1                                 # give it a moment to open its port

curl -s 127.0.0.1:8091 > $A/q2                                   # 2

# 3. a drop-in. Interactive: sudo systemctl edit kata-quotes
sudo mkdir -p /etc/systemd/system/kata-quotes.service.d
sudo tee /etc/systemd/system/kata-quotes.service.d/override.conf > /dev/null <<'UNIT'
[Service]
Environment=PORT=8092
UNIT
sudo systemctl daemon-reload            # systemctl edit does this for you
sudo systemctl restart kata-quotes
sleep 1
curl -s 127.0.0.1:8092

systemctl show -p MainPID --value kata-quotes > $A/q4            # 4 (again after task 12)

# 12. more settings in the same drop-in
sudo tee -a /etc/systemd/system/kata-quotes.service.d/override.conf > /dev/null <<'UNIT'
NoNewPrivileges=yes
PrivateTmp=yes
RestartSec=5
UNIT
sudo systemctl daemon-reload
sudo systemctl restart kata-quotes
sleep 1
curl -s 127.0.0.1:8092
systemctl show -p MainPID --value kata-quotes > $A/q4            # new PID after the restart
systemctl show -p ControlGroup --value kata-quotes > $A/q13      # 13: /system.slice/kata-quotes.service
systemd-cgls -u kata-quotes.service

# 5. the broken job
systemctl status kata-report
echo 203/EXEC > $A/q5                   # "Main process exited, code=exited, status=203/EXEC"
sudo journalctl -u kata-report --no-pager | grep status=
systemctl cat kata-report               # ExecStart=/usr/local/bin/kata-reprot  <- typo
ls -l /usr/local/bin/kata-rep*          # the real program is kata-report
sudo sed -i 's/kata-reprot/kata-report/' /etc/systemd/system/kata-report.service
sudo systemctl daemon-reload
sudo systemctl start kata-report
systemctl status kata-report            # "Deactivated successfully", status=0/SUCCESS
cat /var/lib/kata-report/report.txt

# 6-7. the legacy agent
systemctl cat kata-legacy | grep ExecStart > $A/q6
sudo systemctl mask --now kata-legacy   # stop + link to /dev/null
systemctl is-enabled kata-legacy        # masked

# 8. the timer
sudo tee /etc/systemd/system/kata-cleanup.service > /dev/null <<'UNIT'
[Unit]
Description=Kata cleanup job

[Service]
Type=oneshot
ExecStart=/usr/local/bin/kata-cleanup
UNIT
sudo tee /etc/systemd/system/kata-cleanup.timer > /dev/null <<'UNIT'
[Unit]
Description=Run kata-cleanup every 15 minutes

[Timer]
OnCalendar=*:0/15
Persistent=true

[Install]
WantedBy=timers.target
UNIT
sudo systemctl daemon-reload
sudo systemctl enable --now kata-cleanup.timer
systemctl list-timers kata-cleanup.timer

sudo systemctl start kata-cleanup.service                        # 9
sudo journalctl -u kata-cleanup -n 3 --no-pager

systemctl get-default > $A/q10                                   # 10
echo 'sudo systemctl daemon-reload' > $A/q11                     # 11
```

System logs are only visible to root and the groups `adm` and
`systemd-journal`, hence `sudo journalctl`. Without it you only see your
own processes' messages.

Why `mask` and not `disable`: a disabled unit can still be started by hand
or pulled in by another unit (`Wants=`/`Requires=`). A masked unit is a
symlink to `/dev/null`, so systemd refuses to start it at all. Undo with
`systemctl unmask`.
