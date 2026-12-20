#!/usr/bin/env bash
# 登壇先未定のスライド（candidates/<slug>/）を、登壇が決まったイベントのディレクトリに移す。
# 使い方:
#   use-candidate.sh <candidate> <dir> <event> <url> <page_title> <date> [slot]
#     candidate  例: candidates/marp-claude-code-aws-diagram
#     dir 以降   scaffold.sh と同じ（dir、イベント名、connpass の URL、ページの <title>、開催日、発表枠）
# 行うこと:
#   - <candidate> を <dir> に git mv する
#   - スライドの [event] をイベント名にする（扉ページだけ発表枠を付ける）
#   - <dir>/README.md に connpass へのリンクを書く
#   - README.md の登壇先未定から行を消し、登壇予定に足す
# リポジトリのルートで実行すること。コミットはしない。
set -euo pipefail
source "$(dirname "$0")/lib.sh"

cand="${1%/}" dir="${2%/}" event="$3" url="$4" page_title="$5" date="$6" slot="${7:-}"
[[ -f README.md && -d "$cand" ]] || { echo "error: README.md または $cand が見つかりません（リポジトリのルートで実行してください）" >&2; exit 1; }
[[ ! -e "$dir" ]] || { echo "error: $dir は既に存在します" >&2; exit 1; }
slug="$(basename "$cand")"
[[ -f "$cand/$slug.md" ]] || { echo "error: $cand/$slug.md がありません" >&2; exit 1; }

git mv "$cand" "$dir"
rmdir candidates 2>/dev/null || true
fill_event "$dir/$slug.md" "$event" "$event${slot:+ $slot}"
printf '# README\n\n[%s](%s)\n' "$page_title" "$url" > "$dir/README.md"
git add "$dir/README.md"

remove_rows "($cand/$slug.md)"
add_schedule "$date" "$event" "$url"
echo "moved: $cand -> $dir"
