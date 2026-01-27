#!/usr/bin/env bash
set -euo pipefail

root="$(git rev-parse --show-toplevel)"

export ADO_ROOT="$root"
export ADO_CACHE="$ADO_ROOT/cache"
export ADO_DB="$ADO_ROOT/ado.db"
export ADO_LIB="$ADO_ROOT/lib"

# shellcheck source=lib/commands.sh
source "$ADO_LIB/commands.sh"

if [[ -f .env ]]; then
  set -a
  source .env
  set +a
fi

# [[ -f "$ADO_DB" ]] && rm -f "$ADO_DB"
# sqlite3 "$ADO_DB" <"$ADO_LIB/sql/schema.sql"
#
# insertRepos
# insertProjects
# insertHookSubscriptions

sqlite3 "$ADO_DB" <"$ADO_LIB/sql/orphan-hooks.sql"
