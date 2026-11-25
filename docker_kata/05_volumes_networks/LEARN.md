# Learn: Volumes & Networks

The ideas and commands behind this kata. The task itself is in [README.md](README.md); the general Docker guide is [../LEARN.md](../LEARN.md).

## Concepts

- **Why mounts:** a container's writable layer disappears with `docker rm`. A mount puts a directory from outside the container at a path inside it. Writes there go to the mount, not to the writable layer.
- **Bind mount:** a host path mounted into the container (`-v "$PWD":/work`). The container sees the host files live, which is great for source code during development and for config files. The path must be absolute, hence `"$PWD"`.
- **Named volume:** storage created and managed by Docker (`-v kata-data:/data`), under `/var/lib/docker/volumes/` on Linux. It exists until you remove it, independent of any container. Use it for databases and other data the app owns. An empty named volume is filled with the image's files at that path the first time it is mounted, a bind mount is not.
- **tmpfs:** a mount in RAM (`--tmpfs /tmp`). Fast, never written to disk, gone when the container stops.
- **`:ro`:** read-only. Use it for anything the container should only read, such as config or source code it only runs.
- **File ownership:** the container runs as root (uid 0) by default, so files it writes to a bind mount are owned by root on the host. The kernel only knows numeric IDs, not names. `--user "$(id -u):$(id -g)"` makes the container write as you.
- **Default bridge vs user-defined network:** every container gets an IP on the default `bridge` network (`172.17.0.0/16`), but containers there cannot find each other by name. On a user-defined network (`docker network create`) Docker runs an embedded DNS server at `127.0.0.11`, so `http://web` resolves to the container named `web`. Compose always creates one for you (kata 06).
- **Publishing ports:** `-p host:container` forwards traffic *from the host* to the container. Containers on the same network talk to each other on the container port directly, without `-p`. `-p 8081:80` listens on all host interfaces, and Docker's iptables rules bypass firewalls like ufw. `-p 127.0.0.1:8081:80` is only reachable from the host itself.
- **`EXPOSE` is documentation:** it only records which port the app uses. It does not publish anything.

## Commands

### `docker run -v` / `--mount`

```bash
docker run --rm -v "$PWD":/work:ro alpine:3.22 ls /work                # bind mount, read-only
docker run --rm -v kata-data:/data alpine:3.22 ls /data                # named volume (created if missing)
docker run --rm --mount type=bind,src="$PWD",dst=/work alpine:3.22 ls  # long form, errors if src is missing
docker run --rm --tmpfs /tmp alpine:3.22 df -h /tmp
docker run --rm --user "$(id -u):$(id -g)" -v "$PWD":/work alpine:3.22 touch /work/mine.txt
```

### `docker volume`

```bash
docker volume create kata-data
docker volume ls
docker volume inspect --format '{{.Mountpoint}}' kata-data
docker volume rm kata-data
docker volume prune             # remove volumes no container uses (careful: data!)
```

### `docker network`

```bash
docker network create kata-net
docker network ls
docker network inspect kata-net                    # subnet and connected containers
docker run -d --name web --network kata-net nginx:alpine
docker network connect kata-net other-container    # add a running container
docker network rm kata-net
```

### Testing name resolution from inside

```bash
docker run --rm --network kata-net alpine:3.22 wget -qO- http://web
docker run --rm --network kata-net alpine:3.22 nslookup web
```

### `docker port`

```bash
docker run -d --name web -p 127.0.0.1:8081:80 nginx:alpine
docker port web                 # 80/tcp -> 127.0.0.1:8081
```

## Real-world use

- Databases go on named volumes, and backups of those volumes are your job: `docker run --rm -v pgdata:/data -v "$PWD":/backup alpine tar czf /backup/pg.tgz -C /data .`
- Bind-mount source code in development for live reload, but `COPY` it into the image for production, so the image is self-contained.
- Bind ports to `127.0.0.1` unless the service really must be reachable from the network. Put a reverse proxy in front of anything public.
