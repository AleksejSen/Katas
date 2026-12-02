# Hints: systemd

1. Start from the example unit in `kata learn e17`: `[Unit]` with a
   `Description`, `[Service]` with `ExecStart=`, `User=` and `Restart=`,
   `[Install]` with `WantedBy=multi-user.target`. Write it with `sudo tee`
   or `sudo nano`, then `sudo systemctl daemon-reload` and
   `sudo systemctl enable --now kata-quotes`. `systemctl status kata-quotes`
   shows whether it worked.
2. `curl -s 127.0.0.1:8091`
3. `sudo systemctl edit kata-quotes` opens an editor for
   `/etc/systemd/system/kata-quotes.service.d/override.conf`. Put your lines
   **between** the comments at the top: a `[Service]` header and
   `Environment=PORT=8092`. Then `sudo systemctl restart kata-quotes`.
   `systemctl cat kata-quotes` shows the unit file plus all drop-ins.
4. `systemctl show -p MainPID --value kata-quotes`
5. `systemctl status kata-report` shows `Main PID: ... status=203/EXEC`.
   The table in section 5 of `kata learn e17` says what 203/EXEC means.
   Then `systemctl cat kata-report` and look closely at the program name.
   The unit lives in `/etc/systemd/system/`.
6. `systemctl cat kata-legacy`
7. `disable` only removes the boot-time symlink. You need the stronger one,
   which links the unit to `/dev/null`. `--now` stops it at the same time.
8. Two files. The service: `[Service]` with `Type=oneshot` and `ExecStart=`,
   no `[Install]` section needed. The timer: `[Timer]` with
   `OnCalendar=*:0/15` and `Persistent=true`, `[Install]` with
   `WantedBy=timers.target`. Check the expression with
   `systemd-analyze calendar '*:0/15'`. Enable the **timer**, not the service.
9. `sudo systemctl start kata-cleanup.service`
10. `systemctl get-default`
12. Add the three lines under `[Service]` in the drop-in
    (`sudo systemctl edit kata-quotes` opens it again), then restart.
    `systemctl show -p NoNewPrivileges,PrivateTmp,RestartUSec kata-quotes`
    shows what systemd made of them.
13. `systemctl show -p ControlGroup --value kata-quotes`, or
    `systemctl status kata-quotes` (the `CGroup:` line).
