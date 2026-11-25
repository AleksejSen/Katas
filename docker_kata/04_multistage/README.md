# Docker Kata 04: Multi-Stage Builds

**Topics:** multiple `FROM` stages, `COPY --from`, `--target`, static linking, `scratch`

The ideas and commands behind this kata are in [LEARN.md](LEARN.md); the general Docker guide is [../LEARN.md](../LEARN.md).

A compiler toolchain is huge (`gcc:14` is over 1 GB), but the program it
produces is tiny. A multi-stage build compiles in one stage and copies only the
result into a small runtime image.

## Files

- `Dockerfile`: three stages: `build` (compile), `test` (check the output), and the final `scratch` stage.
- `main.cpp`: a small C++23 program.

## Task

Run everything from this directory.

1. Read `Dockerfile`.
2. Build and run it:

   ```bash
   docker build -t kata-multistage .
   docker run --rm kata-multistage
   ```

3. Compare the sizes: `docker images | grep -E 'kata-multistage|^gcc'`
4. Stop at a stage: `docker build --target build -t kata-build .`

## Exercises

1. Compare the `docker images` sizes of `gcc:14` and `kata-multistage`.
2. Try `docker run --rm -it kata-multistage sh`. Why does it fail?
   Switch the last stage to `debian:12-slim` and try again.
3. The final stage does not depend on `test`, so BuildKit skips it.
   Run `docker build --target test .` to run it. Break the `grep` pattern
   and watch the build fail.
4. Remove `-static`, keep `FROM scratch` and look at the error at run time.
   Fix it with `debian:12-slim`... which may still fail, because the libstdc++
   in `gcc:14` is newer than the one in Debian 12. This is why static binaries or
   matching base images matter.
5. Build `../../make_kata/04_c_project` the same way: copy the project in the build
   stage, run `make MODE=release` and copy `build/release/app` into the final stage.
