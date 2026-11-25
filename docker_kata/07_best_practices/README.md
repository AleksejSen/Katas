# Docker Kata 07: Dockerfile Best Practices

**Topics:** `ARG` vs `ENV`, labels, non-root user, `ENTRYPOINT` + `CMD`, `exec` and PID 1 signal handling, `HEALTHCHECK`, secrets

The ideas and commands behind this kata are in [LEARN.md](LEARN.md); the general Docker guide is [../LEARN.md](../LEARN.md).

A Dockerfile that works is not yet one you want in production. This kata runs a
small HTTP server as a non-root user, behind an entrypoint script, with a
healthcheck and a clean shutdown on `docker stop`.

## Files

- `Dockerfile`: the production-style recipe, with a comment on every instruction.
- `entrypoint.sh`: a wrapper that does setup and then `exec`s the real command.
- `server.py`: an HTTP server that shuts down cleanly on SIGTERM.
- `.dockerignore`: keeps `.git`, caches and `.env` out of the image.

## Task

Run everything from this directory.

1. Read `Dockerfile` and `entrypoint.sh`.
2. Build with a build argument and start the container:

   ```bash
   docker build -t kata-best --build-arg APP_VERSION=1.2.3 .
   docker run -d --name best -p 127.0.0.1:8002:8000 kata-best
   ```

3. `curl localhost:8002` shows a uid that is not 0, and the version.
4. `docker ps`: after about 5 s the STATUS shows `(healthy)`.
5. `time docker stop best` is fast because the server handles SIGTERM.
6. `docker logs best` shows `received SIGTERM ... bye`. Then `docker rm best`.
7. Use the entrypoint sub-command: `docker run --rm -it kata-best shell`

## Exercises

1. Remove `exec` from `entrypoint.sh`, rebuild and run `time docker stop best`.
   Why does it now take about 10 s? (Then put `exec` back.)
2. Change `CMD` to shell form: `CMD python server.py`. Check
   `docker exec best cat /proc/1/cmdline`. Who is PID 1 now?
3. Remove `USER app`. What does curl report? Why does running as root matter
   if the container is compromised?
4. Add `ENV API_KEY=secret123`, build, and find the key with
   `docker history --no-trunc kata-best` and `docker inspect`. Remove it again
   and pass it with `docker run -e API_KEY=...` instead.
5. Scan the image for vulnerabilities if you have a scanner:
   `docker scout cves kata-best` or `trivy image kata-best`.
6. Run with a read-only root filesystem and no capabilities:
   `docker run --rm -p 127.0.0.1:8002:8000 --read-only --cap-drop ALL kata-best`
