#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

# Claude Code 本体の導入・最新化
curl -fsSL https://claude.ai/install.sh | bash

CLAUDE="$HOME/.local/bin/claude"

# 公式マーケットプレイスを登録し、プラグインをプロジェクトスコープで導入する
# （導入時に .claude/settings.json の enabledPlugins へ有効化が書き込まれる）
"$CLAUDE" plugin marketplace add anthropics/claude-plugins-official
"$CLAUDE" plugin install skill-creator@claude-plugins-official --scope project
"$CLAUDE" plugin install aws-core@claude-plugins-official --scope project
