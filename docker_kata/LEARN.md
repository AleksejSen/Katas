# Learn: Docker, from the CLI to production-ready images

This guide explains the ideas behind the katas: what images, containers
and layers are, how to **read** what Docker prints (`docker ps`,
`docker build`, `docker history`, `docker compose ps`), and the commands
you use every day: running and debugging containers, writing Dockerfiles,
the build cache, multi-stage builds, volumes, networks and Compose. Each
section links the katas that practise it.

Read sections 1 to 5 before kata 01 and the rest as you reach the
matching katas. The cheat sheet at the end is a quick reference.

All example output is real, from Docker 26 and Compose 2.26 running the katas.

---

## 1. The model: images, containers, layers

```
 Dockerfile ──docker build──▶ image ──docker run──▶ container ──▶ container ...
 (recipe)                     (read-only layers)    (image + writable layer + process)
```

- **Image:** a read-only stack of filesystem layers plus metadata
  (default command, environment, working directory, user). It never
  changes once built. A new build makes a new image.
- **Container:** a running (or stopped) instance of an image. It adds a
  thin **writable layer** on top, and runs one main process with its own
  process tree, network interface and hostname.
- **Layer:** the files one Dockerfile step added or changed. Images built
  on the same base share its layers on disk.

```
container  ┌───────────────────────────────┐  writable, deleted by docker rm
           ├───────────────────────────────┤
image      │ COPY app.py .                 │  read-only, shared
           │ WORKDIR /app                  │
           │ python:3.13-slim layers ...   │
           └───────────────────────────────┘
```

A container is **not a virtual machine**. It is an ordinary Linux process
that the kernel isolates with *namespaces* (own PID 1, own network, own
filesystem view) and limits with *cgroups* (CPU, memory). It shares the
host's kernel, which is why it starts in milliseconds.

Kata: [01_cli_basics](01_cli_basics/README.md).

## 2. Setting up

```bash
docker version                      # client and server (daemon) versions
docker compose version              # the Compose plugin
docker info                         # storage driver, number of images/containers, ...
sudo usermod -aG docker "$USER"     # run docker without sudo (log out and in again)
```

The `docker` command is a client. It sends requests to the Docker
daemon (`dockerd`), which builds images and runs containers. Being in
the `docker` group is effectively root on that machine, because you can
mount any host directory into a container.

## 3. Running containers

```bash
docker run --rm alpine:3.22 echo hi                # one-off command, remove afterwards
docker run -it --rm alpine:3.22 sh                 # interactive shell
docker run -d --name web -p 8080:80 nginx:alpine   # background service
docker run --rm -e KEY=value alpine:3.22 env       # environment variable
docker run --rm -v "$PWD":/work alpine:3.22 ls /work   # mount the current directory
```

Everything **before** the image name is an option for Docker, everything
**after** it replaces the image's default command:

```
docker run  --rm -e GREETING=hi   kata-app   python -c "print(1)"
            └─ docker options ─┘  └ image ┘  └─ command (replaces CMD) ─┘
```

A container lives exactly as long as its main process. When the command
finishes, the container stops. That is why `docker run alpine:3.22` with no
command (default `sh`, no terminal) exits at once.

Kata: [01_cli_basics](01_cli_basics/README.md).

## 4. Reading `docker ps`

```
$ docker ps -a
CONTAINER ID   IMAGE          COMMAND                  CREATED         STATUS                              PORTS                    NAMES
029a7f5c17a7   alpine:3.22    "sh -c 'exit 3'"         1 second ago    Exited (3) Less than a second ago                            learnexit
87ccfb4d1f64   nginx:alpine   "/docker-entrypoint.…"   2 seconds ago   Up 1 second                         127.0.0.1:8099->80/tcp   learnweb
```

- **CONTAINER ID / NAMES:** either one works in every command. Without
  `--name` Docker makes up a name like `quirky_hopper`.
- **COMMAND:** the entrypoint + command, cut off with `…`. See it in full
  with `docker ps --no-trunc` or `docker inspect`.
- **STATUS:** `Up ...` is running. `Exited (N)` is stopped, with the exit
  code of the main process:

  | Code | Meaning |
  |---|---|
  | 0 | finished normally |
  | 1, 2, 3 ... | the app reported an error (look at `docker logs`) |
  | 125 | `docker run` itself failed (bad option) |
  | 126 / 127 | command not executable / not found in the image |
  | 137 | 128 + 9: SIGKILL (`docker kill`, stop timeout, out of memory) |
  | 143 | 128 + 15: SIGTERM, a clean `docker stop` |

  With a healthcheck the status also shows `(healthy)`, `(unhealthy)` or
  `(health: starting)`.
