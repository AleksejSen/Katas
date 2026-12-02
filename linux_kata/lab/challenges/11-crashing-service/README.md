# A service that keeps crashing

**Scenario:** monitoring pages you at 03:00: `orderd` is down. Someone
already tried `systemctl restart orderd` a few times and gave up. It's
your turn. Get it running, make it start at boot, and keep the fix clean:
**don't change the unit file**, fix the system around it.

The challenge starts the broken service when you run `kata start 11`.

### Tasks

1. Look at the state of `orderd`. Why doesn't `systemctl start orderd`
   even try any more? (Not checked; see LEARN.)
2. Find the **first** `FATAL` error `orderd` logged and save the
   message, exactly as `journalctl -o cat` prints it, to
   `~/answers/11-first-error.txt`.
3. Fix the problems **one by one**. Each fix reveals the next error. There
   are three. Rules:
   - `orderd` keeps running as the user `orderd`
   - its config contains a database password: it must **not** become
     readable for every user
   - nothing may become world-writable
4. One of the problems is another process. Write its **PID** to
   `~/answers/11-port-pid.txt` **before** you get rid of it.
5. In the end `orderd` must be **active**, **enabled** at boot, and
   `curl 127.0.0.1:8080/health` must answer `ok`.

Check with:

```bash
kata check 11
```

`kata start 11` sets up the broken state again.
