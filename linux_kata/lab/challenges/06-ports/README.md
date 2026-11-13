# Ports: what is listening on this machine?

**Scenario:** The cloud provider's security scanner reports an **unexpected
open port** on `cloud-vm-01`. Find out what is listening, who runs it and
where the program lives, then remove the intruder.

`kata start 06` starts several network services in the background.

### Tasks

1. List every **TCP port in LISTEN state**, as numbers sorted ascending,
   one per line → `~/answers/06-tcp-ports.txt`

2. One TCP port only accepts connections **from the machine itself** (it is
   bound to localhost, not to all interfaces). Which port?
   → `~/answers/06-local-port.txt`

3. Which program (process **name**) is listening on **UDP** port `5514`?
   → `~/answers/06-udp-name.txt`

4. Something is listening on TCP port **31337**. That port is a classic
   backdoor sign. Find:
   - its **PID** → `~/answers/06-pid.txt`
   - the **user** it runs as → `~/answers/06-user.txt`
   - the **full path of the file** it runs from. The process name lies,
     so check the real path. → `~/answers/06-path.txt`

5. A web server listens on port 8080. Request its front page with `curl`.
   The page contains a **secret word**. Write the word (just the word) to
   `~/answers/06-secret.txt`

6. **Kill the backdoor** and make sure port 31337 is no longer listening.
   Delete its program file too.

Check with:

```bash
kata check 06
```
