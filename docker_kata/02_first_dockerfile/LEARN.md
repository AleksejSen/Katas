# Learn: First Dockerfile

The ideas and commands behind this kata. The task itself is in [README.md](README.md); the general Docker guide is [../LEARN.md](../LEARN.md).

## Concepts

- **Dockerfile:** a text file with instructions, run top to bottom. Most instructions create a new layer (`RUN`, `COPY`, `ADD`) or only change metadata (`ENV`, `CMD`, `WORKDIR`, `LABEL`, shown as `0B` in `docker history`).
- **Build context:** the directory you pass to `docker build` (the `.` at the end). Only files in it can be copied into the image. `.dockerignore` excludes files from it (kata 03).
- **`FROM`:** the base image every following layer is built on. Pin a tag (`python:3.13-slim`), never rely on `latest`, so the build gives the same result next month.
- **`WORKDIR`:** sets the current directory for the following instructions and for the running container, and creates it if needed. Prefer it over `RUN cd ...`, which only lasts for that one `RUN`.
- **`COPY src dst`:** copies files from the build context into the image. A relative `dst` is relative to `WORKDIR`.
- **`ENV`:** environment variables, visible to later build steps *and* to the running container. `docker run -e` overrides them.
- **`CMD`:** the default command. Anything after the image name in `docker run` replaces it completely.
- **Exec form vs shell form:** `CMD ["python", "app.py"]` (exec form, JSON array) runs Python directly as PID 1. `CMD python app.py` (shell form) runs `/bin/sh -c "python app.py"`, so `sh` is PID 1 and may not pass SIGTERM on to Python. Use exec form for the main process (kata 07 shows why).
- **Image size:** `python:3.13-slim` is Debian with only the basics (about 120 MB unpacked). The full `python:3.13` image is about 1 GB, and `-alpine` is smaller still but uses musl libc, which some Python wheels do not support.

## Commands

### `docker build`

Builds an image from a Dockerfile in the given context and tags it with `-t name[:tag]`.

```bash
docker build -t kata-app .                        # Dockerfile in the context root
docker build -t kata-app:1.0 -f other.Dockerfile .
docker build --progress=plain -t kata-app .       # print every step in full
docker build --no-cache -t kata-app .             # ignore the layer cache
```

### `docker run` with overrides

```bash
docker run --rm kata-app                          # default CMD
docker run --rm -e GREETING=hi kata-app           # override ENV
docker run --rm kata-app python -c "print(1+1)"   # replace CMD
docker run --rm -it kata-app bash                 # look around inside the image
```

### `docker history`

Lists the layers of an image, newest first, with the instruction that made each one and its size.

```bash
docker history kata-app
docker history --no-trunc kata-app                # full instructions
```

Real output from this kata (shortened). The top four lines are this kata's
Dockerfile, the rest come from `python:3.13-slim`:

```
IMAGE          CREATED BY                                      SIZE
a4f17610c26e   CMD ["python" "app.py"]                         0B
<missing>      ENV GREETING=hello from the image               0B
<missing>      COPY app.py . # buildkit                        387B
<missing>      WORKDIR /app                                    0B
<missing>      CMD ["python3"]                                 0B
...
```

### `docker images`

Lists local images with their size.

```bash
docker images
docker images kata-app
docker image rm kata-app
```

## Real-world use

- Start every Dockerfile from a pinned, official, slim base image. Upgrade the tag on purpose, not by accident.
- Keep the main process in exec form so `docker stop` and orchestrators can shut it down cleanly.
- Use `docker run --rm -it <image> sh` (or `bash`) to check what really ended up in an image before you debug anything else.
