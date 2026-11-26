#!/bin/bash
# sway: フォーカス中のウィンドウを、指定方向の隣のウィンドウと同じコンテナにまとめる。
# (aerospace join-with <left|down|up|right> 相当)
#
# 左右の相手とまとめるときは縦積み、上下の相手とまとめるときは横並びになる。
# 要件: jq

DIRECTION=$1
MARK=_join

case "$DIRECTION" in
    left|right) SPLIT=splitv ;;
    up|down)    SPLIT=splith ;;
    *) echo "usage: $0 <left|down|up|right>" >&2; exit 1 ;;
esac

focused_id() {
    swaymsg -t get_tree | jq -r 'first(.. | objects | select(.focused == true and .type == "con") | .id) // empty'
}

CUR=$(focused_id)
[ -z "$CUR" ] && exit 1

swaymsg -q "focus $DIRECTION"
TARGET=$(focused_id)

# その方向にウィンドウが無い
if [ -z "$TARGET" ] || [ "$TARGET" = "$CUR" ]; then
    exit 0
fi

swaymsg -q "$SPLIT"
swaymsg -q "[con_id=$TARGET] mark --add $MARK"
swaymsg -q "[con_id=$CUR] move container to mark $MARK"
swaymsg -q "unmark $MARK"
swaymsg -q "[con_id=$CUR] focus"
