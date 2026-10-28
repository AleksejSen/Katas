#!/bin/sh
# Entrypoint wrapper: do setup, then `exec` the real command.
# exec REPLACES this shell with the command, so the app becomes PID 1 and
# receives SIGTERM directly. Without exec, sh would swallow the signal and
# `docker stop` would wait 10 s and then SIGKILL the app.
set -eu

echo "entrypoint: preparing (APP_ENV=${APP_ENV})"

# Common pattern: run special sub-commands, otherwise pass everything through
case "${1:-}" in
  shell) exec /bin/sh ;;
  *)     exec "$@" ;;
esac
