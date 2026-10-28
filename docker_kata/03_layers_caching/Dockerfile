# Kata: Layers & Build Cache - Brief code, verbose comments
#
# BUILD (from this directory), then compare the two Dockerfiles:
#   docker build -t kata-cache .
#   echo "# change" >> src/main.py
#   docker build -t kata-cache .                     # pip step: CACHED
#   docker build -t kata-cache-bad -f Dockerfile.bad .
#   echo "# change" >> src/main.py
#   docker build -t kata-cache-bad -f Dockerfile.bad .   # pip step re-runs!
#   git checkout src/main.py  (or remove the added lines)
#
# Every instruction creates a layer. Docker reuses a cached layer if the
# instruction AND everything it depends on (previous layers, copied files'
# checksums) is unchanged. The first changed step and EVERY step after it are
# rebuilt. So: order instructions from least to most frequently changing.
#
# Key concepts:
# - Layer cache: invalidation cascades downward
# - Copy dependency manifests first, install, THEN copy source
# - .dockerignore keeps the context small and the cache stable
# - Combine related RUN commands and clean up in the SAME layer
#   (deleting files in a later layer doesn't shrink the image)
# - docker history shows layer sizes

FROM python:3.13-slim

# Python container best practices: no .pyc files, unbuffered stdout for logs
ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

WORKDIR /app

# 1) System packages - changes rarely. One RUN: update + install + clean up,
#    so the apt cache never lands in a layer.
RUN apt-get update \
 && apt-get install -y --no-install-recommends tini \
 && rm -rf /var/lib/apt/lists/*

# 2) Dependency manifest only - changes occasionally
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# 3) Source code - changes all the time, so it comes LAST
COPY src/ ./src/

ENTRYPOINT ["tini", "--"]
CMD ["python", "src/main.py"]

# === EXERCISES ===
# 1. Run both experiments in the header and compare the build output.
# 2. Run `docker history kata-cache`. Which layer is the biggest?
# 3. Split the apt RUN into three separate RUN lines (update / install /
#    rm -rf). Compare image size. Why is it bigger?
# 4. Create notes.txt in this directory, rebuild Dockerfile.bad with and without
#    the .dockerignore entry. When does the cache break?
# 5. Use BuildKit's cache mount instead of --no-cache-dir:
#    RUN --mount=type=cache,target=/root/.cache/pip pip install -r requirements.txt
