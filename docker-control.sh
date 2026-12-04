#!/usr/bin/env bash

set -Eeuo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
COMPOSE_FILE="${SCRIPT_DIR}/docker-compose.yml"

usage() {
  cat <<'USAGE'
Usage: ./docker-control.sh <command> [options] [services...]

Commands:
  start [services...]          Build if needed and start services in background
  up [compose options...]       Run docker compose up with the given arguments
  stop [services...]           Stop services without removing containers
  restart [services...]        Restart services
  down [compose options...]     Stop and remove containers and networks (keeps volumes)
  status | ps                  Show service status
  logs [compose options...]    Follow logs; pass service names to filter
  build [services...]          Build or rebuild services
  pull [services...]           Pull service images
  exec <service> <command...>  Run a command in a running service container
  shell <service> [shell]      Open a shell (defaults to sh)
  config                       Validate and print the resolved Compose configuration
  help                         Show this help

Examples:
  ./docker-control.sh start
  ./docker-control.sh restart api
  ./docker-control.sh logs -f api
  ./docker-control.sh exec postgres psql -U bitepin -d bitepin
  ./docker-control.sh down --volumes

The down command preserves database volumes unless --volumes is explicitly passed.
USAGE
}

fail() {
  printf 'docker-control: %s\n' "$*" >&2
  exit 1
}

compose() {
  docker compose --project-directory "$SCRIPT_DIR" -f "$COMPOSE_FILE" "$@"
}

command_name="${1:-help}"
if (($# > 0)); then
  shift
fi

if [[ "$command_name" == help || "$command_name" == --help || "$command_name" == -h ]]; then
  usage
  exit 0
fi

command -v docker >/dev/null 2>&1 || fail 'Docker is not installed or is not on PATH.'
docker compose version >/dev/null 2>&1 || fail 'Docker Compose v2 (docker compose) is required.'
[[ -f "$COMPOSE_FILE" ]] || fail "Compose file not found: $COMPOSE_FILE"

case "$command_name" in
  start)
    compose up --build --detach "$@"
    ;;
  up)
    compose up "$@"
    ;;
  stop | restart | build | pull)
    compose "$command_name" "$@"
    ;;
  down)
    compose down "$@"
    ;;
  status | ps)
    compose ps "$@"
    ;;
  logs)
    if (($# == 0)); then
      compose logs --follow
    else
      compose logs "$@"
    fi
    ;;
  exec)
    (($# >= 2)) || fail 'Usage: ./docker-control.sh exec <service> <command...>'
    compose exec "$@"
    ;;
  shell)
    (($# >= 1)) || fail 'Usage: ./docker-control.sh shell <service> [shell]'
    service="$1"
    shift
    shell_command="${1:-sh}"
    compose exec "$service" "$shell_command"
    ;;
  config)
    compose config "$@"
    ;;
  *)
    usage >&2
    fail "Unknown command: $command_name"
    ;;
esac
