#!/usr/bin/env bash
# Copyright (c) 2026 Junichi Hashimoto. MIT License（スキルのフォルダの LICENSE を参照）
# AWS Architecture Icons（公式）をキャッシュに展開し、展開先のパスを出力する。
# アイコンは再配布せず、利用者の環境で公式の配布物から取り出して使う。
#
# 使い方:
#   fetch-icons.sh          公式サイトからダウンロードする（キャッシュ済みなら何もしない）
#   fetch-icons.sh <zip>    利用者が用意したアイコンの zip（Icon package）を展開する
#
# ダウンロードできない環境（claude.ai のコード実行など、接続先が制限されている環境）では
# 終了コード 2 で終わる。そのときは利用者に zip を用意してもらい、2 つ目の使い方で展開する。
#
# 配布元: https://aws.amazon.com/architecture/icons/
# 新しいリリースに更新するときは VERSION と URL を書き換える。
set -euo pipefail

VERSION="07312026"
URL="https://d1.awsstatic.com/onedam/marketing-channels/website/public/shared/architecture-icon-release/Icon-package_07312026.5846e92413caa21490223536cc97f1269e44fa92.zip"
PAGE="https://aws.amazon.com/architecture/icons/"

base="${AWS_ICONS_CACHE:-${XDG_CACHE_HOME:-$HOME/.cache}/aws-architecture-icons}"
mkdir -p "$base"

# extract <zip> <展開先>: SVG だけを展開し、以後はこの展開先を使うように記録する
extract() {
  rm -rf "$2" && mkdir -p "$2"
  if command -v unzip >/dev/null; then
    # SVG だけを展開する（PNG は不要）。一致しない場合の警告は下の確認で扱う
    unzip -qq "$1" '*.svg' -d "$2" 2>/dev/null || true
    rm -rf "$2/__MACOSX"
  elif command -v python3 >/dev/null; then
    python3 - "$1" "$2" <<'PY'
import sys, zipfile
z = zipfile.ZipFile(sys.argv[1])
z.extractall(sys.argv[2], [n for n in z.namelist() if n.endswith('.svg') and not n.startswith('__MACOSX/')])
PY
  else
    echo "error: zip の展開には unzip か python3 が必要です" >&2; exit 1
  fi
  # grep -q で打ち切ると pipefail で失敗扱いになるため、find -quit で 1 件だけ探す
  if [[ -z "$(find "$2" -name 'Arch_*.svg' -print -quit)" ]]; then
    rm -rf "$2"
    echo "error: $1 に AWS のアイコン（Arch_*.svg）が見つかりません。$PAGE の「Icon package」の zip か確かめてください" >&2
    exit 1
  fi
  touch "$2/.complete"
  printf '%s\n' "$2" > "$base/current"
}

# 利用者が用意した zip を展開する
if [[ $# -ge 1 ]]; then
  [[ -f "$1" ]] || { echo "error: ファイルがありません: $1" >&2; exit 1; }
  dir="$base/local-$(basename "$1" .zip)"
  extract "$1" "$dir"
  echo "$dir"
  exit 0
fi

# 展開済みのものがあればそれを使う
if [[ -f "$base/current" ]]; then
  dir="$(cat "$base/current")"
  if [[ -f "$dir/.complete" ]]; then echo "$dir"; exit 0; fi
fi
dir="$base/$VERSION"
if [[ -f "$dir/.complete" ]]; then
  printf '%s\n' "$dir" > "$base/current"
  echo "$dir"; exit 0
fi

# 公式サイトからダウンロードする
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
if ! curl -fsSL --max-time 120 -o "$tmp/icons.zip" "$URL"; then
  cat >&2 <<EOF
error: アイコン一式をダウンロードできませんでした（接続先が制限されている可能性があります）。
利用者に次を頼んでください:
  1. $PAGE を開き、「Icon package」の zip をダウンロードする
  2. その zip をそのまま会話に添付する（展開しなくてよい）
添付されたら、次で展開する:
  fetch-icons.sh <添付された zip のパス>
EOF
  exit 2
fi
extract "$tmp/icons.zip" "$dir"
echo "$dir"
