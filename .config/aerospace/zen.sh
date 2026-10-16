#!/bin/bash
# aerospace-zen.sh
# フォーカス中のウィンドウを floating にして画面中央に配置する（Zen モード）。
# もう一度実行すると tiling に戻す。
#
# 使い方: aerospace.toml に
#   alt-z = 'exec-and-forget bash ~/.config/aerospace/aerospace-zen.sh'
# 引数で幅・高さの割合を変えられる: aerospace-zen.sh 0.5 0.9
#
# 要件: macOS 標準の osascript のみ（追加インストール不要）。
#       初回のみ「AeroSpace が System Events を制御することを許可」のダイアログが出る。

A=/opt/homebrew/bin/aerospace
WIDTH_RATIO=${1:-0.60}   # 画面幅に対する割合
HEIGHT_RATIO=${2:-0.92}  # 画面高さに対する割合

IFS='|' read -r WID LAYOUT PID SCREEN <<<"$($A list-windows --focused \
  --format '%{window-id}|%{window-layout}|%{app-pid}|%{monitor-appkit-nsscreen-screens-id}')"
[ -z "$WID" ] && exit 1

# すでに floating なら tiling に戻して終了
if [ "$LAYOUT" = "floating" ]; then
  $A layout --window-id "$WID" tiling
  exit 0
fi

$A layout --window-id "$WID" floating
sleep 0.1

osascript -l JavaScript - "$SCREEN" "$PID" "$WIDTH_RATIO" "$HEIGHT_RATIO" <<'EOF'
ObjC.import("AppKit");
function run(argv) {
  const idx = parseInt(argv[0]) - 1;      // AeroSpace の screens-id は 1 始まり
  const pid = parseInt(argv[1]);
  const wr = parseFloat(argv[2]), hr = parseFloat(argv[3]);
  const screens = $.NSScreen.screens;
  const primaryH = screens.objectAtIndex(0).frame.size.height;
  const vf = screens.objectAtIndex(idx).visibleFrame;  // メニューバー/Dock を除いた領域
  const w = Math.round(vf.size.width * wr);
  const h = Math.round(vf.size.height * hr);
  const x = Math.round(vf.origin.x + (vf.size.width - w) / 2);
  // NSScreen は左下原点、System Events は左上原点なので変換する
  const yTop = Math.round(primaryH - (vf.origin.y + vf.size.height) + (vf.size.height - h) / 2);
  const se = Application("System Events");
  const proc = se.processes.whose({ unixId: pid })[0];
  const win = proc.windows[0];  // そのアプリの最前面ウィンドウ（= 直前にフォーカスしたもの）
  win.size = [w, h];
  win.position = [x, yTop];
}
EOF