- **PORTS:** `127.0.0.1:8099->80/tcp` means host address and port →
  container port. `80/tcp` without an arrow means the port is only
  *exposed* (documented), not reachable from the host.

`docker ps` shows only running containers. Add `-a` to see stopped ones,
which is where you find the container that crashed.

## 5. Looking inside: logs, exec, inspect

```bash
docker logs web                     # stdout + stderr of the main process
docker logs -f --tail 20 web        # follow
docker exec -it web sh              # a shell next to the main process
docker exec web cat /etc/nginx/nginx.conf
docker inspect web                  # everything, as JSON
docker inspect --format '{{.State.Status}} {{.NetworkSettings.IPAddress}} {{json .HostConfig.PortBindings}}' web
```

```
running 172.17.0.2 {"80/tcp":[{"HostIp":"127.0.0.1","HostPort":"8099"}]}
```

`docker exec` only works on a **running** container. For a container
that exits at start-up, read `docker logs` (it works on stopped
containers too), or start the image with a shell instead of its command:
`docker run --rm -it --entrypoint sh <image>`.

Kata: [01_cli_basics](01_cli_basics/README.md).

## 6. Writing a Dockerfile

```dockerfile
FROM python:3.13-slim          # base image, always with a pinned tag
WORKDIR /app                   # cd (and mkdir) for the following steps and at run time
COPY app.py .                  # build context -> image
RUN pip install --no-cache-dir rich   # run a command at build time, new layer
ENV GREETING="hello"           # environment, build time and run time
USER app                       # run as this user from here on
EXPOSE 8000                    # documentation only
CMD ["python", "app.py"]       # default command at run time
```

```bash
docker build -t kata-app .     # "." is the build context: what COPY can see
docker run --rm kata-app
```

Two things that confuse almost everyone:

- **`RUN` runs at build time, `CMD` at run time.** `RUN` changes the
  image, `CMD` only stores what to start later.
- **Exec form vs shell form.** `CMD ["python", "app.py"]` starts Python
  as PID 1. `CMD python app.py` starts `/bin/sh -c "python app.py"`, and
  `sh` becomes PID 1. Signals from `docker stop` go to PID 1 only (section 13).

`ENTRYPOINT` and `CMD` together: `ENTRYPOINT` is the fixed program, `CMD`
its default arguments. `docker run image a b` replaces `CMD` with `a b`.

| Dockerfile | `docker run img` runs | `docker run img x y` runs |
|---|---|---|
| `CMD ["python","app.py"]` | `python app.py` | `x y` |
| `ENTRYPOINT ["python","app.py"]` | `python app.py` | `python app.py x y` |
| `ENTRYPOINT ["entrypoint.sh"]` + `CMD ["python","server.py"]` | `entrypoint.sh python server.py` | `entrypoint.sh x y` |

Katas: [02_first_dockerfile](02_first_dockerfile/README.md), [07_best_practices](07_best_practices/README.md).

## 7. Reading `docker history`

```
$ docker history kata-app
IMAGE          CREATED       CREATED BY                                      SIZE      COMMENT
a4f17610c26e   3 weeks ago   CMD ["python" "app.py"]                         0B        buildkit.dockerfile.v0
<missing>      3 weeks ago   ENV GREETING=hello from the image               0B        buildkit.dockerfile.v0
<missing>      3 weeks ago   COPY app.py . # buildkit                        387B      buildkit.dockerfile.v0
<missing>      3 weeks ago   WORKDIR /app                                    0B        buildkit.dockerfile.v0
<missing>      3 weeks ago   CMD ["python3"]                                 0B        buildkit.dockerfile.v0
<missing>      3 weeks ago   RUN /bin/sh -c set -eux;  for src in idle3 p…   36B       buildkit.dockerfile.v0
<missing>      3 weeks ago   RUN /bin/sh -c set -eux;   savedAptMark="$(a…   35.7MB    buildkit.dockerfile.v0
```

- Newest layer at the **top**. The first lines are your Dockerfile, the
  ones below come from the base image (`python:3.13-slim`).
- **SIZE** is what the step added. `0B` steps only changed metadata.
- **`<missing>`** is normal: intermediate layers have no image ID of their
  own with BuildKit, it does not mean anything is broken.
- `docker history --no-trunc` shows every command in full, including any
  secret you put in an `ENV` or `ARG` (kata 07).

Kata: [03_layers_caching](03_layers_caching/README.md).

## 8. The build cache

For each step the builder asks: *have I already built exactly this step
on top of exactly this parent layer?* For `RUN` it compares the command
text, for `COPY`/`ADD` also the checksums of the files. On a match it
reuses the layer and prints `CACHED`:

