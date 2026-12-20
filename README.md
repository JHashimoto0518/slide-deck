# slide-deck

登壇スライドを管理するリポジトリです。[Marp](https://marp.app/) を使って Markdown でスライドを作成しています。

This repository is for managing presentation slides. The slides are created in Markdown using [Marp](https://marp.app/).

My slides: https://speakerdeck.com/jhashimoto

スライドの作成には [Claude Code](https://code.claude.com/docs/ja/overview) を使っています。このリポジトリの Claude Code のスキルで、スライドのひな型作成から AWS 構成図の作成までを自動化しています。

The slides are created with [Claude Code](https://code.claude.com/docs/en/overview). The Claude Code skills in this repository automate everything from scaffolding a slide to drawing AWS architecture diagrams.

## 登壇実績

| 日付 | イベント | スライド | 動画 |
| --- | --- | --- | --- |
| 2026-05-23 | [JAWS-UG 栃木 オフライン #8 -ロゴお披露目回-](https://jawsug-tochigi.connpass.com/event/392882/) | [EdgeプロファイルでAWSアカウントを安全に使い分ける](https://speakerdeck.com/jhashimoto/edge-profile-aws/) | |
| 2026-06-19 | [JAWS-UG 群馬 #35](https://jawsug-gunma.connpass.com/event/396025/) | [ALBの疎通確認をWebサーバーなしでやる](https://speakerdeck.com/jhashimoto/alb-target-test) | |
| 2026-06-23 | [JAWS-UG東京 ランチタイムLT会 #36](https://jawsug.connpass.com/event/395046/) | [SteampipeとExcel Power QueryでAWS構成定義書の作成を自動化する](https://speakerdeck.com/jhashimoto/steampipe-powerquery-aws-configdoc) | [JAWS-UG東京 ランチタイムLT会 #36 - YouTube](https://www.youtube.com/watch?v=uoA83sV7eUw) |

## 登壇予定

| 日付 | イベント |
| --- | --- |

## 登壇先未定

| タイトル | スライド |
| --- | --- |
| MarpとClaude CodeでAWS構成図入りのスライド作成を自動化してみた | [marp-claude-code-aws-diagram.md](candidates/marp-claude-code-aws-diagram/marp-claude-code-aws-diagram.md) |

## ディレクトリ構成

```plain
slide-deck/
├── README.md              # 登壇実績・登壇予定・登壇先未定の一覧
├── YYYYMMDD-<group>/      # 登壇ごとのディレクトリ（スライド本体と images/）
├── candidates/<slug>/     # 登壇先未定のスライド（登壇が決まったらイベントのディレクトリに移す）
├── .claude/
│   ├── settings.json      # 有効にするプラグイン
│   └── skills/            # このリポジトリのスキル
└── .devcontainer/         # 開発コンテナの設定
```

## Claude Code のスキル

`.claude/skills/` に置いたスキルは、このリポジトリで Claude Code を起動すれば使えます。依頼に合うスキルを Claude Code が読み込みます。

| スキル | できること | 依頼の例 |
| --- | --- | --- |
| [new-slide](.claude/skills/new-slide/SKILL.md) | connpass の URL から、README の登壇予定への追記、テンプレートからのひな型作成、構成案や本文ドラフトの作成までを行う。登壇先未定のスライドを登壇に使う、取りやめになった登壇のスライドを登壇先未定に戻す、といった出し入れもできる | 「スライドを作りたい https://xxx.connpass.com/event/123456/」 |
| [aws-diagram](.claude/skills/aws-diagram/SKILL.md) | CDK / CloudFormation のコード、設計ドキュメント、会話での説明、テキストの図から、AWS 公式アイコンの構成図を SVG（求めに応じて PNG）で作る。claude.ai には zip でアップロードして使える | 「この CDK から構成図を作って」 |

あわせて、公式マーケットプレイスの次のプラグインを、プロジェクトスコープで有効にしています（`.claude/settings.json`）。

| プラグイン | 用途 |
| --- | --- |
| skill-creator | スキルを作る・直す |
| aws-core | AWS の各サービスに関する作業 |

## 開発環境

開発コンテナ（Dev Container）で、次のものが自動で入ります。リポジトリをクローンし、VS Code でコンテナを開けば使えます。

- Claude Code 本体と、上のプラグイン
- Marp CLI と、エクスポートに使う Google Chrome、日本語フォント
- VS Code の拡張機能 Marp for VS Code（プレビューとエクスポート）

設定の詳細は [.devcontainer/README.md](.devcontainer/README.md) を参照してください。

スライドを PDF にエクスポートするコマンドは次のとおりです。PPTX は `--pptx`、画像は `--images png` を指定します。

```bash
marp --allow-local-files <dir>/<slug>.md --pdf
```

## ライセンス

[MIT License](LICENSE)
