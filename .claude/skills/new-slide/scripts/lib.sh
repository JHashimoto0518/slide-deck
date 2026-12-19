# new-slide のスクリプトで共通に使う関数。source して使う（リポジトリのルートで実行すること）。
# 値は awk -v ではなく環境変数で渡す（-v だとバックスラッシュがエスケープとして解釈されるため）。

# fill_event <スライド.md> <event> <subtitle>
#   front matter の header: [event] を event に、扉ページ（単独行の最初の [event]）を subtitle にする。
#   本文に説明として書いた [event] は置き換えない。
fill_event() {
  local file="$1" tmp
  tmp="$(mktemp)"
  T_EVENT="$2" T_SUBTITLE="$3" awk '
    BEGIN { event = ENVIRON["T_EVENT"]; subtitle = ENVIRON["T_SUBTITLE"] }
    /^header: \[event\]$/ && !h { print "header: " event; h = 1; next }
    /^\[event\]$/ && !d { print subtitle; d = 1; next }
    { print }
  ' "$file" > "$tmp" && mv "$tmp" "$file"
}

# clear_event <スライド.md>
#   fill_event の逆。header のイベント名と、扉ページのイベント名の行（発表枠付きでもよい）を [event] に戻す。
clear_event() {
  local file="$1" event tmp
  event="$(sed -n 's/^header: //p' "$file" | head -1)"
  [[ -n "$event" && "$event" != "[event]" ]] || return 0
  tmp="$(mktemp)"
  T_EVENT="$event" awk '
    BEGIN { event = ENVIRON["T_EVENT"] }
    /^header: / && !h { print "header: [event]"; h = 1; next }
    !d && (index($0, event) == 1) && !/^#/ { print "[event]"; d = 1; next }
    { print }
  ' "$file" > "$tmp" && mv "$tmp" "$file"
}

# slide_title <スライド.md>: front matter の title を出力する
slide_title() { sed -n 's/^title: //p' "$1" | head -1; }

# add_row <見出し> <ヘッダー行> <区切り行> <行>
#   README.md の「## 見出し」の表の末尾に 1 行足す。節がなければ README の末尾に作る。
add_row() {
  local tmp
  tmp="$(mktemp)"
  T_HEAD="## $1" T_COLS="$2" T_SEP="$3" T_ROW="$4" awk '
    BEGIN { head = ENVIRON["T_HEAD"]; cols = ENVIRON["T_COLS"]; sep = ENVIRON["T_SEP"]; row = ENVIRON["T_ROW"] }
    # 節の終わり（表の後の行、または次の見出し）で行を足す
    insec && intable && !/^\|/ { print row; added = 1; insec = 0 }
    insec && !intable && /^#/ { print cols; print sep; print row; print ""; added = 1; insec = 0 }
    $0 == head && !added { insec = 1 }
    insec && /^\|/ { intable = 1 }
    { print }
    END {
      if (added) exit
      if (insec) { if (!intable) { print cols; print sep } print row; exit }
      print ""; print head; print ""; print cols; print sep; print row
    }
  ' README.md > "$tmp" && mv "$tmp" README.md
}

# remove_rows <文字列>: README.md から、文字列を含む表の行を消す
remove_rows() {
  local tmp
  tmp="$(mktemp)"
  T_PAT="$1" awk 'BEGIN { p = ENVIRON["T_PAT"] } /^\|/ && index($0, p) { next } { print }' README.md > "$tmp" && mv "$tmp" README.md
}

# 登壇予定の表に 1 行足す（同じ URL がすでにあれば足さない）
add_schedule() {
  local date="$1" event="$2" url="$3"
  if grep -qF "($url)" README.md; then
    echo "README.md: 既に記載済みのため追記しません"
  else
    add_row "登壇予定" "| 日付 | イベント |" "| --- | --- |" "| $date | [$event]($url) |"
    echo "README.md: 登壇予定に追記しました"
  fi
}

# 登壇先未定の表に 1 行足す
add_undecided() {
  local title="$1" path="$2"
  add_row "登壇先未定" "| タイトル | スライド |" "| --- | --- |" "| $title | [$(basename "$path")]($path) |"
  echo "README.md: 登壇先未定に追記しました"
}
