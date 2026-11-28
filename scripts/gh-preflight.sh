#!/usr/bin/env sh
set -u

repo_path="${1:-.}"

echo "== gh =="
if ! command -v gh >/dev/null 2>&1; then
  echo "MISSING: gh is not installed or not on PATH"
  exit 2
fi
gh --version

echo
echo "== auth =="
if ! gh auth status; then
  echo "NOT_AUTHENTICATED: run 'gh auth login --web'"
  exit 3
fi

echo
echo "== git credential helper =="
helper="$(git config --global --get-all credential.https://github.com.helper 2>/dev/null || true)"
if [ -z "$helper" ]; then
  echo "MISSING: run 'gh auth setup-git'"
else
  echo "$helper"
fi

echo
echo "== repo =="
# ChatGPT contribution: let Git recognize linked worktrees and reject invalid paths.
if ! git -C "$repo_path" status --short --branch; then
  echo "REPO_STATUS_FAILED: $repo_path"
  exit 4
fi
git -C "$repo_path" remote -v
git -C "$repo_path" log --oneline -5

echo
echo "OK"
