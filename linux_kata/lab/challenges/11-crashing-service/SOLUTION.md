# Solution: a service that keeps crashing

```bash
systemctl status orderd                    # failed ... "Start request repeated too quickly"
sudo journalctl -u orderd -o cat | grep FATAL | head -1 > ~/answers/11-first-error.txt
#   orderd: FATAL: cannot read /etc/orderd/orderd.conf: Permission denied
systemctl cat orderd                       # User=orderd, Restart=always, RestartSec=1

# Problem 1: the config is root-only (600 root:root)
ls -l /etc/orderd/orderd.conf
sudo chgrp orderd /etc/orderd/orderd.conf
sudo chmod 640 /etc/orderd/orderd.conf     # root rw, group orderd r, others nothing
sudo systemctl reset-failed orderd && sudo systemctl start orderd
sudo journalctl -u orderd -n 5 -o cat

# Problem 2: the data directory belongs to root
#   orderd: FATAL: data directory /var/lib/orderd is not writable: Permission denied
sudo chown orderd:orderd /var/lib/orderd
sudo systemctl reset-failed orderd && sudo systemctl start orderd
sudo journalctl -u orderd -n 5 -o cat

# Problem 3: the port is taken
#   orderd: FATAL: cannot listen on 127.0.0.1:8080: Address already in use
sudo ss -tlnp | grep 8080                  # users:(("orderd-old",pid=1234,...))
pgrep -x orderd-old > ~/answers/11-port-pid.txt
sudo pkill -x orderd-old
sudo systemctl reset-failed orderd && sudo systemctl start orderd

systemctl status orderd                    # active (running)
sudo systemctl enable orderd
curl 127.0.0.1:8080/health                 # ok
```

Why not just `chmod 644` the config or `777` the directory? It would
work, but anyone on the machine could then read the database password
or plant files in the service's data. The service user needs access,
nobody else.

A cleaner long-term fix the unit owner could add: `StateDirectory=orderd`
(systemd then creates `/var/lib/orderd` with the right owner) and
`ConfigurationDirectory=orderd`.
