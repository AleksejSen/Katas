# Learn: Layers & Build Cache

The ideas and commands behind this kata. The task itself is in [README.md](README.md); the general Docker guide is [../LEARN.md](../LEARN.md).

## Concepts

- **Layers:** an image is a stack of read-only layers. Each `RUN`, `COPY` and `ADD` adds one layer with the files it changed. Layers are shared between images, so ten images built on `python:3.13-slim` store the base only once.
- **Build cache:** before running a step, the builder checks whether it has already built this exact step on top of this exact parent layer. For `RUN` it compares the command text. For `COPY` and `ADD` it also compares checksums of the copied files. On a match it reuses the layer and prints `CACHED`.
- **Invalidation cascades down:** once one step misses the cache, every step after it is rebuilt, even if those steps did not change. In `Dockerfile.bad`, `COPY . .` changes with every source edit, so the slow `pip install` after it runs every time.
- **Order from stable to volatile:** system packages (rarely change), then the dependency manifest + install (sometimes), then the source code (all the time). Copy `requirements.txt` (or `package.json`, `go.mod`, ...) alone first, install, and copy the rest last.
- **Deleting in a later layer does not shrink the image:** a layer only adds a "whiteout" marker for deleted files, the bytes stay in the earlier layer. So `apt-get update && apt-get install ... && rm -rf /var/lib/apt/lists/*` must be one `RUN`.
- **`.dockerignore`:** works like `.gitignore` for the build context. It makes the context upload faster, keeps `COPY . .` from busting the cache when unrelated files change, and keeps secrets (`.env`, `.git`) out of the image.
- **`RUN` commands are cached by text, not by result:** `RUN apt-get update` stays cached for months, even though the package lists online change. Combining it with `install` in one `RUN` makes sure the two always run together.
- **BuildKit cache mounts:** `RUN --mount=type=cache,target=/root/.cache/pip ...` keeps the pip download cache between builds without putting it in a layer.

## Commands

### `docker build --progress=plain`

Prints every step in full, including `CACHED` for steps that were reused. Real output after changing `src/main.py` (shortened):

```
#6 [3/6] RUN apt-get update  && apt-get install -y --no-install-recommends tini ...
#6 CACHED
#7 [4/6] COPY requirements.txt .
#7 CACHED
#8 [5/6] RUN pip install --no-cache-dir -r requirements.txt
#8 CACHED
```

```bash
docker build --progress=plain -t kata-cache .
docker build --no-cache -t kata-cache .           # rebuild everything
```

### `docker build -f`

Uses a Dockerfile with another name or in another place. The context is still the last argument.

```bash
docker build -t kata-cache-bad -f Dockerfile.bad .
```

### `docker history`

Shows the size of each layer, so you can find the big ones.

```bash
docker history kata-cache
docker history --format '{{.Size}}\t{{.CreatedBy}}' kata-cache
```

### `docker builder prune`

The build cache lives outside the images and can grow large. `docker system df` shows its size.

```bash
docker system df
docker builder prune            # remove unused build cache
```

## Real-world use

- In CI, a good layer order turns a 3-minute build into a 10-second one, because dependency layers are reused across commits.
- Always clean package manager caches in the same `RUN` that created them (`rm -rf /var/lib/apt/lists/*`, `pip install --no-cache-dir`, `apk add --no-cache`).
- Add a `.dockerignore` to every project that has a Dockerfile. At least `.git`, `.env`, build output and virtualenvs or `node_modules`.
