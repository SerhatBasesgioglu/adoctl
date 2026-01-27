# shellcheck source=http.sh
source "$ADO_LIB/http.sh"

getProjects() {
  http get "_apis/projects"
}

getHookSubcriptions() {
  http get "_apis/hooks/subscriptions"
}

getReposByProject() {
  local projectId="$1"
  http get "$projectId/_apis/git/repositories"
}

getRepos() {
  local reposJson
  reposJson=$(while read -r projectId; do
    getReposByProject "$projectId"
  done < <(getProjects | jq -r '.value[].id'))
  echo "$reposJson" | jq -s '{
      count: (map(.count) | add),
      value: (map(.value) | add)
    }'
}

insertRepos() {
  getRepos | jq -r '.value[] | [.id, .project.id, .name] | @tsv' |
    sqlite3 "$ADO_DB" ".mode tabs" ".import /dev/stdin repos"
}

insertProjects() {
  getProjects | jq -r '.value[] | [.id, .name] | @tsv' |
    sqlite3 "$ADO_DB" ".mode tabs" ".import /dev/stdin projects"
}

insertHookSubscriptions() {
  getHookSubcriptions | jq -r '.value[] | [.id, .publisherInputs.projectId, .status, .eventType] | @tsv' |
    sqlite3 "$ADO_DB" ".mode tabs" ".import /dev/stdin hook_subscriptions"
}
