# Docker Kata 05: Volumes & Networks

**Topics:** bind mounts, named volumes, tmpfs, user-defined networks, DNS between containers, port publishing

The ideas and commands behind this kata are in [LEARN.md](LEARN.md); the general Docker guide is [../LEARN.md](../LEARN.md).

A container's writable layer disappears with the container. Anything you want to keep, or
share with the host, goes in a **mount**:

| Type | Syntax | Use for |
|---|---|---|
| Bind mount | `-v "$PWD":/work` or `--mount type=bind,src="$PWD",dst=/work` | Source code during development, config files |
| Named volume | `-v pgdata:/var/lib/postgresql/data` | Databases and any data Docker should manage |
| tmpfs | `--tmpfs /tmp` | Scratch space in RAM, never written to disk |

Append `:ro` to make a mount read-only (`-v "$PWD":/work:ro`).

Containers on the default `bridge` network can only reach each other by IP. On a
**user-defined network** Docker runs an internal DNS server, so containers find each
other **by name**. `-p host:container` is only needed for traffic coming *from the host*;
container-to-container traffic uses the container port directly.

---

## Exercise 1: Bind mount

**Problem:** Run `python:3.13-slim` with this directory mounted at `/work` (read-only)
and execute `/work/counter.py`. Then try to create a file in `/work` from inside
the container.

```bash
# Write your solution here
```

---

## Exercise 2: File ownership

**Problem:** Mount the current directory read-write and create `out.txt` from inside
the container. Who owns it on the host? Repeat with `--user "$(id -u):$(id -g)"`.

```bash
# Write your solution here
```

---

## Exercise 3: Named volume persistence

**Problem:** Create a named volume `kata-data`. Run `counter.py` three times in fresh
`--rm` containers with `DATA_DIR=/data` and the volume mounted at `/data`. The
count should keep increasing. Find where the volume lives on the host.

```bash
# Write your solution here
```

---

## Exercise 4: Share a volume between containers

**Problem:** Start an `alpine:3.22` container that appends the date to
`/data/log.txt` every second (detached, named `writer`). From a second container,
`tail` that file through the same volume.

```bash
# Write your solution here
```

---

## Exercise 5: User-defined network and DNS

**Problem:** Create network `kata-net`. Run `nginx:alpine` on it named `web` (no `-p`).
From an `alpine:3.22` container on the same network, fetch `http://web`. Then try the
same from a container on the default network.

```bash
# Write your solution here
```

---

## Exercise 6: Ports

**Problem:** Publish `web` on host port 8081, bound only to 127.0.0.1. Verify with curl
and with `docker port`. What is the difference between `-p 8081:80` and
`-p 127.0.0.1:8081:80`?

```bash
# Write your solution here
```

---

## Exercise 7: Cleanup

**Problem:** Remove the containers, the network and the volume.

```bash
# Write your solution here
```

---

<details>
<summary>Click to reveal solutions</summary>

### Exercise 1
```bash
docker run --rm -v "$PWD":/work:ro python:3.13-slim python /work/counter.py
docker run --rm -v "$PWD":/work:ro alpine:3.22 touch /work/x   # Read-only file system
```

### Exercise 2
```bash
docker run --rm -v "$PWD":/work alpine:3.22 sh -c 'echo hi > /work/out.txt'
ls -l out.txt              # owned by root: containers run as uid 0 by default
sudo rm out.txt            # or remove it from a container
docker run --rm --user "$(id -u):$(id -g)" -v "$PWD":/work alpine:3.22 sh -c 'echo hi > /work/out.txt'
ls -l out.txt && rm out.txt
```

### Exercise 3
```bash
docker volume create kata-data
for i in 1 2 3; do
  docker run --rm -e DATA_DIR=/data -v kata-data:/data -v "$PWD":/work:ro \
    python:3.13-slim python /work/counter.py
done
docker volume inspect --format '{{.Mountpoint}}' kata-data
```
(`-v kata-data:/data` would also create the volume automatically.)

### Exercise 4
```bash
docker run -d --name writer -v kata-data:/data alpine:3.22 \
  sh -c 'while true; do date >> /data/log.txt; sleep 1; done'
docker run --rm -v kata-data:/data:ro alpine:3.22 tail -n 3 /data/log.txt
```

### Exercise 5
```bash
docker network create kata-net
docker run -d --name web --network kata-net nginx:alpine
docker run --rm --network kata-net alpine:3.22 wget -qO- http://web | head -4
docker run --rm alpine:3.22 wget -qO- -T 3 http://web   # bad address: no DNS on default bridge
```

### Exercise 6
```bash
docker rm -f web
docker run -d --name web --network kata-net -p 127.0.0.1:8081:80 nginx:alpine
curl -s localhost:8081 | head -4
docker port web
```
`-p 8081:80` listens on **all** host interfaces (reachable from your LAN, and Docker's
iptables rules bypass ufw). `127.0.0.1:8081:80` is only reachable from this machine.

### Exercise 7
```bash
docker rm -f web writer
docker network rm kata-net
docker volume rm kata-data
```

</details>
