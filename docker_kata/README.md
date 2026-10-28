# Docker Kata Exercises

Hands-on Docker katas, from the CLI to Compose and production-ready Dockerfiles.
Two formats are used:

- **Markdown katas** (`01`, `05`): exercises with an empty solution block and hidden
  solutions at the bottom, like `../bash_kata`.
- **Annotated build katas** (`02`, `03`, `04`, `06`, `07`): a Dockerfile or
  compose.yaml with brief code and verbose comments, like `../cpp_kata`. The header
  tells you what to run; the **EXERCISES** at the bottom tell you what to change.

Requires Docker with BuildKit and the Compose plugin (`docker compose version`).
Run every command from the kata's own directory.

## Kata List

1. **01_cli_basics.md** - Images vs containers, `run` flags, `ps`, `logs`, `exec`, `inspect`, lifecycle, cleanup
2. **02_first_dockerfile/** - `FROM`, `WORKDIR`, `COPY`, `ENV`, `CMD`, exec vs shell form, build and run
3. **03_layers_caching/** - Layer cache, instruction ordering, `.dockerignore`, single-layer apt cleanup (with a deliberately bad `Dockerfile.bad` to compare)
4. **04_multistage/** - Compile C++23 in `gcc:14`, ship a static binary in `scratch` (~2.6 MB), test stage, `--target`
5. **05_volumes_networks/** - Bind mounts, named volumes, file ownership, user-defined networks and DNS, safe port publishing
6. **06_compose/** - Python web app + Redis: services, build vs image, env vars and `.env`, volumes, healthchecks, `depends_on` conditions, scaling
7. **07_best_practices/** - `ARG` vs `ENV`, labels, non-root user, `ENTRYPOINT` + `CMD`, `exec` and PID 1 signal handling, `HEALTHCHECK`, secrets

## Related

- `../make_kata/04_practical.mk` has `docker-build` / `docker-run` targets that use kata 02.
- `06_compose/web/app.py` speaks the Redis protocol over a raw socket. Compare it with
  `../python_kata/katas/kata_sockets.py`.

## Cleanup

```bash
docker compose -f 06_compose/compose.yaml down -v
docker rm -f web writer best 2>/dev/null
docker image rm kata-app kata-cache kata-cache-bad kata-multistage kata-best 2>/dev/null
docker system prune          # stopped containers, unused networks, dangling images
```
