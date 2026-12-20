#!/usr/bin/env bash
# 登壇が取りやめになったスライドを、登壇先未定のスライド（candidates/<slug>/）に移す。
# 使い方:
#   to-candidate.sh <dir>
#     dir  イベントのディレクトリ。例: 20261212-jawsug-tochigi（スライドの .md が 1 つだけ入っていること）
# 行うこと:
#   - <dir> を candidates/<slug>/ に git mv する（slug はスライドのファイル名）
#   - イベントへのリンクだけの <dir>/README.md を消す
#   - スライドのイベント名（header と扉ページ）を [event] に戻す
#   - README.md の登壇予定から行を消し、登壇先未定に足す
# リポジトリのルートで実行すること。コミットはしない。
set -euo pipefail
source "$(dirname "$0")/lib.sh"

dir="${1%/}"
[[ -f README.md && -d "$dir" ]] || { echo "error: README.md または $dir が見つかりません（リポジトリのルートで実行してください）" >&2; exit 1; }
mapfile -t slides < <(find "$dir" -maxdepth 1 -name '*.md' ! -name README.md)
[[ ${#slides[@]} -eq 1 ]] || { echo "error: $dir にスライドの .md が 1 つだけあるはずですが、${#slides[@]} 個あります" >&2; exit 1; }
slug="$(basename "${slides[0]}" .md)"
dest="candidates/$slug"
[[ ! -e "$dest" ]] || { echo "error: $dest は既に存在します" >&2; exit 1; }

# 登壇予定の行を探すための URL（イベントの README に書いたリンク）
url="$(sed -n 's/.*](\(http[^)]*\)).*/\1/p' "$dir/README.md" 2>/dev/null | head -1)"

mkdir -p candidates
git mv "$dir" "$dest"
[[ -f "$dest/README.md" ]] && git rm -qf "$dest/README.md"
clear_event "$dest/$slug.md"

[[ -n "$url" ]] && remove_rows "($url)"
add_undecided "$(slide_title "$dest/$slug.md")" "$dest/$slug.md"
echo "moved: $dir -> $dest"
