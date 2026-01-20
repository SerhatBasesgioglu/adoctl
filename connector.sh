#!/usr/bin/env bash

set -euo pipefail

if [[ -f .env ]]; then
  set -a
  source .env
  set +a
fi

ado() {
  local verb="${1:-}"
  shift || true

  case "$verb" in
  get) ado_http GET "$@" ;;
  post) ado_http POST "$@" ;;
  put) ado_http PUT "$@" ;;
  patch) ado_http PATCH "$@" ;;
  delete) ado_http DELETE "$@" ;;
  *)
    echo "Usage: ado {get|post|put|patch|delete} <path> [body]" >&2
    return 1
    ;;
  esac
}

ado_http() {
  local method="$1"
  local path="$2"
  local body="${3:-}"

  local url="$ADO_BASE_URL/$ADO_ORG/$path"

  local curlArgs=(
    -sSf
    -X "$method"
    -u ":$ADO_TOKEN"
  )

  if [[ -n "$body" ]]; then
    curlArgs+=(
      -d "$body"
      -H "Content-Type: application/json"
    )
  fi

  curl "${curlArgs[@]}" "$url"
}

ado get "_apis/projects"
