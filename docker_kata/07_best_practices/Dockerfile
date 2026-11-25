# Kata: Dockerfile Best Practices - Brief code, verbose comments
#
# Task, run steps and exercises: README.md. Concepts: LEARN.md.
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
