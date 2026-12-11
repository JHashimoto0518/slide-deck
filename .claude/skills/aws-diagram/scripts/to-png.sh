#!/usr/bin/env bash
# Copyright (c) 2026 Junichi Hashimoto. MIT License（スキルのフォルダの LICENSE を参照）
# アイコンを埋め込んだ構成図 SVG を PNG に変換する。PNG は SVG と同じ場所に、拡張子だけ変えて書き出す。
#
# 使い方:
#   to-png.sh <構成図.svg> [倍率]     倍率は省略すると 1（SVG と同じ大きさ。1280x720 の図なら 1280x720）
#
# 変換には、使えるものを次の順で使う。
#   1. rsvg-convert  2. Python の cairosvg  3. Chrome / Chromium（ヘッドレス）
#   4. どれもなければ cairosvg を pip で入れて使う
# 日本語のフォントがなければ、Noto Sans JP を GitHub から取ってきて入れる（文字化けを防ぐため）。
set -euo pipefail

[[ $# -ge 1 && -f "$1" ]] || { echo "使い方: $0 <構成図.svg> [倍率]" >&2; exit 1; }
svg="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"
scale="${2:-1}"
png="${svg%.svg}.png"

if grep -q '<aws-icon' "$svg"; then
  echo "error: <aws-icon> が残っています。先に embed-icons.sh でアイコンを埋め込んでください" >&2
  exit 1
fi

# ルートの viewBox から図の大きさを読む
read -r vw vh < <(python3 - "$svg" <<'PY'
import re, sys
head = open(sys.argv[1], encoding='utf-8').read(4096)
m = re.search(r'<svg\b[^>]*\bviewBox="\s*[-\d.]+[\s,]+[-\d.]+[\s,]+([\d.]+)[\s,]+([\d.]+)\s*"', head)
if not m:
    sys.exit("error: ルートの <svg> に viewBox がありません")
print(round(float(m.group(1))), round(float(m.group(2))))
PY
)
ow=$(python3 -c "print(round($vw * $scale))")
oh=$(python3 -c "print(round($vh * $scale))")

# 日本語のフォントを用意する
if command -v fc-list >/dev/null; then
  if [[ -z "$(fc-list :lang=ja family)" ]]; then
    fontdir="$HOME/.local/share/fonts/noto-sans-jp"
    mkdir -p "$fontdir"
    base="https://github.com/notofonts/noto-cjk/raw/main/Sans/SubsetOTF/JP"
    for w in Regular Bold; do
      curl -fsSL --max-time 120 -o "$fontdir/NotoSansJP-$w.otf" "$base/NotoSansJP-$w.otf" \
        || { echo "error: 日本語のフォントがなく、Noto Sans JP も取得できませんでした（文字が化けるため中止します）" >&2; exit 3; }
    done
    fc-cache -f "$fontdir" >/dev/null
    echo "日本語のフォント（Noto Sans JP）を入れました: $fontdir" >&2
  fi
else
  echo "warning: fontconfig がないため、日本語のフォントがあるか確かめられません" >&2
fi

# cairosvg は font-family に並べた複数の候補を読めず、日本語が化ける。
# 日本語のフォントを 1 つだけ指定した写しを作って変換する。
cairosvg_png() {
  local family=""
  command -v fc-match >/dev/null && family="$(fc-match -f '%{family[0]}' ':lang=ja')"
  python3 - "$svg" "$png" "$ow" "$oh" "${family:-sans-serif}" <<'PY'
import re, sys, cairosvg
svg, png, ow, oh, family = sys.argv[1:6]
data = open(svg, encoding='utf-8').read()
data = re.sub(r'font-family="[^"]*"', f'font-family="{family}"', data)
cairosvg.svg2png(bytestring=data.encode('utf-8'), write_to=png,
                 output_width=int(ow), output_height=int(oh),
                 background_color='white')
PY
}

chrome=""
for c in google-chrome-stable google-chrome chromium chromium-browser; do
  if command -v "$c" >/dev/null; then chrome="$c"; break; fi
done

if command -v rsvg-convert >/dev/null; then
  rsvg-convert -w "$ow" -h "$oh" -b white -o "$png" "$svg"
elif python3 -c 'import cairosvg' 2>/dev/null; then
  cairosvg_png
elif [[ -n "$chrome" ]]; then
  tmp="$(mktemp -d)"
  trap 'rm -rf "$tmp"' EXIT
  timeout 60 "$chrome" --headless --no-sandbox --disable-gpu --hide-scrollbars \
    --user-data-dir="$tmp" --default-background-color=FFFFFFFF \
    --window-size="$vw,$vh" --force-device-scale-factor="$scale" \
    --screenshot="$png" "file://$svg" >/dev/null 2>&1
else
  python3 -m pip install -q cairosvg 2>/dev/null \
    || python3 -m pip install -q --user --break-system-packages cairosvg \
    || { echo "error: PNG に変換する手段がありません（rsvg-convert、cairosvg、Chrome のどれも使えません）" >&2; exit 1; }
  cairosvg_png
fi

[[ -s "$png" ]] || { echo "error: PNG を書き出せませんでした" >&2; exit 1; }
echo "$png"
