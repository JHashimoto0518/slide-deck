---
marp: true
title: MarpとClaude CodeでAWS構成図入りのスライド作成を自動化してみた
theme: default
header: JAWS-UG 栃木 オフライン # 11 -年末特別版-
paginate: true
style: |
  /* 総ページ数を出す */
  section::after {
    content: attr(data-marpit-pagination) " / " attr(data-marpit-pagination-total);
  }
---

# MarpとClaude Codeで<br>AWS構成図入りのスライド作成を自動化してみた

JAWS-UG 栃木 オフライン # 11 -年末特別版- 10分発表

---

# 発表者

- 橋本淳一
- フリーランスのクラウドエンジニア
- 現在の仕事はECサイトのインフラ運用
- ポートフォリオ: https://lapras.com/public/jhashimoto

---

# 前提: スライドは Markdown と Git で管理

- Marp: Markdown からスライドを作るツール
- 登壇ごとにディレクトリを作り、GitHub で管理
  ```plain
  slide-deck/
  ├── README.md                  # 登壇実績・登壇予定の一覧
  ├── 20260619-jawsug-gunma/
  │   ├── alb-target-test.md     # スライド本体
  │   └── images/
  └── 20260623-jawsug-tokyo/
  ```
- 発表後は Speaker Deck に公開

---

# 問題: 登壇のたびに同じ手作業がある

- README の「登壇予定」にイベントを追加
- テンプレートをコピーして、ディレクトリとファイルをリネーム
- `[title]` と `[event]` を置換
- そこから中身を書き始める

毎回同じ手順なのに、毎回手でやっている。

---

# Claude Code とは

- ターミナルで動く AI エージェント
- ファイルの読み書き、コマンドの実行まで自分で行う
- スキル: 作業手順をまとめた説明書。依頼に合うものを Claude が自分で読み込む
  - 今回の例: new-slide、aws-diagram（自作）
- プラグイン: スキルなどを配布できる形にまとめたもの
  - 今回の例: skill-creator（公式）

---

# やったこと

- 開発コンテナで、Claude Code とプラグインを自動で入れる
- skill-creator（公式プラグイン）にスキルを作らせる
  - new-slide: スライドのひな型〜本文まで
  - aws-diagram: AWS 構成図
- 使って見つけた直す点を、スキルに戻す

---

# 開発コンテナで環境ごと再現

<style scoped>
/* コードブロックのはみ出しを防ぐ */
pre { font-size: 0.6em; }
</style>

- リポジトリをクローンしてコンテナを起動するだけ
- コンテナ起動時に Claude Code 本体とプラグインを入れる
  ```bash
  # .devcontainer/post-start.sh（抜粋）
  curl -fsSL https://claude.ai/install.sh | bash

  claude plugin marketplace add anthropics/claude-plugins-official
  claude plugin install skill-creator@claude-plugins-official --scope project
  ```
- Marp CLI・Chrome・Marp for VS Code も入れる（書き出しとプレビュー）
- 自作のスキルは `.claude/skills/` に置くだけで、クローンした人も使える

---

# new-slide スキル: skill-creator に作らせる (1/4)

- やりたいことを伝えると、質問しながら SKILL.md を書いてくれる
- 必要ならスクリプトも作り、試しに動かして直す

伝えた要件（抜粋）:

```plain
・README の登壇予定に追加する
・テンプレートをコピーして、ディレクトリと slide.md をリネーム
・[title] と [event] を置換する
・利用者への質問は、できる限り選択肢から選ぶ形にする
```

---

# new-slide スキル: 手作業を自動化する (2/4)

- connpass の URL から、README 追記・ひな型作成まで
- 「ひな型まで / 構成案まで / 本文ドラフトまで」を毎回選べる
- 作業ブランチを切る
  ```plain
  .claude/skills/new-slide/
  ├── SKILL.md              # 手順書
  ├── assets/slide.md       # テンプレート
  └── scripts/
      ├── connpass-info.sh  # イベント名と開催日を取得
      └── scaffold.sh       # コピー・置換・README 追記
  ```

---

