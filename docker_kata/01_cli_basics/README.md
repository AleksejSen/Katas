# Docker Kata 01: CLI Basics

**Topics:** images vs containers, run, ps, logs, exec, stop/rm, inspect, cleanup

The ideas and commands behind this kata are in [LEARN.md](LEARN.md); the general Docker guide is [../LEARN.md](../LEARN.md).

An **image** is a read-only template (a filesystem snapshot + metadata such as the
default command). A **container** is a running (or stopped) instance of an image
with its own writable layer, process tree, network and hostname. One image, many
containers — like a class and its objects.

```
docker pull alpine:3.22          # download an image (name:tag; default tag is "latest")
docker images                    # list local images
docker run alpine:3.22 echo hi   # create + start a container, run a command, exit
docker ps                        # running containers
docker ps -a                     # ...including stopped ones
```

Key `docker run` flags:

| Flag | Meaning |
|---|---|
| `--rm` | delete the container when it exits |
| `-it` | interactive + TTY (for shells) |
| `-d` | detached (background) |
| `--name web` | give it a name instead of a random one |
| `-p 8080:80` | publish host port 8080 → container port 80 |
| `-e KEY=value` | environment variable |
| `-v host_path:/path` | mount a directory or volume (kata 05) |

---

## Exercise 1: Hello container

**Problem:** Run `alpine:3.22` and print the contents of `/etc/os-release`. Make sure
the container is removed afterwards. Then show it doesn't appear in `docker ps -a`.

```bash
# Write your solution here
```

---

## Exercise 2: Interactive shell

**Problem:** Start an interactive `sh` shell in `alpine:3.22`. Create a file
`/hello.txt`, exit, and start a *new* container. Is the file there? Why not?

```bash
# Write your solution here
```

---

## Exercise 3: Background service

**Problem:** Run `nginx:alpine` detached, named `web`, publishing it on host port
8080. Fetch the page with `curl localhost:8080`, then view the container's logs.

```bash
# Write your solution here
```

---

## Exercise 4: Exec into a running container

**Problem:** While `web` is running, open a shell inside it and list
`/usr/share/nginx/html`. Then, without a shell, replace `index.html` with your own
text using a single `docker exec` command and verify with curl.

```bash
# Write your solution here
```

---

## Exercise 5: Inspect

**Problem:** Use `docker inspect` with `--format` to print (a) the IP address of
`web`, (b) its published ports, (c) the image's default command (`Cmd`).

```bash
# Write your solution here
```

---

## Exercise 6: Container lifecycle

**Problem:** Stop `web`, show it in `docker ps -a`, start it again, check that your
modified `index.html` survived (it lives in the container's writable layer), then
remove the container. What happens to the change now?

```bash
# Write your solution here
```

---

## Exercise 7: Resource usage and cleanup

**Problem:** Show live CPU/memory usage of running containers (one snapshot, not
streaming). Then show how much disk Docker uses and remove all stopped containers
and dangling images.

```bash
# Write your solution here
```

---

<details>
<summary>Click to reveal solutions</summary>

### Exercise 1
```bash
docker run --rm alpine:3.22 cat /etc/os-release
docker ps -a            # not listed thanks to --rm
```

### Exercise 2
```bash
docker run -it --rm alpine:3.22 sh
# / # echo hi > /hello.txt && exit
docker run --rm alpine:3.22 ls /hello.txt   # No such file
```
Each `docker run` creates a **new** container from the unchanged image. Changes live
only in that container's writable layer.

### Exercise 3
```bash
docker run -d --name web -p 8080:80 nginx:alpine
curl -s localhost:8080 | head -5
docker logs web          # add -f to follow, --tail 20 for the last lines
```

### Exercise 4
```bash
docker exec -it web sh          # then: ls /usr/share/nginx/html ; exit
docker exec web sh -c 'echo "Hello from the kata" > /usr/share/nginx/html/index.html'
curl -s localhost:8080
```

### Exercise 5
```bash
docker inspect --format '{{.NetworkSettings.IPAddress}}' web
docker inspect --format '{{json .NetworkSettings.Ports}}' web
docker image inspect --format '{{json .Config.Cmd}}' nginx:alpine
docker port web                 # shortcut for published ports
```

### Exercise 6
```bash
docker stop web                 # SIGTERM, then SIGKILL after 10 s
docker ps -a --filter name=web
docker start web
curl -s localhost:8080          # still your text
docker rm -f web                # -f stops it first
```
After `rm`, the writable layer is gone; a new container shows the default page.
Persistent data belongs in volumes (kata 05).

### Exercise 7
```bash
docker stats --no-stream
docker system df
docker container prune -f
docker image prune -f           # -a would remove ALL unused images
```

</details>
