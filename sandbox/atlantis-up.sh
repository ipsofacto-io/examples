#!/usr/bin/env bash
# Starts throwaway Gitea and Atlantis, opens two pull requests, and leaves the stack running.
# Secrets are generated here and printed once. They die with the containers.
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
cd "${root}/atlantis"

GITEA_URL=http://127.0.0.1:3000
OWNER=developer
REPO=sample
TIMEOUT_SECONDS=240
PROJECT=ipso-sandbox-atlantis

fail() {
  echo "FAIL: $*" >&2
  exit 1
}

compose_bin() {
  if docker compose version >/dev/null 2>&1; then
    echo docker
  elif podman compose version >/dev/null 2>&1; then
    echo podman
  else
    fail "need docker compose or podman compose"
  fi
}

engine="$(compose_bin)"
compose() {
  "$engine" compose -p "$PROJECT" --profile atlantis "$@"
}

gitea_cli() {
  "$engine" compose -p "$PROJECT" exec -T -u git gitea gitea "$@"
}

api() {
  local method="$1" path="$2" body="${3:-}"
  if [ -n "$body" ]; then
    curl -fsS -X "$method" -H "Authorization: token ${developer_token}" -H "Content-Type: application/json" -d "$body" "${GITEA_URL}/api/v1${path}"
  else
    curl -fsS -X "$method" -H "Authorization: token ${developer_token}" "${GITEA_URL}/api/v1${path}"
  fi
}

wait_for_comment() {
  local pull="$1" text="$2" deadline found
  deadline=$((SECONDS + TIMEOUT_SECONDS))
  while [ "$SECONDS" -lt "$deadline" ]; do
    found="$(api GET "/repos/${OWNER}/${REPO}/issues/${pull}/comments" | jq -r --arg text "$text" \
      '[.[] | select(.user.login == "atlantis") | select(.body | contains($text)) | .body] | first // empty')" || found=""
    if [ -n "$found" ]; then
      printf '%s\n' "$found"
      return 0
    fi
    sleep 3
  done
  fail "no Atlantis comment with \"${text}\" on pull ${pull} within ${TIMEOUT_SECONDS}s"
}

command -v git >/dev/null || fail "git is required"
command -v jq >/dev/null || fail "jq is required"
command -v curl >/dev/null || fail "curl is required"
command -v openssl >/dev/null || fail "openssl is required"

workdir="$(mktemp -d)"
developer_password="$(openssl rand -hex 16)"
atlantis_password="$(openssl rand -hex 16)"
ATLANTIS_GITEA_WEBHOOK_SECRET="$(openssl rand -hex 32)"
export ATLANTIS_GITEA_WEBHOOK_SECRET
export ATLANTIS_GITEA_TOKEN=""

echo "== start Gitea"
compose up --detach --wait --wait-timeout "$TIMEOUT_SECONDS" gitea
deadline=$((SECONDS + TIMEOUT_SECONDS))
until curl -fsS "${GITEA_URL}/api/healthz" >/dev/null 2>&1; do
  [ "$SECONDS" -lt "$deadline" ] || fail "Gitea did not become healthy"
  sleep 2
done

echo "== create the users and tokens"
gitea_cli admin user create --username "$OWNER" --password "$developer_password" --email developer@example.test --must-change-password=false >/dev/null
gitea_cli admin user create --username atlantis --password "$atlantis_password" --email atlantis@example.test --must-change-password=false >/dev/null
developer_token="$(gitea_cli admin user generate-access-token --username "$OWNER" --token-name sandbox --scopes all --raw | tr -d '\r\n')"
ATLANTIS_GITEA_TOKEN="$(gitea_cli admin user generate-access-token --username atlantis --token-name atlantis --scopes all --raw | tr -d '\r\n')"
export ATLANTIS_GITEA_TOKEN

echo "== push the sample"
api POST /user/repos "$(jq -cn --arg name "$REPO" '{name: $name, default_branch: "main"}')" >/dev/null
api PUT "/repos/${OWNER}/${REPO}/collaborators/atlantis" '{"permission":"write"}' >/dev/null
api POST "/repos/${OWNER}/${REPO}/hooks" "$(jq -cn --arg secret "$ATLANTIS_GITEA_WEBHOOK_SECRET" '{
  type: "gitea",
  active: true,
  branch_filter: "*",
  events: ["push", "issue_comment", "pull_request", "pull_request_comment", "pull_request_sync"],
  config: {url: "http://atlantis:4141/events", content_type: "json", secret: $secret}
}')" >/dev/null