```
#7 [4/6] COPY requirements.txt .
#7 CACHED
#8 [5/6] RUN pip install --no-cache-dir -r requirements.txt
#8 CACHED
```

The first step that misses the cache, **and every step after it**, is
rebuilt. So order the steps from rarely to often changing:

```dockerfile
RUN apt-get update && apt-get install -y --no-install-recommends tini \
 && rm -rf /var/lib/apt/lists/*         # 1. system packages, one RUN, cleaned up
COPY requirements.txt .                 # 2. dependency list alone
RUN pip install --no-cache-dir -r requirements.txt
COPY src/ ./src/                        # 3. source code last
```

Files deleted in a later layer still take space in the earlier one, which
is why install and cleanup belong in the **same** `RUN`. A `.dockerignore`
keeps `.git`, `.env`, caches and build output out of the build context.

Kata: [03_layers_caching](03_layers_caching/README.md).

## 9. Multi-stage builds

```dockerfile
FROM gcc:14 AS build                     # stage 1: has the compiler (>1 GB)
WORKDIR /src
COPY main.cpp .
RUN g++ -std=c++23 -O2 -static -o hello main.cpp

FROM scratch                             # stage 2: empty image
COPY --from=build /src/hello /hello      # only the binary comes along
ENTRYPOINT ["/hello"]
```

The final image is the last stage, about 2.6 MB here. `--target build`
stops at an earlier stage, useful for debugging and for test stages.
`scratch` has no shell and no libc, so it only runs static binaries.

Kata: [04_multistage](04_multistage/README.md).

## 10. Storing data: bind mounts, volumes, tmpfs

```
host                                  container
/home/alex/project ──bind mount──▶   /work          you manage the files
docker volume "pgdata" ──volume──▶   /var/lib/postgresql/data   Docker manages it
RAM ──tmpfs──▶                       /tmp           gone when the container stops
```

| | Bind mount | Named volume | tmpfs |
|---|---|---|---|
| Syntax | `-v "$PWD":/work` | `-v data:/data` | `--tmpfs /tmp` |
| Lives in | your directory | `/var/lib/docker/volumes/` | RAM |
| Survives `docker rm` | yes | yes | no |
| Removed by | you | `docker volume rm`, `compose down -v` | container stop |
| Typical use | source code, config | databases, app data | scratch files |

Add `:ro` for read-only. Files written by a container that runs as root
are owned by root on the host. Use `--user "$(id -u):$(id -g)"` to avoid that.

Kata: [05_volumes_networks](05_volumes_networks/README.md).

## 11. Networking and ports

- Every container gets its own network interface and IP address
  (`172.17.0.2` on the default bridge).
- On a **user-defined network** (`docker network create`, and every Compose
  project) containers find each other **by name** through Docker's DNS.
  On the default bridge they cannot.
- Containers on the same network talk on the **container port**
  directly. `-p` is only for traffic coming from the host:

```
browser ──▶ host 127.0.0.1:8000 ──(-p 127.0.0.1:8000:8000)──▶ web:8000 ──▶ redis:6379
                                                              └──── same network, no -p ────┘
```

- `-p 8000:8000` listens on **all** host interfaces, and Docker's iptables
  rules go around ufw. Use `-p 127.0.0.1:8000:8000` unless the port really
  must be public.

Kata: [05_volumes_networks](05_volumes_networks/README.md).

## 12. Compose

```yaml
services:
  web:
    build: ./web
    ports: ["127.0.0.1:8000:8000"]
    environment:
      REDIS_HOST: redis              # service name = hostname
    depends_on:
      redis:
        condition: service_healthy
  redis:
    image: redis:7-alpine
    volumes: [redis-data:/data]
    healthcheck:
      test: ["CMD", "redis-cli", "ping"]
volumes:
  redis-data:
```

```
$ docker compose ps
NAME                 IMAGE            COMMAND                  SERVICE   CREATED          STATUS                    PORTS
06_compose-redis-1   redis:7-alpine   "docker-entrypoint.s…"   redis     18 seconds ago   Up 17 seconds (healthy)   6379/tcp
06_compose-web-1     06_compose-web   "python app.py"          web       18 seconds ago   Up 12 seconds (healthy)   127.0.0.1:8000->8000/tcp
```

Names are `<project>-<service>-<number>`. The project name is the
directory name unless you set one.

```bash
docker compose up -d --build     # create or update everything
docker compose logs -f web
docker compose exec redis redis-cli get hits
docker compose config            # the final file after .env and overrides
docker compose down              # remove containers + network, keep volumes
docker compose down -v           # ... and the volumes (data gone)
```

