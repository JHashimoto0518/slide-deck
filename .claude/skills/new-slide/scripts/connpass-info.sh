#!/usr/bin/env bash
# connpass のイベントページから、スライド作成に必要な情報を取り出す。
# 使い方: connpass-info.sh <イベントURL>
# 出力（key=value 形式）:
#   url=        正規化したイベントURL（末尾スラッシュあり）
#   page_title= ページの <title>（例: "JAWS-UG 群馬 #35 - connpass"）
#   event=      イベント名（page_title から " - connpass" を除いたもの）
#   date=       開催日 YYYY-MM-DD
#   ymd=        開催日 YYYYMMDD（ディレクトリ名用）
#   group=      connpass のサブドメイン（例: jawsug-gunma）
set -euo pipefail

url="${1:?イベントURLを指定してください}"
url="${url%%\?*}"; url="${url%%#*}"; url="${url%/}/"

html="$(curl -fsSL -A "Mozilla/5.0" "$url")"

page_title="$(printf '%s' "$html" | grep -oE '<title>[^<]*</title>' | head -1 | sed -E 's#</?title>##g')"
event="${page_title% - connpass}"
date_raw="$(printf '%s' "$html" | grep -oE 'class="ymd">[0-9]{4}/[0-9]{2}/[0-9]{2}' | head -1 | grep -oE '[0-9]{4}/[0-9]{2}/[0-9]{2}')"
group="$(printf '%s' "$url" | sed -E 's#^https?://([^.]+)\.connpass\.com/.*#\1#')"

if [[ -z "$page_title" || -z "$date_raw" ]]; then
  echo "error: タイトルまたは開催日を取得できませんでした: $url" >&2
  exit 1
fi

echo "url=$url"
echo "page_title=$page_title"
echo "event=$event"
echo "date=${date_raw//\//-}"
echo "ymd=${date_raw//\//}"
echo "group=$group"
