#!/bin/sh
# Runs a command in the course Docker image (Linux, macOS, WSL).
#   ./run.sh                start the application on http://localhost:3000
#   ./run.sh bin/rails c    run anything else
IMAGE=registry.gitlab.railsformers.com/osu/osu-rails-starter:2026.2

# On Linux the container runs as the current user, otherwise the files it
# creates would belong to root. Docker Desktop (macOS) maps ownership itself.
[ "$(uname -s)" = "Linux" ] && USER_MAP="-u $(id -u):$(id -g)"

# Only the server takes the port, so that a console can run next to it.
if [ $# -eq 0 ] || [ "$1" = "bin/dev" ]; then
  PORT_MAP="-p 3000:3000"
fi

exec docker run --rm -it $USER_MAP $PORT_MAP -v "$PWD":/app "$IMAGE" "$@"
