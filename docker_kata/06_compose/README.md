# Docker Kata 06: Docker Compose

**Topics:** services, `build` vs `image`, environment and `.env`, named volumes, healthchecks, `depends_on` conditions, restart policies, scaling

The ideas and commands behind this kata are in [LEARN.md](LEARN.md); the general Docker guide is [../LEARN.md](../LEARN.md).

Compose describes a multi-container app in one file: services (containers),
networks and volumes. All services share a default network where each service
name is a DNS hostname. That is how `web` reaches `redis`.

## Files

- `compose.yaml`: two services, `web` and `redis`, with comments on every setting.
- `web/Dockerfile`, `web/app.py`: a visit counter that stores hits in Redis.

## Task

Run everything from this directory.

1. Read `compose.yaml`.
2. Build and start everything: `docker compose up -d --build`
3. Run `curl localhost:8000` a few times. The visit number goes up.
4. Check status and health: `docker compose ps`. Both services should show `(healthy)`.
5. Follow the logs of one service: `docker compose logs -f web` (Ctrl+C to stop).
6. Read the counter straight from Redis: `docker compose exec redis redis-cli get hits`
7. Stop and remove the containers and network: `docker compose down`.
   `docker compose down -v` also removes the named volume, and the data with it.

## Exercises

1. Hit the app 3 times, run `docker compose down`, then `up -d`. Is the count
   kept? Now try `down -v`.
2. Create a `.env` file with `GREETING=Hej` and `WEB_PORT=8080` and run `up -d` again.
   Check the effective config with `docker compose config`.
3. Remove the `ports` mapping from `web` and scale it: `up -d --scale web=3`.
   From inside the network, curl `web` repeatedly and watch the hostname change:
   `docker compose run --rm --entrypoint sh redis -c 'for i in 1 2 3; do wget -qO- web:8000; done'`
4. Stop Redis (`docker compose stop redis`) and curl the app. What happens?
   `docker compose ps` still shows `web` as healthy. Why? Make `/health` in
   `web/app.py` check Redis too, rebuild and repeat.
5. Add a `compose.override.yaml` that bind-mounts `./web/app.py` into the `web`
   container for live development (Compose merges it automatically).
