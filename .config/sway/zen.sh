#!/bin/bash
# sway: フォーカス中のウィンドウを floating にして画面中央に配置する（Zen モード）。
# もう一度実行すると tiling に戻す。(.config/aerospace/zen.sh の sway 版)
#
# 引数で幅・高さの割合を変えられる: zen.sh 0.5 0.9
# 要件: jq

WIDTH_RATIO=${1:-0.60}   # 画面幅に対する割合
HEIGHT_RATIO=${2:-0.99}  # 画面高さに対する割合

TYPE=$(swaymsg -t get_tree | jq -r 'first(.. | objects | select(.focused == true) | .type) // empty')

case "$TYPE" in
    floating_con)
        # すでに floating なら tiling に戻して終了
        swaymsg -q "floating disable"
        exit 0
        ;;
    con) ;;
    *)
        # ウィンドウにフォーカスが無い (空のワークスペースなど)
        exit 1
        ;;
esac

W=$(awk -v r="$WIDTH_RATIO" 'BEGIN { printf "%d", r * 100 }')
H=$(awk -v r="$HEIGHT_RATIO" 'BEGIN { printf "%d", r * 100 }')

swaymsg -q "floating enable, resize set width $W ppt height $H ppt, move position center"
