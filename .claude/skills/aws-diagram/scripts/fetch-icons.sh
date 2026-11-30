#!/usr/bin/env bash
# AWS Architecture Icons（公式）をダウンロードしてキャッシュに展開し、展開先のパスを出力する。
# キャッシュ済みなら何もしない。キャッシュは Git の外（既定: ~/.cache）に置く。
# 配布元: https://aws.amazon.com/architecture/icons/
# 新しいリリースに更新するときは VERSION と URL を書き換える。
set -euo pipefail

VERSION="07312026"
URL="https://d1.awsstatic.com/onedam/marketing-channels/website/public/shared/architecture-icon-release/Icon-package_07312026.5846e92413caa21490223536cc97f1269e44fa92.zip"

dir="${AWS_ICONS_CACHE:-${XDG_CACHE_HOME:-$HOME/.cache}/aws-architecture-icons}/$VERSION"

if [[ ! -f "$dir/.complete" ]]; then
  command -v unzip >/dev/null || { echo "error: unzip が必要です" >&2; exit 1; }
  rm -rf "$dir" && mkdir -p "$dir"
  tmp="$(mktemp -d)"
  trap 'rm -rf "$tmp"' EXIT
  curl -fsSL -o "$tmp/icons.zip" "$URL"
  # SVG だけを展開する（PNG と macOS のメタデータは不要）
  unzip -q "$tmp/icons.zip" '*.svg' -x '__MACOSX/*' -d "$dir"
  touch "$dir/.complete"
fi

echo "$dir"
