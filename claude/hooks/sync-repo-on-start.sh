#!/bin/bash
# SessionStart: cwd のリポジトリを最新化し、結果と sha を会話に流し込む。
# 「会話の最初に pull せよ」という規則は、読み始めてから pull する・スナップショットの sha を書き写す、という形で飛ばされたため。
# default ブランチ上なら pull --ff-only。それ以外（別ブランチ・ff 不可・失敗）は fetch だけして origin/<default> を読ませる。ブランチ切替・stash はしない。
# 全角文字の直前の変数は ${} で囲む。bash が全角のバイトを変数名に取り込むため。
trap 'rc=$?; echo "$(date +%FT%T) ${0##*/} exit=$rc" >>"$HOME/.claude/hook-stats.log"' EXIT
root=$(git rev-parse --show-toplevel 2>/dev/null) || exit 0
git -C "$root" remote get-url origin >/dev/null 2>&1 || exit 0

errline() { grep -m1 -E '^(fatal|error)' <<<"$1" || tail -n 1 <<<"$1"; }

default=$(git -C "$root" symbolic-ref --short refs/remotes/origin/HEAD 2>/dev/null | sed 's|^origin/||')
default=${default:-main}
branch=$(git -C "$root" symbolic-ref --short HEAD 2>/dev/null)

echo "=== リポジトリの最新化 ${root} (injected by SessionStart hook) ==="
if [ "$branch" = "$default" ] && out=$(git -C "$root" pull --ff-only 2>&1); then
  echo "git pull --ff-only: $(tail -n 1 <<<"$out")"
  echo "調査の報告に書く sha は次のとおり: ${default} @ $(git -C "$root" rev-parse --short HEAD)"
else
  if [ "$branch" = "$default" ]; then
    reason=$(errline "$out")
  else
    reason="現在は ${branch:-detached HEAD} で、${default} ではない"
  fi
  if fetch_out=$(git -C "$root" fetch 2>&1); then
    echo "pull できなかった（${reason}）。git fetch は実行済み。"
    echo "調査では作業ツリーではなく origin/${default} を読む（git show origin/${default}:<path>、git grep <pat> origin/${default}）。報告に書く sha は次のとおり: origin/${default} @ $(git -C "$root" rev-parse --short "origin/${default}")"
  else
    echo "pull も fetch もできなかった（$(errline "$fetch_out")）。最新を読めていない。報告に sha を書かず、最新化できなかったことを明記する。"
  fi
fi
echo
