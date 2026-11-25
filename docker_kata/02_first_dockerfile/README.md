# Docker Kata 02: First Dockerfile

**Topics:** `FROM`, `WORKDIR`, `COPY`, `ENV`, `CMD`, exec vs shell form, build and run

The ideas and commands behind this kata are in [LEARN.md](LEARN.md); the general Docker guide is [../LEARN.md](../LEARN.md).

A Dockerfile is a recipe: each instruction produces a layer on top of the
previous one. `docker build` sends the directory (the *build context*) to the
builder, runs the instructions and tags the final image.

## Files

- `Dockerfile`: the recipe, with a comment on every instruction.
- `app.py`: a tiny program that prints its hostname, Python version, user,
  the `GREETING` variable and its arguments.

## Task

Run everything from this directory.

1. Read `Dockerfile`.
2. Build the image: `docker build -t kata-app .`
3. Run it: `docker run --rm kata-app`. The hostname is the container ID.
4. Override the environment: `docker run --rm -e GREETING=hi kata-app`
5. Override the command: `docker run --rm kata-app python -c "print(1 + 1)"`
6. Look at the layers: `docker history kata-app`. Which instructions added
   bytes, and which only changed metadata (0B)?

## Exercises

1. Add `RUN pip install --no-cache-dir rich` and use `rich.print` in `app.py`.
2. Change `CMD` to `ENTRYPOINT ["python", "app.py"]`. Now what does
   `docker run --rm kata-app one two` do? (The arguments are *appended*, see kata 07.)
3. Add `LABEL org.opencontainers.image.authors="you"` and find it with
   `docker inspect`.
4. Switch the base to `python:3.13-alpine`. Compare the sizes with `docker images`.
5. Put `ARG PY=3.13` before `FROM`, use `FROM python:${PY}-slim` and build with
   `--build-arg PY=3.12`.
