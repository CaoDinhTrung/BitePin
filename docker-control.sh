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
  restart [services...]        Rebuild and recreate services (all services if omitted)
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
  ./docker-control.sh restart
  ./docker-control.sh restart api
  ./docker-control.sh logs -f api
  ./docker-control.sh exec postgres psql -U bitepin -d bitepin
  ./docker-control.sh down --volumes

The down command preserves database volumes unless --volumes is explicitly passed.
USAGE
}

fail() {
  status error "$*" >&2
  exit 1
}

status() {
  local level="$1"
  shift

  local color=''
  local reset=''
  if [[ -t 1 && -z "${NO_COLOR:-}" ]]; then
    reset=$'\033[0m'
    case "$level" in
      info) color=$'\033[36m' ;;
      ok) color=$'\033[32m' ;;
      warn) color=$'\033[33m' ;;
      error) color=$'\033[31m' ;;
    esac
  fi

  printf '%s[%s] %s%-5s%s %s\n' \
    "$(date '+%H:%M:%S') " "$level" "$color" "${level}" "$reset" "$*"
}

compose() {
  docker compose --project-directory "$SCRIPT_DIR" -f "$COMPOSE_FILE" "$@"
}

run_compose() {
  local description="$1"
  shift
  local exit_code=0

  status info "$description"
  compose "$@" || exit_code=$?

  if ((exit_code == 0)); then
    status ok "$description completed."
  elif ((exit_code == 130 || exit_code == 143)); then
    status warn "$description was interrupted (exit code $exit_code)."
  else
    status error "$description failed (exit code $exit_code)." >&2
  fi

  return "$exit_code"
}

show_status() {
  status info 'Current Compose service status:'
  run_compose 'Read service status' ps "$@"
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
    run_compose 'Build and start services in the background' up --build --detach "$@"
    show_status "$@"
    ;;
  up)
    status info 'Start services with the requested Compose options.'
    if [[ " ${*:-} " == *' --detach '* || " ${*:-} " == *' -d '* ]]; then
      run_compose 'Start services in the background' up "$@"
      show_status
    else
      status info 'Attached mode: Ctrl+C stops the foreground Compose session.'
      run_compose 'Start services in the foreground' up "$@"
    fi
    ;;
  stop)
    run_compose 'Stop requested services' stop "$@"
    show_status "$@"
    ;;
  restart)
    if (($# == 0)); then
      status info 'No services specified; rebuilding and recreating the full Compose stack. Named volumes will be preserved.'
    else
      status info 'Rebuilding and recreating the requested services. Named volumes will be preserved.'
    fi
    run_compose 'Rebuild and recreate services' up --build --detach --force-recreate "$@"
    show_status
    ;;
  build | pull)
    action_label='Build'
    [[ "$command_name" == pull ]] && action_label='Pull'
    run_compose "$action_label requested service images" "$command_name" "$@"
    ;;
  down)
    if [[ " ${*:-} " == *' --volumes '* || " ${*:-} " == *' -v '* ]]; then
      status warn 'Compose will also remove named volumes because --volumes/-v was specified.'
    else
      status info 'Containers and networks will be removed; named database/cache volumes are preserved.'
    fi
    run_compose 'Stop and remove the Compose project' down "$@"
    ;;
  status | ps)
    show_status "$@"
    ;;
  logs)
    if (($# == 0)); then
      status info 'Following logs for all services. Ctrl+C stops log display.'
      run_compose 'Follow service logs' logs --follow
    else
      if [[ " ${*:-} " == *' --follow '* || " ${*:-} " == *' -f '* ]]; then
        status info 'Following selected service logs. Ctrl+C stops log display.'
      else
        status info 'Read logs for the requested services.'
      fi
      run_compose 'Read service logs' logs "$@"
    fi
    ;;
  exec)
    (($# >= 2)) || fail 'Usage: ./docker-control.sh exec <service> <command...>'
    status info "Run a command in service '$1'."
    run_compose "Execute command in service '$1'" exec "$@"
    ;;
  shell)
    (($# >= 1)) || fail 'Usage: ./docker-control.sh shell <service> [shell]'
    service="$1"
    shift
    shell_command="${1:-sh}"
    status info "Open interactive shell '$shell_command' in service '$service'."
    run_compose "Open shell in service '$service'" exec "$service" "$shell_command"
    ;;
  config)
    status info 'Validate and print resolved Compose configuration.'
    run_compose 'Resolve Compose configuration' config "$@"
    ;;
  *)
    usage >&2
    fail "Unknown command: $command_name"
    ;;
esac
