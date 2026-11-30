#!/usr/bin/env bash
# スキル同梱のテンプレート（assets/slide.md）からイベントディレクトリとスライドのひな型を作り、
# README の登壇予定に追記する。
# 使い方:
#   scaffold.sh <dir> <slug> <title> <event> <url> <page_title> <date> [slot]
#     dir        例: 20261212-jawsug-tochigi
#     slug       スライドのファイル名（拡張子なし）。例: alb-target-test
#     title      スライドのタイトル（仮タイトルなら "[title]" を渡すと置換せずに残る）
#     event      イベント名（header と扉ページに入る）
#     url        connpass のイベントURL
#     page_title connpass ページの <title>（イベント README のリンク文字列）
#     date       開催日 YYYY-MM-DD（README の登壇予定の日付列）
#     slot       発表枠（例: "10分LT"）。指定すると扉ページのイベント名の後ろに付く
# リポジトリのルートで実行すること。既存ディレクトリは上書きしない。
set -euo pipefail

dir="$1" slug="$2" title="$3" event="$4" url="$5" page_title="$6" date="$7" slot="${8:-}"

template="$(cd "$(dirname "$0")/.." && pwd)/assets/slide.md"
[[ -f README.md && -f "$template" ]] || { echo "error: README.md またはテンプレートが見つかりません（リポジトリのルートで実行してください）" >&2; exit 1; }
[[ ! -e "$dir" ]] || { echo "error: $dir は既に存在します" >&2; exit 1; }

mkdir -p "$dir/images"
touch "$dir/images/.gitkeep"

# [title] / [event] を置換する。扉ページ（単独行の最初の [event]）だけ発表枠を付ける。
# 値は awk -v ではなく環境変数で渡す（-v だとバックスラッシュがエスケープとして解釈されるため）。
subtitle="$event${slot:+ $slot}"
T_TITLE="$title" T_EVENT="$event" T_SUBTITLE="$subtitle" awk '
  BEGIN { title = ENVIRON["T_TITLE"]; event = ENVIRON["T_EVENT"]; subtitle = ENVIRON["T_SUBTITLE"] }
  function rep(s, from, to,   i, out) {
    out = ""
    while ((i = index(s, from)) > 0) { out = out substr(s, 1, i - 1) to; s = substr(s, i + length(from)) }
    return out s
  }
  /^\[event\]$/ && !done { print subtitle; done = 1; next }
  { line = rep($0, "[title]", title); print rep(line, "[event]", event) }
' "$template" > "$dir/$slug.md"

printf '# README\n\n[%s](%s)\n' "$page_title" "$url" > "$dir/README.md"

# README の登壇予定に追記（同じURLが既にあれば何もしない）
if grep -qF "($url)" README.md; then
  echo "README.md: 既に記載済みのため追記しません"
else
  row="| $date | [$event]($url) |"
  T_ROW="$row" awk '
    BEGIN { row = ENVIRON["T_ROW"] }
    /^## 登壇予定/ { insec = 1 }
    insec && /^\|/ { intable = 1 }
    insec && intable && !/^\|/ { print row; added = 1; insec = 0 }
    { print }
    END { if (!added) print row }
  ' README.md > README.md.tmp && mv README.md.tmp README.md
  echo "README.md: 登壇予定に追記しました"
fi

echo "created: $dir/$slug.md"
