#!/usr/bin/env bash
# probe-and-ledger: the ledger is append-only.
#   Invariant 1  The fact id set in the ledger only grows (inline status changes and strikethroughs are allowed).
#   Invariant 2  The number of `- [x]` lines in plan files only grows (rewording and reordering are allowed).
# Paths (override by repository convention):
#   FACTS_FILE   ledger path, default docs/facts.md
#   PLAN_GLOBS   plan file globs (space separated), default covers both *.md and *.MD
# Usage: bash scripts/append-only-check.sh                index vs HEAD (pre-commit mode)
#        bash scripts/append-only-check.sh --worktree     worktree vs HEAD (includes untracked files)
#        bash scripts/append-only-check.sh HEAD~1         index vs a chosen commit
# Exit codes: 0 = pass; 1 = append-only violation; 2 = unstaged changes (index mode refuses to pass silently)
set -uo pipefail

git rev-parse --git-dir >/dev/null 2>&1 || { echo "not a git repo — skipped"; exit 0; }

mode=index
if [ "${1:-}" = "--worktree" ]; then
  mode=worktree
  shift
fi
old_ref="${1:-HEAD}"
facts_file="${FACTS_FILE:-docs/facts.md}"
read -r -a plan_globs <<< "${PLAN_GLOBS:-tasks/*.md tasks/*.MD docs/plans/*.md docs/plans/*.MD}"
paths=("$facts_file" "${plan_globs[@]}")

if [ "$mode" = index ]; then
  untracked=$(git ls-files --others --exclude-standard -- "${paths[@]}")
  if [ -n "$untracked" ]; then
    printf 'WARN untracked files are not checked (git add first):\n%s\n' "$untracked" >&2
  fi
  changed=$(git diff --cached --name-only "$old_ref" -- "${paths[@]}")
  if [ -z "$changed" ]; then
    unstaged=$(git diff --name-only -- "${paths[@]}")
    if [ -n "$unstaged" ]; then
      printf 'WARN there are unstaged changes: index mode checks the index (pre-commit mode).\n' >&2
      printf '  git add first, or use: bash scripts/append-only-check.sh --worktree\n' >&2
      exit 2
    fi
    exit 0
  fi
  unstaged=$(git diff --name-only -- "${paths[@]}")
  if [ -n "$unstaged" ]; then
    printf 'WARN unstaged changes are not part of this index check (--worktree checks the worktree).\n' >&2
  fi
  changed_plans=$(git diff --cached --name-only "$old_ref" -- "${plan_globs[@]}")
else
  changed=$( { git diff --name-only "$old_ref" -- "${paths[@]}"
               git ls-files --others --exclude-standard -- "${paths[@]}"; } | sort -u)
  [ -z "$changed" ] && exit 0
  changed_plans=$( { git diff --name-only "$old_ref" -- "${plan_globs[@]}"
                     git ls-files --others --exclude-standard -- "${plan_globs[@]}"; } | sort -u)
fi

tmpd=$(mktemp -d) || exit 1
trap 'rm -rf "$tmpd"' EXIT
status=0

# ---------- ledger: fact id set is monotonic ----------
extract_ids() {
  awk -F'|' '/^[[:space:]]*\|/ {
    id = $2; gsub(/^[[:space:]]+|[[:space:]]+$/, "", id)
    if (id ~ /^F[0-9]/) print id
  }' | sort -u
}
new_facts() {
  if [ "$mode" = index ]; then
    git show ":$facts_file" 2>/dev/null
  else
    cat "$facts_file" 2>/dev/null
  fi
}
git show "$old_ref:$facts_file" 2>/dev/null | extract_ids > "$tmpd/old_ids"
new_facts | extract_ids > "$tmpd/new_ids"
missing=$(comm -23 "$tmpd/old_ids" "$tmpd/new_ids")
if [ -n "$missing" ]; then
  printf 'FAIL ledger fact ids disappeared (rows may change, never be deleted):\n%s\n' "$missing"
  status=1
fi

# ---------- plan files: [x] line count is monotonic ----------
count_done_stdin() {
  grep -cE '^[[:space:]]*- \[[xX]\]' || true
}
count_done_new() {
  if [ "$mode" = index ]; then
    git show ":$1" 2>/dev/null | count_done_stdin
  else
    count_done_stdin < "$1" 2>/dev/null
  fi
}
printf '%s\n' "$changed_plans" > "$tmpd/tasks"
while IFS= read -r f; do
  [ -z "$f" ] && continue
  old_count=$(git show "$old_ref:$f" 2>/dev/null | count_done_stdin)
  old_count=${old_count:-0}
  new_count=$(count_done_new "$f")
  new_count=${new_count:-0}
  if [ "$new_count" -lt "$old_count" ]; then
    printf 'FAIL %s completed task lines decreased: %s → %s (only [ ]→[x] or append is allowed)\n' \
      "$f" "$old_count" "$new_count"
    status=1
  fi
done < "$tmpd/tasks"

[ "$status" -eq 0 ] && echo "OK append-only check passed"
exit $status