cp -R sample/. "${workdir}/"
git -C "$workdir" init -q -b main
git -C "$workdir" config user.name developer
git -C "$workdir" config user.email developer@example.test
git -C "$workdir" config commit.gpgsign false
git -C "$workdir" config credential.helper ""
git -C "$workdir" config "http.extraHeader" "Authorization: token ${developer_token}"
remote="http://127.0.0.1:3000/${OWNER}/${REPO}.git"
git -C "$workdir" add -A
git -C "$workdir" commit -q -m "chore: add the sample"
git -C "$workdir" remote add origin "$remote"
git -C "$workdir" push -q origin main

echo "== start Atlantis"
compose up --detach --build atlantis
deadline=$((SECONDS + TIMEOUT_SECONDS))
until curl -fsS http://127.0.0.1:4141/healthz >/dev/null 2>&1; do
  [ "$SECONDS" -lt "$deadline" ] || fail "Atlantis did not become healthy"
  sleep 2
done

echo "== a pull request that breaks the blocking decision"
git -C "$workdir" checkout -q -b public-endpoint
sed -i.bak 's/public = false/public = true/' "${workdir}/terraform/main.tf"
rm -f "${workdir}/terraform/main.tf.bak"
git -C "$workdir" commit -q -am "feat: open the endpoint"
git -C "$workdir" push -q origin public-endpoint
blocked_pull="$(api POST "/repos/${OWNER}/${REPO}/pulls" '{"title":"Open the endpoint","head":"public-endpoint","base":"main"}' | jq -r '.number')"
blocked="$(wait_for_comment "$blocked_pull" "private-endpoints: checks[0] (block)")"
case "$blocked" in
  *"Plan Error"*) ;;
  *) fail "the blocking verdict did not fail the plan" ;;
esac
case "$blocked" in
  *"terraform_data.endpoint: service endpoints stay private"*) ;;
  *) fail "the comment does not name the resource and the reason" ;;
esac

echo "== a pull request that only warns"
git -C "$workdir" checkout -q main
git -C "$workdir" checkout -q -b warn-only
sed -i.bak 's/public = false/public = false\
    tier   = "internal"/' "${workdir}/terraform/main.tf"
rm -f "${workdir}/terraform/main.tf.bak"
git -C "$workdir" commit -q -am "feat: keep the endpoint private"
git -C "$workdir" push -q origin warn-only
warn_pull="$(api POST "/repos/${OWNER}/${REPO}/pulls" '{"title":"Keep the endpoint private","head":"warn-only","base":"main"}' | jq -r '.number')"
warned="$(wait_for_comment "$warn_pull" "endpoint-owner: checks[0] (warn)")"
case "$warned" in
  *"Plan Error"*) fail "the warning-only plan failed" ;;
esac
case "$warned" in
  *"endpoint-owner: checks[0] (warn): terraform_data.endpoint: service endpoints name an owning team"*) ;;
  *) fail "the warning did not print" ;;
esac

rm -rf "$workdir"

password="Password:  ${developer_password}"
if [ -n "${CI:-}${GITHUB_ACTIONS:-}" ]; then
  password="Password:  not shown in CI"
fi

cat <<EOF

Atlantis sandbox is up.

Gitea:     ${GITEA_URL}
Atlantis:  http://127.0.0.1:4141
User:      ${OWNER}
${password}

Ines applies Terraform from pull requests. Ravi wants to test a service from home and opens its endpoint to the
internet. It's one changed line, and Ines has ten other pull requests to read.

1. Sign in and open ${GITEA_URL}/${OWNER}/${REPO}/pulls/${blocked_pull}
   Atlantis answered before Ines did. The plan failed, and the comment names the resource and the reason.
   Write "atlantis apply" in a comment: there's no plan to apply.

2. Open ${GITEA_URL}/${OWNER}/${REPO}/pulls/${warn_pull}
   Ravi keeps the endpoint private. The plan passes, with a warning that the endpoint has no owner.
   Write "atlantis apply" in a comment: it works, because the team decided that a missing owner only warns.

Stop with:
  ${engine} compose -p ${PROJECT} -f atlantis/compose.yaml --profile atlantis down --volumes
EOF
