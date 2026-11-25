# Learn: Multi-Stage Builds

The ideas and commands behind this kata. The task itself is in [README.md](README.md); the general Docker guide is [../LEARN.md](../LEARN.md).

## Concepts

- **Stages:** every `FROM` starts a new stage with a fresh filesystem. `FROM gcc:14 AS build` names the stage so later stages can refer to it.
- **`COPY --from=<stage>`:** copies files from an earlier stage (or from any image, `COPY --from=nginx:alpine ...`). Nothing else from that stage ends up in the final image: no compiler, no source code, no build cache.
- **The final image is the last stage:** unless you choose another with `--target`. Use this to get a debug or test image from the same Dockerfile.
- **BuildKit skips unused stages:** it only builds the stages the target needs. The `test` stage here is not needed by the final stage, so a normal build skips it. Run it with `--target test`, or make the final stage depend on it (for example `COPY --from=test ...`).
- **`scratch`:** an empty image, no shell, no libc, no files. It only works for programs with no dynamic dependencies, such as static C/C++/Go/Rust binaries.
- **Static vs dynamic linking:** a dynamically linked binary needs the shared libraries (`libc.so`, `libstdc++.so`) at run time, in the same or a newer version than at build time. `-static` puts everything into the binary. Without it, the runtime image must provide matching libraries, which is why `gcc:14` → `debian:12-slim` can fail: gcc 14's libstdc++ is newer than Debian 12's.
- **Smaller images are safer and faster:** fewer packages means fewer vulnerabilities to patch, faster pulls and faster start. A 2.6 MB `scratch` image has no shell for an attacker to use, but also none for you to debug with.
- **The same idea in other languages:** Python: build wheels in a full image, install them in a slim one. Node: `npm ci && npm run build` in one stage, copy `dist/` into `nginx` or a slim Node image. Go: `CGO_ENABLED=0 go build`, copy into `scratch` or `distroless`.

## Commands

### `docker build --target`

Builds up to the named stage and tags that stage as the image.

```bash
docker build -t kata-multistage .                   # last stage
docker build --target build -t kata-build .         # stop after the build stage
docker build --target test .                        # run the tests, keep no image tag
```

### `docker images` / `docker image ls`

Compare the size of the builder and the result.

```bash
docker images | grep -E 'kata-multistage|^gcc'
```

### `docker run --entrypoint`

A `scratch` image has no shell, so `docker run -it image sh` fails. To look inside the build stage instead:

```bash
docker run --rm -it kata-build bash
docker run --rm -it --entrypoint ls kata-build -l /src
```

### `ldd`

Shows which shared libraries a binary needs. A static binary prints `not a dynamic executable`.

```bash
docker run --rm kata-build ldd /src/hello
```

## Real-world use

- Most production Dockerfiles for compiled languages and front-end apps are multi-stage: a fat build stage and a slim runtime stage.
- Use a `test` stage to run unit tests during the build, so CI fails before an image is pushed.
- Choose the runtime base on purpose: `scratch` or `distroless` for the smallest attack surface, `*-slim` when you need a shell and package manager for debugging.
