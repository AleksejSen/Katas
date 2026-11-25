# Kata: Layers & Build Cache - Brief code, verbose comments
#
# Task, run steps and exercises: README.md. Concepts: LEARN.md.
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
