#!/bin/sh
# Runs a command in the course Docker image (Windows Git Bash):
#   winpty bash ./win_bash_rails.sh                start the application
#   winpty bash ./win_bash_rails.sh bin/rails c    run anything else
# WINDIR tells the container that it runs on Windows (see bin/tailwind-watch).
IMAGE=registry.gitlab.railsformers.com/osu/osu-rails-starter:2026.2

# Git Bash would rewrite /app into a Windows path without this.
export MSYS_NO_PATHCONV=1

if [ $# -eq 0 ]; then
  exec docker run --rm -it -e WINDIR -p 3000:3000 -v "$(pwd -W):/app" "$IMAGE"
else
  exec docker run --rm -it -e WINDIR -v "$(pwd -W):/app" "$IMAGE" "$@"
fi
