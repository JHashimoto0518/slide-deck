#!/usr/bin/env bash
# Copyright (c) 2026 Junichi Hashimoto. MIT License（スキルのフォルダの LICENSE を参照）
# 構成図 SVG の中の <aws-icon .../> を、公式アイコンの SVG そのものに置き換える（上書き）。
# 置き換え後の SVG は外部ファイルを参照しないので、どの環境でもそのまま表示できる。
#
# 書き方（1 行に 1 つ）:
#   <aws-icon name="Arch_Amazon-EC2_48" x="100" y="200" size="48"/>
# 置き換え後:
#   <svg data-aws-icon="Arch_Amazon-EC2_48" x="100" y="200" width="48" height="48" viewBox="...">...</svg>
# 位置を変えるときは、置き換え後の <svg> の x / y をそのまま書き換えてよい。
#
# 使い方: embed-icons.sh <構成図.svg>
set -euo pipefail

file="${1:?構成図の SVG ファイルを指定してください}"
dir="$(bash "$(dirname "$0")/fetch-icons.sh")"

attr() { # attr <要素の文字列> <属性名>
  printf '%s' "$1" | grep -oE "[[:space:]]$2=\"[^\"]*\"" | head -1 | sed -E 's/^[[:space:]][^=]+="(.*)"$/\1/'
}

out="$(mktemp)"
trap 'rm -f "$out"' EXIT
n=0 missing=0
while IFS= read -r line || [[ -n "$line" ]]; do
  if [[ "$line" =~ \<aws-icon[[:space:]][^\>]*/\> ]]; then
    tag="${BASH_REMATCH[0]}"
    name="$(attr "$tag" name)" x="$(attr "$tag" x)" y="$(attr "$tag" y)" size="$(attr "$tag" size)"
    icon="$(find "$dir" -name "$name.svg" -print -quit)"
    if [[ -z "$name" || -z "$icon" ]]; then
      echo "error: アイコンが見つかりません: ${name:-（name 属性なし）}" >&2
      missing=1; printf '%s\n' "$line" >> "$out"; continue
    fi
    n=$((n + 1))
    indent="${line%%<*}"
    viewbox="$(grep -oE '<svg[^>]*>' "$icon" | head -1 | grep -oE 'viewBox="[^"]*"')"
    # 埋め込みごとに ID へ接頭辞を付け、複数のアイコン間で ID が衝突しないようにする
    p="i${n}-"
    {
      printf '%s<svg data-aws-icon="%s" x="%s" y="%s" width="%s" height="%s" %s>\n' \
        "$indent" "$name" "${x:-0}" "${y:-0}" "${size:-48}" "${size:-48}" "$viewbox"
      sed -e '/<?xml/d' -e '/<title>/d' -e '0,/<svg[^>]*>/{/<svg[^>]*>/d}' -e '$s#</svg>[[:space:]]*$##' "$icon" \
        | sed -E -e "s/ id=\"/ id=\"$p/g" -e "s/url\(#/url(#$p/g" -e "s/href=\"#/href=\"#$p/g" \
        | sed -e '/^[[:space:]]*$/d' -e "s/^/$indent  /"
      printf '%s</svg>\n' "$indent"
    } >> "$out"
  else
    printf '%s\n' "$line" >> "$out"
  fi
done < "$file"

[[ $missing -eq 0 ]] || { echo "一部のアイコンを置き換えられませんでした（ファイルは変更していません）" >&2; exit 1; }
cp "$out" "$file"
echo "$file: $n 個のアイコンを埋め込みました"
