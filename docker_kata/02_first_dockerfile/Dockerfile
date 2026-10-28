# Kata: First Dockerfile - Brief code, verbose comments
#
# BUILD & RUN (from this directory):
#   docker build -t kata-app .
#   docker run --rm kata-app
#   docker run --rm -e GREETING=hi kata-app             # override env
#   docker run --rm kata-app python -c "print(1 + 1)"   # override CMD
#   docker history kata-app                             # see the layers
#
# A Dockerfile is a recipe: each instruction produces a layer on top of the
# previous one. `docker build` sends the directory (the "build context") to
# the builder, runs the instructions, and tags the final image.
#
# Key concepts:
# - FROM: the base image (always pin a tag - never rely on "latest")
# - WORKDIR: set (and create) the working directory
# - COPY: copy files from the build context into the image
# - ENV: environment variables baked into the image
# - CMD: default command, replaced by anything after the image name in `docker run`
# - Exec form ["python", "app.py"] vs shell form `python app.py`

# Official slim Python image (Debian-based, ~50 MB compressed)
FROM python:3.13-slim

# All following relative paths are inside /app
WORKDIR /app

# Copy app.py from the build context to /app/app.py
COPY app.py .

# Available at build time (later RUN steps) and at run time
ENV GREETING="hello from the image"

# Exec form: runs python directly as PID 1 (no /bin/sh wrapper), so it
# receives signals like SIGTERM from `docker stop`.
CMD ["python", "app.py"]

# === EXERCISES ===
# 1. Add `RUN pip install --no-cache-dir rich` and use rich.print in app.py.
# 2. Change CMD to ENTRYPOINT ["python", "app.py"]. Now what does
#    `docker run --rm kata-app one two` do? (args are APPENDED, see kata 07)
# 3. Add `LABEL org.opencontainers.image.authors="you"` and find it with
#    docker inspect.
# 4. Switch the base to python:3.13-alpine. Compare sizes with `docker images`.
# 5. Use `ARG PY=3.13` before FROM and `FROM python:${PY}-slim`; build with
#    --build-arg PY=3.12.
