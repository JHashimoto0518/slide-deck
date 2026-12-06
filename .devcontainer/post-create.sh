#!/usr/bin/env bash
# コンテナ作成時に 1 回だけ実行する。
set -euo pipefail

# ~/.claude の volume は初回マウント時に root 所有になることがあるため、vscode 所有にそろえる
sudo mkdir -p "$HOME/.claude"
sudo chown -R "$(id -u):$(id -g)" "$HOME/.claude"

# Marp CLI で PDF / PPTX / 画像にエクスポートできるようにする
#   - nodejs, npm: Marp CLI の実行に使う
#   - fonts-noto-cjk: 日本語のフォント（ないと日本語が豆腐になる）
#   - Google Chrome: Marp CLI がエクスポートに使うブラウザ
sudo apt-get update
sudo apt-get install -y --no-install-recommends nodejs npm fonts-noto-cjk
deb="$(mktemp -d)/google-chrome-stable_current_amd64.deb"
curl -fsSL -o "$deb" https://dl.google.com/linux/direct/google-chrome-stable_current_amd64.deb
sudo apt-get install -y "$deb"
rm -f "$deb"
sudo npm install -g @marp-team/marp-cli
