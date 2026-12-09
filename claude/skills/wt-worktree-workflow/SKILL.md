---
name: wt-worktree-workflow
description: 実装作業を行う際に wt コマンドで作業用の worktree・ブランチを作成し、実装完了後に base branch へマージして worktree・ブランチを削除する一連の手順。「実装用に worktree を切って」「wt で別ブランチに分離して作業して」「作業が終わったので base にマージして片付けて」「worktree を消して」のように、wt コマンドを使ってブランチ・worktree を分離して作業したいときに必ず使う。個人の作業手順であり、リポジトリ側の設定やドキュメントとしては管理しない。
---

# wt worktree workflow

`wt`（worktrunk）コマンドを使って、実装作業を現在の worktree から隔離した専用の worktree・ブランチで行い、完了後に base branch へ統合してから後片付け（worktree・ブランチ削除）まで行うための個人手順。

対象は `wt` コマンドがインストールされているリポジトリ全般。特定プロジェクトのルールではないため、そのリポジトリの `.claude/` 配下には書き込まない。

## 使うタイミング

- 現在の worktree に無関係な未コミット変更が既にあり、それを汚したくないとき
- 1つの調査・修正タスクを独立したブランチで完結させたいとき
- ユーザーから「wt で分離して」「worktree を作って実装して」のように明示的に指示されたとき

非自明な変更（3ステップ以上・設計判断を伴うもの）であれば、通常どおり計画モードでの合意を優先し、worktree の作成はその計画の一部として実行する。

## 手順

### 1. 作業用 worktree・ブランチの作成

```bash
wt switch -c <branch-name> --base <base-branch>
```

- `<base-branch>` は変更を統合したい先のブランチ（例: `develop/xxx`）
- `<branch-name>` はユーザーが指定した名前を使う。指定がなければ `<base-branch>-<作業内容を表す短い接尾辞>`（例: `develop/lot-coupon-fix-cc`）のように base branch 名にサフィックスを付けて提案し、ユーザーに確認する
- 実行すると新しい worktree のパスに `cwd` が切り替わる（pre-start hook で依存関係インストール等が走ることがある）
- 元の worktree にあった未コミット変更には一切影響しない（別ディレクトリなので独立している）

### 2. 新しい worktree で実装

以降の Read/Edit/Bash は、切り替わった新しい worktree のパス配下に対して行う。既存の対象プロジェクトのコーディング規約・レビュー手順にはそのまま従う。

### 3. コミット

ユーザーから明示的にコミットを指示された場合のみ実施する（無断でコミットしない、というグローバルな git 運用ルールを優先する）。

```bash
git add <対象ファイル>
git commit -m "$(cat <<'EOF'
<コミットメッセージ（プロジェクトの規約に従う）>

Co-Authored-By: Claude Sonnet 5 <noreply@anthropic.com>
EOF
)"
```

### 4. base branch へのマージと後片付け

ユーザーから明示的にマージ・削除を指示された場合のみ実施する。

**推奨: `wt merge` を使う方法（コミット済みの変更を素直に取り込みたい場合）**

作業中の worktree 内で実行する。squash や自動コミットは今回のコミットメッセージを壊すため、既にコミット済みの変更をそのまま取り込みたい場合は以下のオプションを使う。

```bash
wt merge <base-branch> --no-squash --no-commit --no-ff
```

- `--no-squash` / `--no-commit`: 手動でコミット済みの内容をそのまま使う（squash や再コミットをしない）
- `--no-ff`: マージコミットを作成する（履歴を残す）
- 作業ツリーがクリーンである必要がある（未コミット変更が残っていると失敗する）
- 成功すると base branch への fast-forward 反映・worktree とブランチの削除まで自動で行われる

**フォールバック: 手動で行う方法（`wt merge` が使えない・コンフリクトする場合）**

1. base branch 側の worktree に移動し、作業ツリーがクリーンであることを `git status` で確認する
2. `git merge --no-ff <branch-name> -m "..."` でマージコミットを作成する
3. `wt remove -D <branch-name>` で worktree とブランチを削除する
   - `wt remove <branch-name>` だけだと、`wt` 独自のマージ判定（base branch 以外を基準にしている場合がある）で「未マージ」と判定され、ブランチが消えずに残ることがある。`git merge-base --is-ancestor <branch-name> <base-branch>` で実際にマージ済みであることを確認できていれば `-D`（force-delete）を使って問題ない
   - `wt remove` は先に worktree のみを非同期で削除することがあるため、`wt remove -D` を再実行してブランチだけ削除する形になることもある（`No worktree found for branch ...` と出ても、続けて `Removed branch ...` と出れば正常）

### 5. 完了後の確認

- `git log --oneline -3`（base branch 側）でマージコミットが入っていること
- `git worktree list` / `git branch -a` で作業用ブランチ・worktree が残っていないこと

## 注意事項

- worktree・ブランチの削除は破壊的操作。マージ前に削除しない、マージ済みであることを確認してから `-D` を使う、ユーザーの明示的な指示なく先回りして削除しない。
- base branch 側の worktree に元々ユーザーの未コミット変更がある場合、それを巻き込まないよう `git status` で確認してからマージ・削除操作を行う。
