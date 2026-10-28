# Kata: Dockerfile Best Practices - Brief code, verbose comments
#
# BUILD & RUN (from this directory):
#   docker build -t kata-best --build-arg APP_VERSION=1.2.3 .
#   docker run -d --name best -p 127.0.0.1:8002:8000 kata-best
#   curl localhost:8002                      # shows uid != 0
#   docker ps                                # STATUS shows (healthy) after ~5 s
#   time docker stop best                    # fast: SIGTERM handled
#   docker logs best                         # "received SIGTERM ... bye"
#   docker rm best
#   docker run --rm -it kata-best shell      # entrypoint sub-command
#
# Key concepts:
# - ARG (build time only) vs ENV (build + run time)
# - Pin base image versions; add OCI labels
# - Run as a non-root user (USER)
# - ENTRYPOINT + CMD: entrypoint is the fixed program, CMD the default args
# - Exec form + `exec` in scripts so the app is PID 1 and gets signals
# - HEALTHCHECK so Docker/Compose/orchestrators know if the app works
# - COPY --chown / --chmod instead of extra RUN chown layers
# - Never bake secrets into images (they stay in layer history);
#   use runtime env vars, mounted files or `RUN --mount=type=secret`

# ARG before FROM can parameterize the base image
ARG PYTHON_VERSION=3.13
FROM python:${PYTHON_VERSION}-slim

# ARGs declared before FROM must be redeclared to be used after it
ARG APP_VERSION=dev

LABEL org.opencontainers.image.title="kata-best" \
      org.opencontainers.image.version="${APP_VERSION}"

# ARG -> ENV: make a build-time value visible at run time
ENV APP_VERSION=${APP_VERSION} \
    APP_ENV=production \
    PORT=8000 \
    PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1

# Create an unprivileged system user with a fixed UID (predictable file ownership)
RUN groupadd --system --gid 10001 app \
 && useradd --system --uid 10001 --gid app --no-create-home app

WORKDIR /app
COPY --chmod=755 entrypoint.sh /usr/local/bin/entrypoint.sh
COPY --chown=app:app server.py .

# Everything from here on (and the container itself) runs as this user
USER app

# Documentation only: ports are actually published with -p
EXPOSE 8000

HEALTHCHECK --interval=5s --timeout=3s --start-period=2s --retries=3 \
  CMD ["python", "-c", "import os, urllib.request; urllib.request.urlopen(f'http://localhost:{os.environ[\"PORT\"]}/')"]

# `docker run kata-best`          -> entrypoint.sh python server.py
# `docker run kata-best python -V` -> entrypoint.sh python -V   (CMD replaced)
# `--entrypoint sh` overrides the ENTRYPOINT itself
ENTRYPOINT ["entrypoint.sh"]
CMD ["python", "server.py"]

# === EXERCISES ===
# 1. Remove `exec` from entrypoint.sh, rebuild, and `time docker stop best`.
#    Why does it now take ~10 s? (Then restore exec.)
# 2. Change CMD to shell form: CMD python server.py. Check `docker exec best ps`
#    (install procps or use `cat /proc/1/cmdline`) - who is PID 1 now?
# 3. Remove `USER app`. What does curl report? Why does running as root matter
#    if the container is compromised?
# 4. Add `ENV API_KEY=secret123`, build, and find it with `docker history
#    --no-trunc kata-best` and `docker inspect`. Remove it again and pass it
#    with `docker run -e API_KEY=...` instead.
# 5. Scan the image for vulnerabilities if you have a scanner:
#    `docker scout cves kata-best` or `trivy image kata-best`.
# 6. Run with a read-only root filesystem and no capabilities:
#    docker run --rm -p 127.0.0.1:8002:8000 --read-only --cap-drop ALL kata-best