# new-slide スキル: 質問は選択肢で答える (3/4)

- 自由入力ではなく、選択肢から選ぶ
- 入力が必要な項目も、候補＋テキスト入力の形にする

![h:360](./images/skill-question.png)

---

# new-slide スキル: 決まった処理はスクリプトにする (4/4)

- コピー・置換・README 追記はシェルスクリプト
- 構成や文章は Claude が考える
- 毎回同じ結果がほしい部分は、AI に任せない
  ```bash
  scaffold.sh 20261212-jawsug-tochigi marp-claude-code-aws-diagram \
    'MarpとClaude CodeでAWS構成図入りのスライド作成を自動化してみた' ...
  ```

---

# aws-diagram スキル: CDK から構成図を作る (1/5)

- これも skill-creator に作らせた
- AWS 公式アイコンの構成図を SVG で出力
- 情報源は 3 種類
  - IaC のコード（CDK / CloudFormation）
  - 会話での説明（「ALB の後ろに EC2 が 2 台」など）
  - スライド内のテキスト図（コードブロックの矢印図）
- アイコンは図に埋め込むので、SVG 1 つでどこでも表示できる

---

# aws-diagram スキル: 質問と下書き (2/5)

- 入力にないことは推測せず、選択肢で聞く（リージョン・AZ、比率、経路）
- アイコンなしの下書きで配置を決めてから清書する

![h:380](./images/cdk-ec2-draft.svg)

---

# aws-diagram スキル: CDK から構成図を作る (3/5)

- VPC とサブネットの定義から、AZ とサブネットの枠を描く
  ```ts
  // 20260623-jawsug-tokyo/iac/cdk-ec2/lib/cdk-ec2-stack.ts（抜粋）
  const vpc = new ec2.Vpc(this, 'Vpc', {
    ipAddresses: ec2.IpAddresses.cidr('172.16.0.0/16'),
    maxAzs: 2,
    subnetConfiguration: [
      { cidrMask: 24, name: 'Public', subnetType: ec2.SubnetType.PUBLIC },
      { cidrMask: 24, name: 'Private', subnetType: ec2.SubnetType.PRIVATE_ISOLATED },
    ],
  });
  ```

---

# aws-diagram スキル: CDK から構成図を作る (4/5)

![w:900](./images/cdk-ec2.svg)

---

# aws-diagram スキル: claude.ai で使って直す (5/5)

- claude.ai にスキルの zip をアップロードして使う
- 使って気づいたことを、Markdown にまとめて持ち帰る
- Claude Code で SKILL.md を直し、版を上げる（1.0.0 → 1.2.0）
- 前のページの構成図も、claude.ai で 1.2.0 を使って作った

---

# このスライドもスキルで作った (1/2)

- new-slide でひな型から本文ドラフトまで
- 構成図も aws-diagram で作成
- 人が手を入れたところ
  - タイトルと、話す内容の取捨選択
  - 構成図の見た目の確認
  - 質問画面のスクリーンショットの撮影

---

# このスライドもスキルで作った: 指摘を戻す (2/2)

- Claude が全ページを PNG に書き出して、見た目を確かめる
- 指摘を直したら、ほかのスライドでも使えるものを SKILL.md に足す
  - 見出し → 「トピック: 小見出し (n/m)」にそろえる
  - はみ出し → ページを分ける
  - タイトルの折り返し → 意味の切れ目で改行する
  - コードブロック → 箇条書きの項目の下にインデントする

---

# まとめ

- 手作業の手順はスキルにできる
- スキルはリポジトリに置けば、クローンした人全員が使える
- 開発コンテナで、プラグインまで含めて環境を再現できる
- 使って直す往復で、スキルが育つ

---

# 参考

- slide-deck（このスライドとスキルのリポジトリ）
  https://github.com/JHashimoto0518/slide-deck
- Marp
  https://marp.app/
- Claude Code: スキル
  https://code.claude.com/docs/ja/skills
- skill-creator（公式プラグイン）
  https://github.com/anthropics/claude-plugins-official/tree/main/plugins/skill-creator

---

# ありがとうございました
