# shellcheck source=cache.sh
source "$ADO_LIB/cache.sh"

http() {
  : "${ADO_BASE_URL:?ADO_BASE_URL not set}"
  : "${ADO_ORG:?ADO_ORG not set}"
  : "${ADO_TOKEN:?ADO_TOKEN not set}"

  local method="$1"
  local uri="$2"
  local body="${3:-}"

  local mode="${ADO_CACHE_MODE:-refill}"

  case "$mode" in
  cache)
    if cacheRead "$uri"; then
      #echo "[cache hit]" >&2
      return 0
    fi
    #echo "[cache miss]" >&2
    ;;
  refill) ;;
  *)
    echo "Invalid ADO_CACHE_MODE: $mode "
    return 1
    ;;
  esac

  local url="$ADO_BASE_URL/$ADO_ORG/$uri?\$top=10000"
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

  local response
  response="$(curl "${curlArgs[@]}" "$url")"
  cacheWrite "$uri" "$response"
  echo "$response"
}
