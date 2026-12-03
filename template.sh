#!/usr/bin/env bash
#
# Strict-mode Bash starter script.
# Explained line by line at https://circuittimes.com/cloud-dev/bash-scripting/

set -Eeuo pipefail
IFS=$'\n\t'

readonly SCRIPT_NAME="${0##*/}"
VERBOSE=0
WORKDIR=""

log() {
  printf '%s [%s] %s\n' "$(date +%H:%M:%S)" "$SCRIPT_NAME" "$*" >&2
}

debug() {
  if (( VERBOSE )); then
    log "debug: $*"
  fi
}

die() {
  log "error: $*"
  exit 1
}

usage() {
  cat <<USAGE
Usage: $SCRIPT_NAME [-v] [-h] <input-file>

  -v    print debug messages
  -h    show this help
USAGE
}

cleanup() {
  local status=$?
  if [[ -n "$WORKDIR" && -d "$WORKDIR" ]]; then
    rm -rf -- "$WORKDIR"
  fi
  exit "$status"
}

on_error() {
  log "error: command failed on line $1"
}

trap cleanup EXIT
trap 'on_error "$LINENO"' ERR

main() {
  while getopts ':vh' opt; do
    case "$opt" in
      v) VERBOSE=1 ;;
      h) usage; exit 0 ;;
      *) usage >&2; exit 2 ;;
    esac
  done
  shift $((OPTIND - 1))

  if (( $# != 1 )); then
    usage >&2
    exit 2
  fi

  local input=$1
  [[ -r "$input" ]] || die "cannot read file: $input"

  WORKDIR=$(mktemp -d)
  debug "working directory is $WORKDIR"

  local lines
  lines=$(wc -l < "$input")
  log "$input has $((lines)) lines"
}

main "$@"
