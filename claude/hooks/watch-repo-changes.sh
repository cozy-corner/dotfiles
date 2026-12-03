#!/bin/bash
# UserPromptSubmit: 前回のターンから cwd のリポジトリが変わっていれば、変更ファイルを会話に流し込む。
# 会話の前半で読んだ内容のまま答える、をユーザーの pull や編集のあとにも起こさないため。
# 初回は記録だけ（SessionStart の最新化が済んでいる）。変更の検知はローカルの状態だけで行い、fetch はしない。
trap 'rc=$?; echo "$(date +%FT%T) ${0##*/} exit=$rc" >>"$HOME/.claude/hook-stats.log"' EXIT
sid=$(jq -r '.session_id // empty')
[ -n "$sid" ] || exit 0
root=$(git rev-parse --show-toplevel 2>/dev/null) || exit 0

dir="$HOME/.claude/repo-watch/$sid"
mkdir -p "$dir"
key=$(printf %s "$root" | shasum | cut -c1-12)
state="$dir/$key"

head=$(git -C "$root" rev-parse HEAD 2>/dev/null || echo none)
{
  echo "HEAD $head"
  git -C "$root" diff HEAD --numstat 2>/dev/null
  git -C "$root" ls-files --others --exclude-standard 2>/dev/null | sed 's/^/untracked\t/'
} >"$state.new"

if [ -f "$state" ] && ! cmp -s "$state" "$state.new"; then
  old=$(sed -n 's/^HEAD //p' "$state")
  echo "=== リポジトリの変更 ${root} (injected by UserPromptSubmit hook) ==="
  echo "前のターンのあとに、このリポジトリが変わった。会話の前半で読んだ内容は古い可能性があるので、変更されたファイルは読み直してから答える。"
  if [ "$old" != "$head" ] && [ "$old" != none ] && [ "$head" != none ]; then
    echo "HEAD: ${old:0:7} -> ${head:0:7}"
    git -C "$root" diff --stat "$old" "$head" 2>/dev/null | tail -n 40
  fi
  echo "作業ツリーの差分（HEAD 比）:"
  tail -n +2 "$state.new" | head -n 40
  echo
fi
mv "$state.new" "$state"
exit 0
