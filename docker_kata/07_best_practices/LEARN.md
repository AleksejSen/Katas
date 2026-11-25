# Learn: Dockerfile Best Practices

The ideas and commands behind this kata. The task itself is in [README.md](README.md); the general Docker guide is [../LEARN.md](../LEARN.md).

## Concepts

- **`ARG` vs `ENV`:** `ARG` exists only during the build and is set with `--build-arg`. `ENV` is baked into the image and visible at run time. `ENV APP_VERSION=${APP_VERSION}` turns a build argument into a run-time variable. An `ARG` before `FROM` can choose the base image, but must be declared again after `FROM` to be used there.
- **Labels:** `LABEL org.opencontainers.image.*` stores metadata (version, source, authors) in the image, readable with `docker inspect`. Tools and registries display them.
- **Non-root user:** by default the process in a container runs as root. If an attacker breaks into the app, they are root inside the container, and one step closer to the host (mounted files, kernel bugs). `USER app` with a fixed UID (10001) limits that. A fixed UID also makes file ownership on volumes predictable.
- **`ENTRYPOINT` + `CMD`:** `ENTRYPOINT` is the program that always runs, `CMD` is its default arguments. `docker run image python -V` replaces only `CMD`, so the entrypoint still runs with `python -V` as arguments. `--entrypoint` replaces the entrypoint itself.
- **PID 1 and signals:** `docker stop` sends SIGTERM to PID 1 only. PID 1 is special in Linux: signals without a handler are ignored instead of killing it. If PID 1 is a shell that started your app as a child, the app never gets SIGTERM, and Docker sends SIGKILL after 10 s. Two fixes: run the app directly (exec form, `exec "$@"` in scripts), or use a tiny init such as `tini` (kata 03) or `docker run --init`, which forwards signals and reaps zombie processes.
- **Entrypoint script pattern:** do setup (wait for a database, render a config file), then `exec "$@"`. `exec` replaces the shell with the command, so the app becomes PID 1.
- **Graceful shutdown:** on SIGTERM the app should stop accepting new requests, finish the current ones and exit. `server.py` does this with a signal handler.
- **`HEALTHCHECK`:** a command Docker runs regularly inside the container. It turns "the process is running" into "the app answers". Orchestrators use it to restart or stop routing traffic to an unhealthy container.
- **`COPY --chown` / `--chmod`:** set ownership and permissions during the copy. A separate `RUN chown` would copy every file again into a new layer.
- **Secrets never go in the image:** every `ENV`, `ARG` and file is stored in the image layers and visible with `docker history` or `docker inspect`, even if a later step deletes it. Pass secrets at run time (`-e`, mounted files, Docker/Compose secrets) or use `RUN --mount=type=secret` at build time.
- **Least privilege at run time:** `--read-only` makes the root filesystem read-only, `--cap-drop ALL` removes Linux capabilities the app does not need (like changing file ownership or binding ports below 1024).

## Commands

### `docker build --build-arg`

```bash
docker build -t kata-best --build-arg APP_VERSION=1.2.3 .
docker build -t kata-best --build-arg PYTHON_VERSION=3.12 .
```

### `docker inspect` for config, labels, health

```bash
docker image inspect --format '{{json .Config.Labels}}' kata-best
docker image inspect --format '{{.Config.User}} {{json .Config.Entrypoint}} {{json .Config.Cmd}}' kata-best
docker inspect --format '{{.State.Health.Status}}' best
docker inspect --format '{{json .State.Health.Log}}' best      # output of the last checks
```

### `docker stop` timing

```bash
time docker stop best           # fast = SIGTERM handled; ~10 s = SIGKILL after timeout
docker stop -t 30 best          # allow a longer shutdown
docker run --init ...           # tini as PID 1, forwards signals
```

### Looking at PID 1

```bash
docker exec best cat /proc/1/cmdline | tr '\0' ' '; echo
docker top best                 # processes, seen from the host
```

### Finding leaked secrets

```bash
docker history --no-trunc kata-best | grep -i key
docker image inspect --format '{{json .Config.Env}}' kata-best
```

### Hardened run

```bash
docker run --rm -p 127.0.0.1:8002:8000 --read-only --cap-drop ALL --security-opt no-new-privileges kata-best
```

### Scanning

```bash
docker scout cves kata-best
trivy image kata-best
```

## Real-world use

- A production Dockerfile usually has all of these: pinned base, labels, non-root `USER`, exec-form `ENTRYPOINT`/`CMD`, a healthcheck and no secrets. Linters such as `hadolint` check most of them automatically.
- Slow `docker stop` / slow Kubernetes pod shutdowns are almost always a PID 1 signal problem. Check `/proc/1/cmdline` first.
- Scan images in CI and rebuild them regularly, even when your code has not changed, to pick up security fixes in the base image.
