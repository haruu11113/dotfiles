#!/bin/bash
# sway: フォーカス中のワークスペースのタイル型ウィンドウを 1 段にフラットに並べ直す。
# (aerospace flatten-workspace-tree 相当)
#
# sway には flatten コマンドが無いので、いったん全部を一時ワークスペースへ逃がしてから
# 順番に戻すことで入れ子のコンテナを解消している。要件: jq

set -e

TMP_WS=__flatten

WS=$(swaymsg -t get_workspaces | jq -r '.[] | select(.focused) | .name')
TREE=$(swaymsg -t get_tree)

# ワークスペース内のタイル型ウィンドウ (floating は除く) を表示順に列挙
IDS=($(jq -r --arg ws "$WS" '
  def leaves: if (.nodes | length) == 0 then .id else (.nodes[] | leaves) end;
  .. | objects | select(.type == "workspace" and .name == $ws) | .nodes[] | leaves
' <<<"$TREE"))
FOCUSED=$(jq -r 'first(.. | objects | select(.focused == true and .type == "con") | .id) // empty' <<<"$TREE")

[ "${#IDS[@]}" -lt 2 ] && exit 0

for id in "${IDS[@]}"; do
    swaymsg -q "[con_id=$id] move container to workspace $TMP_WS"
done
# 元のワークスペースが空になって消えていても作り直されるように、明示的に戻る
swaymsg -q "workspace $WS"
for id in "${IDS[@]}"; do
    swaymsg -q "[con_id=$id] move container to workspace $WS"
    swaymsg -q "[con_id=$id] focus"
done
swaymsg -q "layout splith"

[ -n "$FOCUSED" ] && swaymsg -q "[con_id=$FOCUSED] focus"
exit 0
