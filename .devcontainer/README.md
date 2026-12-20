# devcontainer.json について

| 項目 | 役割 |
|---|---|
| `remoteUser` | コンテナ内で使うユーザーを `vscode` に固定する。ベースイメージの既定値と一致するが、`postCreateCommand` の `chown` 先が既定値の変更に暗黙に依存しないよう明示している |
| `mounts`(`/etc/localtime`) | ホストのタイムゾーンに追従させるための読み取り専用マウント |
| `mounts`(`/home/vscode/.claude`) | Claude Code の認証情報・設定・プラグインキャッシュ(`~/.claude`)を named volume で永続化し、コンテナを作り直しても消えないようにする。ボリューム名に `${devcontainerId}` を含めて、リポジトリ(プロジェクト)ごとに状態を分離している |
| `postCreateCommand` | `post-create.sh` を実行する。コンテナ作成時に 1 回だけ走る。<br>1. 上記 volume が初回マウント時に `root` 所有になる場合に備え、`~/.claude` を `vscode` 所有に揃える<br>2. Marp CLI でエクスポート（PDF / PPTX / 画像）できるように、Node.js、Marp CLI、Google Chrome、日本語フォント（`fonts-noto-cjk`）を入れる |
| `postStartCommand` | `post-start.sh` を実行する。コンテナ作成直後の初回起動でも以降の毎起動でも走り、何度実行しても結果は同じ。<br>1. `claude` 本体の導入・最新化<br>2. 公式マーケットプレイス `claude-plugins-official` の登録<br>3. `skill-creator` と `aws-core` をプロジェクトスコープで導入（`.claude/settings.json` の `enabledPlugins` に有効化が書き込まれる） |
| `customizations.vscode.extensions` | VS Code に拡張機能 [Marp for VS Code](https://marketplace.visualstudio.com/items?itemName=marp-team.marp-vscode)（`marp-team.marp-vscode`）を入れる。スライドのプレビューと、コマンドパレットの「Marp: Export Slide Deck...」からのエクスポートに使う。エクスポートには `post-create.sh` で入れた Chrome を使う |

詳細は Claude Code 公式ドキュメント「[開発コンテナ](https://code.claude.com/docs/ja/devcontainer#persist-authentication-and-settings-across-rebuilds)」を参照してください。
## スライドのエクスポート

```bash
marp --allow-local-files <dir>/<slug>.md --pdf
```

`--allow-local-files` は、`./images/` のローカル画像を PDF などに埋め込むために必要。PPTX は `--pptx`、画像は `--images png` を指定する。
