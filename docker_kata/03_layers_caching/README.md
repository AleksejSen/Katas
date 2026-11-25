# Docker Kata 03: Layers & Build Cache

**Topics:** layer cache, instruction order, `.dockerignore`, apt cleanup in one layer, `docker history`

The ideas and commands behind this kata are in [LEARN.md](LEARN.md); the general Docker guide is [../LEARN.md](../LEARN.md).

Every instruction creates a layer. Docker reuses a cached layer if the
instruction and everything it depends on are unchanged. The first changed step
and **every step after it** are rebuilt.

## Files

- `Dockerfile`: the good version. Dependencies are installed before the source is copied.
- `Dockerfile.bad`: the anti-pattern. `COPY . .` comes before `pip install`.
- `.dockerignore`: files that never go into the build context.
- `requirements.txt`, `src/main.py`: a small app with one dependency.

## Task

Run everything from this directory.

1. Build the good version: `docker build -t kata-cache .`
2. Change the source and build again. The `pip install` step should say `CACHED`:

   ```bash
   echo "# change" >> src/main.py
   docker build -t kata-cache .
   ```

3. Do the same with the bad version. This time `pip install` runs again:

   ```bash
   docker build -t kata-cache-bad -f Dockerfile.bad .
   echo "# change" >> src/main.py
   docker build -t kata-cache-bad -f Dockerfile.bad .
   ```

4. Undo the changes: `git checkout src/main.py`

Tip: `docker build --progress=plain ...` prints every step, including `CACHED`.

## Exercises

1. Run both experiments above and compare the build output.
2. Run `docker history kata-cache`. Which layer is the biggest?
3. Split the apt `RUN` into three separate `RUN` lines (update / install /
   `rm -rf`). Compare the image size. Why is it bigger?
4. Create `notes.txt` in this directory and rebuild `Dockerfile.bad` with and
   without the `.dockerignore` entry. When does the cache break?
5. Use BuildKit's cache mount instead of `--no-cache-dir`:
   `RUN --mount=type=cache,target=/root/.cache/pip pip install -r requirements.txt`
