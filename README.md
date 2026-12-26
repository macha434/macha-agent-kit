# macha-agent-kit

AI エージェント（Claude Code、Codex CLI、GitHub Copilot CLI）で使う、個人スキルと共通指示を管理するリポジトリ。

## 仕組み

```
macha-agent-kit
├─ plugins/macha-agent-kit/skills/  ── プラグインとして導入 ──┐
└─ instructions/common.md           ── スクリプトでコピー  ──┴→ 各エージェント
```

共通指示をスクリプトで配るのは、プラグインに入れた指示ファイルは常時読み込まれないためである。

## スキル

| スキル | 使う場面 |
| --- | --- |
| `japanese-writing` | 日本語文章の作成と推敲 |
| `tech-article` | Qiita、Zenn の技術記事の作成と保存 |
| `findings-report` | 調査結果や対応方針の報告文 |
| `change-proposal` | 変更前の修正案の提示 |
| `change-summary` | 変更後の変更点の説明 |
| `adr` | 設計や開発の決定の記録 |
| `docs-structure` | docs のディレクトリ構成の作成と整理 |
| `requirements-writing` | 要件定義書の作成と修正 |
| `design-writing` | 設計書の作成と修正 |
| `skill-improvement` | 会話を元にしたスキルと共通指示の改善 |
| `kit-sync` | main との差分の持ち帰りと取り込み |

各スキルの手順と判断基準は `SKILL.md` にまとめている。別のファイルに分けると、読み込みが権限で止まり基準が使われないことがある。複数のスキルで同じにする節（文書の基準、文章共通の基準、導入先の更新）は `shared/` で直し、`bash scripts/sync-shared.sh` で各 `SKILL.md` に書き込む。ずれは `bash scripts/check.sh` で確かめる。

## 導入

### スキル

Claude Code:

```sh
claude plugin marketplace add macha434/macha-agent-kit
claude plugin install macha-agent-kit@macha434-agent-kit
```

Codex CLI（実機では未確認）:

```sh
codex plugin marketplace add macha434/macha-agent-kit
codex plugin add macha-agent-kit@macha434-agent-kit
```

GitHub Copilot CLI（実機では未確認）:

```sh
copilot plugin marketplace add macha434/macha-agent-kit
copilot plugin install macha-agent-kit@macha434-agent-kit
```

### 共通指示

clone して、まず dry-run で書き込み先を確認する。

```sh
git clone https://github.com/macha434/macha-agent-kit.git
cd macha-agent-kit
```

| シェル | 確認 | 実行 |
| --- | --- | --- |
| bash（Linux、macOS、WSL、Git Bash） | `bash scripts/install-instructions.sh --dry-run` | `bash scripts/install-instructions.sh` |
| PowerShell | `pwsh -File scripts/install-instructions.ps1 -DryRun` | `pwsh -File scripts/install-instructions.ps1` |

末尾に `claude`、`codex`、`copilot` を付けると、対象を絞れる。

| 対象 | 書き込み先 |
| --- | --- |
| claude | `~/.claude/AGENTS.md`。`~/.claude/CLAUDE.md` に `@AGENTS.md` を追記する（`@~/.claude/AGENTS.md` があれば追記しない） |
| codex | `~/.codex/AGENTS.md`（同じフォルダの `AGENTS.override.md` が空でなければ読まれない） |
| copilot | `~/.copilot/copilot-instructions.md` |

書き込み先は共通指示の内容で**置き換わる**。内容が違う既存ファイルは `.bak-<日時>` に退避する。

WSL と Windows はホームが別なので、両方で使う場合はそれぞれで実行する。

## 更新

編集は clone で行う。導入先のコピーは更新で消えるので直接編集しない。

`skill-improvement` と `kit-sync` は、コマンドがありプラグインや共通指示を導入済みのエージェントだけを更新し、導入先のファイルを比較して反映を確かめる。手動で更新する場合は次のとおり。

### スキル

Claude Code（反映は次のセッションから）:

```sh
claude plugin marketplace update macha434-agent-kit
claude plugin update macha-agent-kit@macha434-agent-kit
```

Claude Code 用の `plugin.json` には `version` を書いていない。commit が新しい版になるので、番号を上げる作業は要らない。手元のフォルダを marketplace にした場合は、そのフォルダを直接読むことがある（`claude plugin list --json` の `readFromFolder`）。

Codex CLI（実機では未確認）:

```sh
codex plugin marketplace upgrade macha434-agent-kit
codex plugin add macha-agent-kit@macha434-agent-kit
```

`upgrade` は Git の marketplace の取得内容を更新するもので、導入済みのプラグインは `add` し直す。手元のフォルダから導入した場合は `add` だけを実行する。無効にしたプラグインは `add` で有効に戻る。`plugins/` の変更を push するときは、Codex 用の `plugin.json` の `version` も上げる。

GitHub Copilot CLI（実機では未確認）:

```sh
copilot plugin marketplace update macha434-agent-kit
copilot plugin update macha-agent-kit
```

手元のフォルダから導入した場合は、フォルダを直接読むので上のコマンドは要らない。

### 共通指示

```sh
git pull
bash scripts/install-instructions.sh claude
```

末尾は導入しているエージェント名にする（省くと、設定フォルダがあるエージェントすべてに書き込む）。PowerShell では `pwsh -File scripts/install-instructions.ps1 claude` を使う。

## 社用 PC（push しない）

GitHub は読み取りだけに使い、直した内容は別の PC で手入力して main に入れる。

```
社用 PC: clone を直す → main との差分 → 短いプロンプト
                                          ↓ 手入力
別の PC: skill-improvement で反映 → push → main
                                          ↓
社用 PC: main を取り込む（未反映の分は残す）
```

導入（clone したフォルダを marketplace にする）:

```sh
git clone https://github.com/macha434/macha-agent-kit.git
cd macha-agent-kit
git remote set-url --push origin DISABLED
claude plugin marketplace add ./
claude plugin install macha-agent-kit@macha434-agent-kit
```

GitHub から直接導入済みの場合は、先に下の「削除」を実行する。共通指示は、同じ clone で「共通指示」のスクリプトを実行する。

使い方:

| したいこと | 頼み方の例 |
| --- | --- |
| 手元を直す | 「このやり取りをスキルに反映して」 |
| 持ち帰る | 「main との差分を確認して、持ち帰り用のプロンプトを出して」 |
| 取り込む | 「main を取り込んで」 |

取り込みは main を取得できないと中止する。差分の確認は、古い情報との比較であることを示して続けられる。取り込みは、追跡中のファイルに commit していない変更があると中止する（commit してから頼み直す）。未追跡ファイルは対象にせず、そのまま残す。clone の外で組み立てて退避ブランチと照合し、照合が通り、clone のブランチと commit が開始時のままで未 commit の変更がなければ clone を動かす。

手元の変更は commit すると導入先に反映できる（push はしない）。持ち帰る内容に、社内の固有名詞や個人情報を含めない。社外で入力してよいかは、会社のルールで確認する。

## 削除

```sh
claude plugin uninstall macha-agent-kit@macha434-agent-kit
claude plugin marketplace remove macha434-agent-kit
```

共通指示は、退避した `.bak-<日時>` を元の名前に戻す。

## 開発

```sh
claude plugin validate .
claude plugin validate plugins/macha-agent-kit
bash scripts/check.sh
```

## 今後

- 使いながら出た指摘は、`skill-improvement` で反映する。
