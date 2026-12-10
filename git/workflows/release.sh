#!/usr/bin/env bash
# Ship development -> main through a GitHub pull request.
# Usage: ./release.sh ["commit message"]
# Usage from curl: `curl fsSL https://raw.githubusercontent.com/seanpmaxwell/tech-tools/refs/heads/main/git/workflows/release.sh | bash`
# Requires: git, GitHub CLI (gh) logged in via `gh auth login`
set -euo pipefail

DEV=development
MAIN=main
TIMEOUT=${TIMEOUT:-900}   # seconds to wait for the merge
INTERVAL=${INTERVAL:-5}   # seconds between checks
MSG=${1:-"Update $DEV $(date '+%Y-%m-%d %H:%M')"}

log() { printf '==> %s\n' "$*"; }
die() { printf 'ERROR: %s\n' "$*" >&2; exit 1; }
pr_field() { gh pr view "$PR" --json "$1" --jq ".$1"; }

# --- Preflight ---
command -v gh >/dev/null || die "GitHub CLI (gh) is not installed."
gh auth status >/dev/null 2>&1 || die "Not logged in. Run: gh auth login"
cd "$(git rev-parse --show-toplevel)"
[[ $(git branch --show-current) == "$DEV" ]] || die "You must be on '$DEV'."
[[ -z $(git ls-files -u) ]] || die "Unresolved merge conflicts in your working tree."

# --- Commit if dirty, then push ---
if [[ -n $(git status --porcelain) ]]; then
  log "Committing local changes"
  git add -A
  git commit -m "$MSG"
else
  log "Working tree is clean"
fi

log "Pushing $DEV to origin"
git push -u origin "$DEV"   # also sends any earlier unpushed commits
git fetch origin "$MAIN"
SHA=$(git rev-parse HEAD)

if [[ $(git rev-list --count "origin/$MAIN..$SHA") -eq 0 ]]; then
  log "Nothing new to merge into $MAIN"
else
  # --- Find or create the pull request ---
  PR=$(gh pr list --head "$DEV" --base "$MAIN" --state open \
        --json number --jq '.[0].number // empty')
  if [[ -z $PR ]]; then
    log "Creating pull request"
    URL=$(gh pr create --base "$MAIN" --head "$DEV" \
            --title "Merge $DEV into $MAIN" --body "$MSG")
    PR=${URL##*/}
  fi
  URL=$(pr_field url)
  log "Using PR #$PR: $URL"

  # --- Wait for GitHub to work out whether it can merge ---
  log "Checking for conflicts"
  SECONDS=0
  while true; do
    HEAD_SHA=$(pr_field headRefOid)
    MERGEABLE=$(pr_field mergeable)   # MERGEABLE | CONFLICTING | UNKNOWN
    [[ $HEAD_SHA == "$SHA" && $MERGEABLE != UNKNOWN ]] && break
    (( SECONDS < TIMEOUT )) || die "Timed out waiting for mergeability: $URL"
    sleep "$INTERVAL"
  done

  if [[ $MERGEABLE == CONFLICTING ]]; then
    # The comment notifies everyone subscribed to the PR
    gh pr comment "$PR" --body \
      "Automatic merge stopped: \`$DEV\` conflicts with \`$MAIN\`. Please resolve." \
      || true
    printf '\a' >&2
    die "Merge conflicts. Resolve them, then rerun: $URL"
  fi

  # --- Merge (falls back to auto-merge if checks are still pending) ---
  log "Merging PR #$PR"
  gh pr merge "$PR" --merge --match-head-commit "$SHA" ||
    gh pr merge "$PR" --merge --auto --match-head-commit "$SHA" ||
    die "Merge refused (reviews, checks or branch rules?): $URL"

  log "Waiting for the merge to complete"
  SECONDS=0
  while true; do
    STATE=$(pr_field state)   # OPEN | MERGED | CLOSED
    [[ $STATE == MERGED ]] && break
    [[ $STATE == OPEN ]] || die "PR was closed without merging: $URL"
    (( SECONDS < TIMEOUT )) || die "Timed out; PR is still open: $URL"
    sleep "$INTERVAL"
  done
  log "Merged"
fi

# --- Update local main ---
log "Switching to $MAIN and pulling"
git checkout "$MAIN"
git pull --ff-only origin "$MAIN"
log "Done"
