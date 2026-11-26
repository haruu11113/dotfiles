#!/bin/bash
# sway: 現在のワークスペースを 2x2 グリッドに並べる (.config/aerospace/layout-2x2.sh の sway 版)
# ウィンドウが 4 つ以上あれば先頭 4 つで 2x2、2〜3 個なら左カラムだけ縦に 2 段にする。
# 要件: jq

set -e

DIR=$(dirname "$(readlink -f "$0")")
MARK=_2x2

# フラットに戻す
"$DIR/flatten.sh"

WS=$(swaymsg -t get_workspaces | jq -r '.[] | select(.focused) | .name')
TREE=$(swaymsg -t get_tree)
IDS=($(jq -r --arg ws "$WS" '
  def leaves: if (.nodes | length) == 0 then .id else (.nodes[] | leaves) end;
  .. | objects | select(.type == "workspace" and .name == $ws) | .nodes[] | leaves
' <<<"$TREE" | head -4))
FOCUSED=$(jq -r 'first(.. | objects | select(.focused == true and .type == "con") | .id) // empty' <<<"$TREE")

COUNT=${#IDS[@]}

if [ "$COUNT" -lt 2 ]; then
    echo "2x2 レイアウトにはウィンドウが2つ以上必要です (現在: $COUNT)" >&2
    exit 1
fi

# $2 のウィンドウを $1 の下に入れて、縦 2 段のカラムにする
stack_below() {
    swaymsg -q "[con_id=$1] focus"
    swaymsg -q "splitv"
    swaymsg -q "[con_id=$1] mark --add $MARK"
    swaymsg -q "[con_id=$2] move container to mark $MARK"
    swaymsg -q "unmark $MARK"
}

# 左カラム [W1, W2]
stack_below "${IDS[0]}" "${IDS[1]}"

if [ "$COUNT" -ge 4 ]; then
    # 右カラム [W3, W4]
    stack_below "${IDS[2]}" "${IDS[3]}"
fi

[ -n "$FOCUSED" ] && swaymsg -q "[con_id=$FOCUSED] focus"
exit 0
