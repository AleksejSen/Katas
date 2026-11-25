# Docker Kata Exercises

Hands-on Docker katas, from the CLI to Compose and production-ready Dockerfiles.
Every kata is a folder, like `../git-katas`:

- `README.md`: the task. What to run, step by step, and **Exercises** at the end.
- `LEARN.md`: the concepts and commands the kata practises, and how they are
  used in real projects.
- The files to work on. In `02`, `03`, `04`, `06` and `07` that is a Dockerfile or
  `compose.yaml` with short code and detailed comments, like `../cpp_kata`.
  `01` and `05` are pure CLI katas with hidden solutions at the bottom of the
  README, like `../bash_kata`.

New to Docker, or confused by an output? Read [LEARN.md](LEARN.md): the model
behind images, containers and layers, how to read `docker ps`, `docker history`,
build and Compose output, a debugging checklist and a cheat sheet. Each section
links the katas that practise it.

Requires Docker with BuildKit and the Compose plugin (`docker compose version`).
Run every command from the kata's own directory.

## Kata List

1. [**01_cli_basics/**](01_cli_basics/README.md) - Images vs containers, `run` flags, `ps`, `logs`, `exec`, `inspect`, lifecycle, cleanup
2. [**02_first_dockerfile/**](02_first_dockerfile/README.md) - `FROM`, `WORKDIR`, `COPY`, `ENV`, `CMD`, exec vs shell form, build and run
3. [**03_layers_caching/**](03_layers_caching/README.md) - Layer cache, instruction ordering, `.dockerignore`, single-layer apt cleanup (with a deliberately bad `Dockerfile.bad` to compare)
4. [**04_multistage/**](04_multistage/README.md) - Compile C++23 in `gcc:14`, ship a static binary in `scratch` (~2.6 MB), test stage, `--target`
5. [**05_volumes_networks/**](05_volumes_networks/README.md) - Bind mounts, named volumes, file ownership, user-defined networks and DNS, safe port publishing
6. [**06_compose/**](06_compose/README.md) - Python web app + Redis: services, build vs image, env vars and `.env`, volumes, healthchecks, `depends_on` conditions, scaling
7. [**07_best_practices/**](07_best_practices/README.md) - `ARG` vs `ENV`, labels, non-root user, `ENTRYPOINT` + `CMD`, `exec` and PID 1 signal handling, `HEALTHCHECK`, secrets

## Related

- `../make_kata/07_practical/Makefile` has `docker-build` / `docker-run` targets that use kata 02.
- `06_compose/web/app.py` speaks the Redis protocol over a raw socket. Compare it with
  `../python_kata/katas/kata_sockets.py`.

## Cleanup

```bash
docker compose -f 06_compose/compose.yaml down -v
docker rm -f web writer best 2>/dev/null
docker image rm kata-app kata-cache kata-cache-bad kata-multistage kata-best 2>/dev/null
docker system prune          # stopped containers, unused networks, dangling images
```
