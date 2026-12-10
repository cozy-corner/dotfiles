# 各フックの先頭で source する。hook-stats.log の行に session_id と、exit=2 のときのブロック理由を足す。
if [ -t 0 ]; then HOOK_INPUT=; else HOOK_INPUT=$(cat); fi
exec 0< <(printf '%s' "$HOOK_INPUT")
_hook_sid=$(jq -r '.session_id // empty' <<<"$HOOK_INPUT" 2>/dev/null)
_hook_err=$(mktemp)
exec 3>&2 2>"$_hook_err"
_hook_log() {
  local rc=$? reason line
  exec 2>&3
  [ -s "$_hook_err" ] && cat "$_hook_err" >&2
  line="$(date +%FT%T) ${0##*/} exit=$rc sid=${_hook_sid:--}"
  if [ "$rc" = 2 ]; then
    reason=$(tr '\n' ' ' <"$_hook_err")
    line+=" reason=${reason:0:200}"
  fi
  echo "$line" >>"$HOME/.claude/hook-stats.log"
  rm -f "$_hook_err"
}
trap _hook_log EXIT
