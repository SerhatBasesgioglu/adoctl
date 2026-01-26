getCachePath() {
  local uri="$1"
  local base="$ADO_CACHE"
  local dir projectId rest file

  if [[ "$uri" == _apis/* ]]; then
    rest="$uri"
    dir="$base"
  elif [[ "$uri" =~ ^([^/]+)/(_apis/.+)$ ]]; then
    projectId="${BASH_REMATCH[1]}"
    rest="${BASH_REMATCH[2]}"
    dir="$base/projects/$projectId"
  fi

  mkdir -p "$dir"

  file="$(printf '%s' "$rest" | sed 's|[/?:&=]|_|g').json"
  echo "$dir/$file"
}

cacheRead() {
  local uri="$1"
  local path="$(getCachePath "$uri")" || exit 1
  [[ -f "$path" ]] || return 1
  cat "$path"
}

cacheWrite() {
  local uri="$1"
  local data="$2"
  local path="$(getCachePath "$uri")" || exit 1
  echo "$data" >"$path"
}
