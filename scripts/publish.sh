#!/bin/bash
# Commits a built site to the "live" branch and pushes it.
# Usage: publish.sh <built site folder> <source commit>
set -euo pipefail
site=$1 commit=$2
[ -s "$site/index.html" ] || { echo "$site/index.html is missing"; exit 1; }
echo "$commit" > "$site/version.txt"

live=$(mktemp -d)/live
if git fetch -q origin live 2>/dev/null; then
  git worktree add -q --detach "$live" FETCH_HEAD
else
  git worktree add -q --detach "$live"
  git -C "$live" checkout -q --orphan live-first
fi
git -C "$live" rm -rqf --ignore-unmatch .
cp -R "$site/." "$live/"
git -C "$live" add -A -f
git -C "$live" -c user.name=github-actions -c user.email=41898282+github-actions[bot]@users.noreply.github.com \
  commit -q --allow-empty -m "Publish $commit"
git -C "$live" push -q origin HEAD:refs/heads/live
git worktree remove --force "$live"
echo "Pushed $commit to live"
