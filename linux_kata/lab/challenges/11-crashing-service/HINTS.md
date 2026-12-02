# Hints: a service that keeps crashing

- `systemctl status orderd`: the log line `Start request repeated too
  quickly` (on some versions also `Result: start-limit-hit`) means systemd
  gave up after too many restarts in a short time. `sudo systemctl
  reset-failed orderd` lets you try again.
- `sudo journalctl -u orderd -o cat | grep FATAL | head -1`
- Work in a loop: fix one thing → `sudo systemctl reset-failed orderd;
  sudo systemctl start orderd` → `sudo journalctl -u orderd -n 5 -o cat`.
- Permission denied on the config: who runs the service (`User=`), and
  who may read the file (`ls -l`)? Give the **group** `orderd` read access.
- Address already in use: `sudo ss -tlnp | grep 8080`.
- Data directory not writable: `chown` it to the service user.
- `sudo systemctl enable orderd` for the boot part.
