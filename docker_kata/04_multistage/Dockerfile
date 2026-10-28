# Kata: Multi-Stage Builds - Brief code, verbose comments
#
# BUILD & RUN (from this directory):
#   docker build -t kata-multistage .
#   docker run --rm kata-multistage
#   docker images | grep -E 'kata-multistage|^gcc'      # compare sizes
#   docker build --target build -t kata-build .         # stop at a stage
#
# A compiler toolchain is huge (gcc:14 is >1 GB) but the program it produces
# is tiny. Multi-stage builds use one stage to compile and copy ONLY the
# result into a small runtime image. Nothing from earlier stages ends up in
# the final image unless you COPY --from it.
#
# Key concepts:
# - Multiple FROM lines, each starts a new stage; `AS name` labels it
# - COPY --from=<stage> copies artifacts between stages
# - Final image = last stage (or --target to pick one)
# - Static linking or a matching runtime base (same libstdc++/glibc)
# - Same idea for Python: build wheels in one stage, install in a slim stage

# === Stage 1: build ===
FROM gcc:14 AS build
WORKDIR /src
COPY main.cpp .
# -static: no shared library dependencies -> runs on almost any base image
RUN g++ -std=c++23 -O2 -static -o hello main.cpp

# === Stage 2: test (optional; runs during build, fails the build on error) ===
FROM build AS test
RUN ./hello | grep -q "squares = 1 4 9 16 25"

# === Stage 3: runtime ===
# A static binary needs no libc at all, so the empty "scratch" image works.
# Use debian:12-slim instead if you need a shell for debugging.
FROM scratch
COPY --from=build /src/hello /hello
ENTRYPOINT ["/hello"]

# === EXERCISES ===
# 1. Compare `docker images` sizes of gcc:14 and kata-multistage.
# 2. Try `docker run --rm -it kata-multistage sh`. Why does it fail?
#    Switch the last stage to debian:12-slim and retry.
# 3. The final stage doesn't depend on `test`, so BuildKit skips it!
#    Run `docker build --target test .` to execute it. Break the grep pattern
#    and watch the build fail.
# 4. Remove -static, keep FROM scratch, and see the error at run time.
#    Fix it by using debian:12-slim... which may still fail: gcc:14's
#    libstdc++ is newer than Debian 12's. That's why static/matching bases matter.
# 5. Build ../../make_kata/project the same way: copy the project in the build
#    stage, run `make MODE=release`, copy build/release/app into the final stage.
