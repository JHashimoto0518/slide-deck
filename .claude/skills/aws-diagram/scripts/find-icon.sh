#!/usr/bin/env bash
# Copyright (c) 2026 Junichi Hashimoto. MIT License（スキルのフォルダの LICENSE を参照）
# アイコン名を検索する。キーワードはすべて含むもの（大文字小文字は区別しない）を出力する。
# 使い方: find-icon.sh <キーワード>... 例: find-icon.sh ec2 / find-icon.sh load balancer
# 出力: アイコン名（埋め込み時の name 属性に使う）と種類
#   Arch_*_48  サービスアイコン（基本はこれを使う）
#   Res_*_48   リソースアイコン（EC2 インスタンス、S3 バケットなど、サービス内の個々のリソース）
#   *_32       グループアイコン（AWS Cloud、Region、VPC、サブネットなどの枠の左上に置く）
set -euo pipefail
[[ $# -gt 0 ]] || { echo "使い方: find-icon.sh <キーワード>..." >&2; exit 1; }

dir="$(bash "$(dirname "$0")/fetch-icons.sh")"

list="$(find "$dir" -name '*.svg' \( -path '*/Architecture-Service-Icons_*/*/48/*' -o -path '*/Architecture-Group-Icons_*/*' -o -name 'Res_*_48.svg' -o -name 'Res_*_48_Light.svg' \) -printf '%f\n' | sed 's/\.svg$//' | sort -u)"
for kw in "$@"; do
  list="$(printf '%s\n' "$list" | grep -iF -- "$kw" || true)"
done
[[ -n "$list" ]] || { echo "見つかりませんでした: $*" >&2; exit 1; }
printf '%s\n' "$list" | awk '
  /^Arch_/ { print $0 "\tサービス"; next }
  /^Res_/  { print $0 "\tリソース"; next }
           { print $0 "\tグループ" }'
