# Learn: CLI Basics

The ideas and commands behind this kata. The task itself is in [README.md](README.md); the general Docker guide is [../LEARN.md](../LEARN.md).

## Concepts

- **Image vs container:** an *image* is a read-only template: a stack of filesystem layers plus metadata such as the default command, environment and working directory. A *container* is one instance of an image, with its own writable layer, process tree, network interface and hostname. One image can run as many containers, like a class and its objects.
- **Image names:** `registry/repository:tag`, for example `docker.io/library/nginx:alpine`. Without a registry Docker uses Docker Hub, and without a tag it uses `latest`. `latest` is only a name, not "the newest", so pin a tag such as `alpine:3.22`.
- **The writable layer:** everything a container writes (outside volumes) goes into its own writable layer. It survives `docker stop` / `docker start`, but `docker rm` deletes it. A new `docker run` always starts from the unchanged image, which is why `/hello.txt` was gone in exercise 2.
- **Lifecycle:** `created → running → exited → removed`. `docker run` = `create` + `start`. A container runs exactly as long as its main process (PID 1). When that process exits, the container stops, and the exit code is kept (`Exited (0)`, `Exited (137)`).
- **Stop vs kill:** `docker stop` sends SIGTERM, waits 10 s, then sends SIGKILL. `docker kill` sends SIGKILL at once. Exit code 137 = 128 + 9 (SIGKILL), 143 = 128 + 15 (SIGTERM).
- **Foreground, detached, interactive:** without flags `docker run` attaches your terminal to the container's output. `-d` runs it in the background. `-it` gives an interactive terminal, needed for shells.
- **Logs are stdout/stderr:** Docker captures what the main process writes to stdout and stderr. That is all `docker logs` shows, so apps in containers should log to stdout, not to files.

## Commands

### `docker run`

Creates a container from an image and starts it. Everything after the image name replaces the image's default command.

```bash
docker run --rm alpine:3.22 cat /etc/os-release       # run once, remove afterwards
docker run -it --rm alpine:3.22 sh                    # interactive shell
docker run -d --name web -p 8080:80 nginx:alpine      # background service with a name and a port
docker run --rm -e GREETING=hi alpine:3.22 env        # set an environment variable
```

### `docker ps`

Lists running containers. `-a` also lists stopped ones, with their exit code. `-q` prints only IDs, useful in scripts.

```bash
docker ps
docker ps -a --filter name=web
docker rm -f $(docker ps -aq --filter name=web)
```

### `docker logs`

Shows what the container wrote to stdout and stderr, also after it has stopped.

```bash
docker logs web
docker logs -f --tail 20 web     # follow, starting with the last 20 lines
docker logs --since 5m web
```

### `docker exec`

Runs an extra process inside a *running* container. The container's main process is not affected.

```bash
docker exec -it web sh                                  # a shell inside
docker exec web ls /usr/share/nginx/html                # one command
docker exec web sh -c 'echo hi > /tmp/x'                # redirection needs sh -c
```

### `docker inspect`

Prints the full configuration and state as JSON. `--format` picks fields with Go templates. `docker image inspect` does the same for images.

```bash
docker inspect --format '{{.State.Status}} exit={{.State.ExitCode}}' web
docker inspect --format '{{.NetworkSettings.IPAddress}}' web
docker image inspect --format '{{json .Config.Cmd}}' nginx:alpine
docker port web                                         # published ports only
```

### `docker stop`, `docker start`, `docker rm`

```bash
docker stop web        # SIGTERM, then SIGKILL after 10 s (-t to change)
docker start web       # start the same container again, writable layer intact
docker rm web          # delete a stopped container
docker rm -f web       # stop and delete in one step
```

### `docker stats`, `docker system df`, `prune`

```bash
docker stats --no-stream        # one snapshot of CPU / memory / network per container
docker system df                # disk used by images, containers, volumes, build cache
docker container prune -f       # remove all stopped containers
docker image prune -f           # remove dangling (untagged) images; -a: all unused images
docker system prune             # stopped containers, unused networks, dangling images
```

## Real-world use

- Use `--rm` for one-off commands so stopped containers do not pile up. Check `docker system df` from time to time: build cache and unused images can take tens of GB.
- Never change a running container by hand with `docker exec` and expect it to last. Put the change in the Dockerfile (kata 02) or in a volume (kata 05). `docker exec` is for debugging.
- `docker logs` and `docker inspect --format '{{.State.ExitCode}}'` are the first two things to check when a container exits right after it starts.
