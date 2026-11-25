# Kata: First Dockerfile - Brief code, verbose comments
#
# Task, run steps and exercises: README.md. Concepts: LEARN.md.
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