`depends_on` only controls start-up order. If Redis dies later, `web`
keeps running, so the app must handle a lost connection itself.

Kata: [06_compose](06_compose/README.md).

## 13. Production-ready images

- **Pin versions** of base images and packages.
- **Run as non-root:** `USER app` with a fixed UID.
- **PID 1 must handle signals:** exec form, `exec "$@"` at the end of
  entrypoint scripts, or `tini` / `docker run --init`. Otherwise
  `docker stop` waits 10 s and then kills the app (exit code 137).
- **Add a `HEALTHCHECK`** that tests that the app answers, not just that
  the process exists.
- **No secrets in the image:** every `ENV`, `ARG` and copied file is
  readable from the layers. Pass them at run time or use
  `RUN --mount=type=secret`.
- **Small images:** slim or distroless bases, multi-stage builds, no
  package caches.
- **Run with least privilege:** `--read-only`, `--cap-drop ALL`,
  `--security-opt no-new-privileges`.
- **Scan and rebuild regularly:** `docker scout cves`, `trivy image`.

Kata: [07_best_practices](07_best_practices/README.md).

## 14. When a container does not work

1. `docker ps -a`: is it running? What is the exit code (table in section 4)?
2. `docker logs <name>`: what did the app say before it stopped?
3. `docker inspect <name>`: right command, environment, mounts, ports?
   `docker image inspect <image> --format '{{json .Config}}'` for the image defaults.
4. Get a shell: `docker exec -it <name> sh` if it runs,
   `docker run --rm -it --entrypoint sh <image>` if it does not.
5. Network: from a container on the same network, try
   `wget -qO- http://<service>:<container-port>`. From the host, check
   `docker port <name>` and that the app listens on `0.0.0.0`, not on
   `127.0.0.1` inside the container.
6. Build: `docker build --progress=plain --no-cache .` shows every step in full.

## 15. Cleaning up

```
$ docker system df
TYPE            TOTAL     ACTIVE    SIZE      RECLAIMABLE
Images          29        3         76.16GB   76.14GB (99%)
Containers      10        0         1.405GB   1.405GB (100%)
Local Volumes   56        9         36.21MB   36.21MB (100%)
Build Cache     255       0         68.47GB   68.47GB
```

Images and build cache grow quietly. **RECLAIMABLE** is what nothing uses.

```bash
docker container prune          # stopped containers
docker image prune              # dangling images (-a: all unused images)
docker builder prune            # build cache
docker volume prune             # unused volumes: this deletes data!
docker system prune             # containers, networks, dangling images
```

---

## Cheat sheet

```
model        Dockerfile --build--> image (read-only layers) --run--> container (+ writable layer)
             container = isolated process, lives as long as its PID 1

run          docker run [--rm] [-it] [-d] [--name n] [-p 127.0.0.1:H:C] [-e K=V] [-v src:dst[:ro]] image [cmd]
list         docker ps [-a] [-q]   docker images   docker volume ls   docker network ls
look         docker logs [-f] [--tail N] c   docker exec -it c sh   docker inspect --format '{{...}}' c
             docker port c   docker top c   docker stats --no-stream
lifecycle    docker stop c (TERM, KILL after 10 s)   docker start c   docker kill c   docker rm [-f] c
exit codes   0 ok   1+ app error   125 docker   126/127 cmd   137 SIGKILL/OOM   143 SIGTERM

build        docker build -t name[:tag] [-f file] [--target stage] [--build-arg K=V] [--progress=plain] [--no-cache] .
layers       docker history [--no-trunc] image
dockerfile   FROM  WORKDIR  COPY [--from=stage] [--chown=u:g]  RUN  ENV  ARG  USER  EXPOSE  HEALTHCHECK
             ENTRYPOINT ["fixed"] + CMD ["default", "args"]   always exec form (JSON array)
cache        stable steps first: system pkgs -> dependency manifest + install -> source
             install + cleanup in ONE RUN   .dockerignore

storage      -v "$PWD":/work (bind)   -v name:/data (volume)   --tmpfs /tmp   :ro
             --user "$(id -u):$(id -g)" to avoid root-owned files
network      docker network create n   --network n   containers reach each other by name on n
             -p only for host -> container   bind to 127.0.0.1

compose      docker compose up -d [--build] [--scale s=N]   ps   logs -f s   exec s cmd
             run --rm s cmd   stop/start/restart s   config   down [-v]
             service name = hostname   .env fills ${VARS}   depends_on: condition: service_healthy

debug        ps -a -> logs -> inspect -> exec / run --entrypoint sh -> network from inside
cleanup      docker system df   container/image/builder/volume prune   system prune
```
