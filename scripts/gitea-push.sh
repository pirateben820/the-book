#!/usr/bin/env bash
#
# Push everything in this repository to a Gitea instance.
#
# "Everything" means every local branch and every tag — not just the branch you
# happen to have checked out. The Gitea repository is created for you if it does
# not exist yet.
#
# Usage:
#   GITEA_URL=https://gitea.example.com \
#   GITEA_OWNER=yourname \
#   GITEA_TOKEN=xxxxxxxx \
#   scripts/gitea-push.sh
#
# Optional:
#   GITEA_REPO=the-book   Repository name on Gitea (default: this repo's name)
#   GITEA_USER=yourname   HTTP auth username (default: $GITEA_OWNER)
#   GITEA_PRIVATE=true    Create the repository as private (default: false)
#   GITEA_REMOTE=gitea    Name of the git remote to use (default: gitea)
#   DRY_RUN=1             Show what would happen; change nothing
#
# Create a token at: <GITEA_URL>/user/settings/applications
# It needs the "write:repository" scope.

set -euo pipefail

die() { printf 'error: %s\n' "$1" >&2; exit 1; }
info() { printf '\033[1;36m==>\033[0m %s\n' "$1"; }

# --- configuration -----------------------------------------------------------

: "${GITEA_URL:?set GITEA_URL, e.g. https://gitea.example.com}"
: "${GITEA_OWNER:?set GITEA_OWNER, your Gitea user or organisation}"
: "${GITEA_TOKEN:?set GITEA_TOKEN, a Gitea access token with write:repository}"

# Strip any trailing slash so we can concatenate paths safely.
GITEA_URL="${GITEA_URL%/}"

repo_root="$(git rev-parse --show-toplevel)" || die "not inside a git repository"
cd "$repo_root"

GITEA_REPO="${GITEA_REPO:-$(basename "$repo_root")}"
GITEA_USER="${GITEA_USER:-$GITEA_OWNER}"
GITEA_PRIVATE="${GITEA_PRIVATE:-false}"
GITEA_REMOTE="${GITEA_REMOTE:-gitea}"
DRY_RUN="${DRY_RUN:-}"

remote_url="$GITEA_URL/$GITEA_OWNER/$GITEA_REPO.git"

# The token is passed as an Authorization header rather than embedded in the
# remote URL, so it never gets written into .git/config.
auth_header="Authorization: Basic $(printf '%s:%s' "$GITEA_USER" "$GITEA_TOKEN" | base64 | tr -d '\n')"

run() {
  if [ -n "$DRY_RUN" ]; then
    printf '    would run: %s\n' "$*"
  else
    "$@"
  fi
}

# --- 1. make sure the repository exists on Gitea -----------------------------

api() {
  # api <method> <path> [data]
  local method="$1" path="$2" data="${3:-}"
  local args=(--silent --show-error --location
              --header "Authorization: token $GITEA_TOKEN"
              --header 'Content-Type: application/json'
              --write-out '\n%{http_code}'
              --request "$method" "$GITEA_URL/api/v1$path")
  [ -n "$data" ] && args+=(--data "$data")
  curl "${args[@]}"
}

http_status() { printf '%s' "$1" | tail -n1; }
http_body() { printf '%s' "$1" | sed '$d'; }

info "Checking for $GITEA_OWNER/$GITEA_REPO on $GITEA_URL"
if ! response="$(api GET "/repos/$GITEA_OWNER/$GITEA_REPO")"; then
  die "could not reach $GITEA_URL — check the URL and that the host is reachable"
fi
status="$(http_status "$response")"

case "$status" in
  200)
    info "Repository already exists — reusing it"
    ;;
  404)
    info "Repository not found — creating it"
    payload="$(printf '{"name":"%s","private":%s,"auto_init":false}' "$GITEA_REPO" "$GITEA_PRIVATE")"

    # A repository under your own account is created via /user/repos; one under
    # an organisation needs /orgs/<org>/repos.
    me="$(http_body "$(api GET /user)" | sed -n 's/.*"login" *: *"\([^"]*\)".*/\1/p' | head -n1)"
    if [ "$me" = "$GITEA_OWNER" ]; then
      create_path="/user/repos"
    else
      create_path="/orgs/$GITEA_OWNER/repos"
    fi

    if [ -n "$DRY_RUN" ]; then
      printf '    would POST %s %s\n' "$create_path" "$payload"
    else
      created="$(api POST "$create_path" "$payload")"
      created_status="$(http_status "$created")"
      case "$created_status" in
        201) info "Created $GITEA_OWNER/$GITEA_REPO" ;;
        *) die "could not create repository (HTTP $created_status): $(http_body "$created")" ;;
      esac
    fi
    ;;
  401|403)
    die "Gitea rejected the token (HTTP $status). Check GITEA_TOKEN and its scopes."
    ;;
  *)
    die "unexpected response from Gitea (HTTP $status): $(http_body "$response")"
    ;;
esac

# --- 2. point the git remote at it -------------------------------------------

if git remote get-url "$GITEA_REMOTE" >/dev/null 2>&1; then
  current="$(git remote get-url "$GITEA_REMOTE")"
  if [ "$current" != "$remote_url" ]; then
    info "Updating remote '$GITEA_REMOTE' -> $remote_url"
    run git remote set-url "$GITEA_REMOTE" "$remote_url"
  else
    info "Remote '$GITEA_REMOTE' already points at $remote_url"
  fi
else
  info "Adding remote '$GITEA_REMOTE' -> $remote_url"
  run git remote add "$GITEA_REMOTE" "$remote_url"
fi

# --- 3. push every branch and every tag --------------------------------------

branches="$(git for-each-ref --format='%(refname:short)' refs/heads)"
[ -n "$branches" ] || die "no local branches to push"

# Deliberately no --set-upstream: your branches keep tracking whatever remote
# they already track, so day-to-day pulls and pushes are unaffected.
# shellcheck disable=SC2086 # word splitting is intentional: one ref per branch
info "Pushing branches:$(printf ' %s' $branches)"
# shellcheck disable=SC2086
run git -c http.extraHeader="$auth_header" push "$GITEA_REMOTE" $branches

if [ -n "$(git tag)" ]; then
  info "Pushing tags"
  run git -c http.extraHeader="$auth_header" push --tags "$GITEA_REMOTE"
else
  info "No tags to push"
fi

info "Done — everything is on $remote_url"
