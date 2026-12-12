#!/bin/sh
herdr=${HERDR_BIN_PATH:-herdr}
[ -x "$herdr" ] || herdr=herdr

target=$("$herdr" agent list | jq -r '
  [.result.agents[] | select(.focused | not)] as $a
  | def oldest($s): [$a[] | select(.agent_status as $x | $s | index($x))] | sort_by(.state_change_seq) | .[0].pane_id;
    oldest(["blocked"]) // oldest(["done"]) // empty')

[ -n "$target" ] && "$herdr" agent focus "$target"
