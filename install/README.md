# install

新しいマシンに必要なツールを入れるスクリプト。

## 使い方

まとめて実行する。

```sh
sh install/all.sh
```

どのディレクトリから実行してもよい。途中で失敗したらそこで止まる。
どのスクリプトも、何度実行しても同じ結果になる（インストール済みのものは飛ばす）。

`symlink.sh` より**先に**実行すること（下の「注意」を参照）。

## スクリプト

`all.sh` は次の順に実行する。前のスクリプトで入るものに後のスクリプトが依存しているので、個別に実行するときもこの順にする。

| 順 | スクリプト | 内容 |
|---|---|---|
| 1 | `brew.sh` | Homebrew をインストールし、`Brewfile` のパッケージを入れる |
| 2 | `pnpm.sh` | pnpm を `~/Library/pnpm` にインストールし、グローバルパッケージ（ccstatusline）を最新版で入れる |
| 3 | `claude_code.sh` | Claude Code（ネイティブ版）を `~/.local/bin` にインストールする |
| 4 | `claude_statusline.sh` | `~/.claude/settings.json` の `statusLine` に ccstatusline を設定する。jq（`Brewfile`）と ccstatusline（`pnpm.sh`）が必要 |

## グローバルパッケージを増やす

`pnpm.sh` の末尾の `pnpm add -g` に書き足す。

## 注意

- pnpm のインストーラーは `~/.zshrc` を書き換え、シンボリックリンクを普通のファイルに置き換えてしまう。
  `symlink.sh` を先に実行した場合は、`install/` の実行後に差分を `.zshrc` に取り込んでから `symlink.sh` を実行し直す。
- Homebrew は Apple Silicon（`/opt/homebrew`）を前提にしている。
