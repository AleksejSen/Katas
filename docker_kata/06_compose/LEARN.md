# Learn: Docker Compose

The ideas and commands behind this kata. The task itself is in [README.md](README.md); the general Docker guide is [../LEARN.md](../LEARN.md).

## Concepts

- **Declarative setup:** `compose.yaml` describes what should exist: services, networks and volumes. `docker compose up` creates or updates the containers to match. It replaces long `docker run` commands that are hard to repeat.
- **Project:** all resources get a prefix, by default the directory name: here containers `06_compose-web-1` and `06_compose-redis-1`, network `06_compose_default`, volume `06_compose_redis-data`. `-p name` or `name:` at the top of the file changes it.
- **Service:** a container template. `build: ./web` builds an image from a Dockerfile, `image: redis:7-alpine` pulls one. A service can run as several identical containers (`--scale web=3`).
- **Default network and DNS:** every service joins the project network, and its service name is its hostname. `web` reaches Redis at `redis:6379`. With `--scale`, the name resolves to all replicas.
- **`ports` vs no ports:** `ports` publishes to the host. Redis has none, so it is only reachable from inside the project network, which is what you want for a database.
- **Variables:** `${WEB_PORT:-8000}` is filled in from your shell or from a `.env` file next to `compose.yaml` when the file is read. `environment:` sets variables inside the container. `docker compose config` shows the result after everything is filled in.
- **Healthchecks:** a command Docker runs regularly inside the container. Exit code 0 means healthy. `docker compose ps` shows `(healthy)`, `(unhealthy)` or `(health: starting)`.
- **`depends_on` with `condition: service_healthy`:** starts `web` only after Redis passes its healthcheck. Without a condition, Compose only waits for the Redis *container* to start, not for Redis to be ready. It only affects start-up order: if Redis dies later, `web` keeps running.
- **A healthcheck only checks what you test:** `web`'s `/health` returns `ok` without touching Redis, so `web` stays healthy even when Redis is down (exercise 4). A healthcheck that checks dependencies can also cause cascading restarts, so decide on purpose.
- **Restart policy:** `restart: unless-stopped` restarts the container if it crashes and after a Docker/host reboot, unless you stopped it yourself.
- **`down` vs `down -v`:** `down` removes containers and networks, but keeps named volumes. `down -v` removes volumes too, and the data with them.
- **Override files:** `compose.override.yaml` is merged automatically on top of `compose.yaml`. Use it for development-only settings such as bind mounts and debug ports.

## Commands

### `docker compose up` / `down`

```bash
docker compose up -d --build        # build images, then create and start everything
docker compose up -d --scale web=3  # run three web containers
docker compose down                 # remove containers and network, keep volumes
docker compose down -v              # also remove named volumes
```

### `docker compose ps` / `logs`

Real output from this kata:

```
$ docker compose ps
NAME                 IMAGE            SERVICE   STATUS                    PORTS
06_compose-redis-1   redis:7-alpine   redis     Up 17 seconds (healthy)   6379/tcp
06_compose-web-1     06_compose-web   web       Up 12 seconds (healthy)   127.0.0.1:8000->8000/tcp
```

`6379/tcp` without an arrow means "exposed, not published".

```bash
docker compose ps -a                # include stopped containers
docker compose logs -f web          # follow one service
docker compose logs --tail 20       # last lines of every service
```

### `docker compose exec` / `run`

`exec` runs a command in the running container of a service. `run` starts a new, one-off container of that service.

```bash
docker compose exec redis redis-cli get hits
docker compose exec web sh
docker compose run --rm --entrypoint sh redis -c 'wget -qO- web:8000'
```

### `docker compose stop` / `start` / `restart`

```bash
docker compose stop redis
docker compose start redis
docker compose restart web
```

### `docker compose config`

Prints the final configuration after variables, `.env` and override files are applied. Run it first whenever Compose does something you did not expect.

```bash
docker compose config
docker compose config --services
```

## Real-world use

- Compose is the standard way to run a local development stack (app + database + cache + queue) with one command, and is common for small production deployments on a single host.
- Keep secrets in `.env` (and add it to `.gitignore` and `.dockerignore`), and commit an `.env.example` instead.
- Give every stateful service a healthcheck and make dependent services wait with `condition: service_healthy`. The app must still retry when a dependency goes away later.
