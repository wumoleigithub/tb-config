#!/usr/bin/env bash
# Preserve remote changes; never force-push generated source updates.
set -euo pipefail

remote="${1:-origin}"
branch="${2:-main}"

for attempt in 1 2 3; do
  echo "同步远端并推送更新（第 ${attempt}/3 次）"
  git fetch "$remote" "$branch"
  if ! git rebase FETCH_HEAD; then
    git rebase --abort
    echo "::error::远端修改与本次生成结果冲突，已中止同步，未覆盖远端。请在最新分支上重新运行工作流。"
    exit 1
  fi
  if git push "$remote" "HEAD:refs/heads/$branch"; then
    exit 0
  fi
done

echo "::error::重试后仍无法推送。请检查上方网络、权限或分支保护错误。"
exit 1
