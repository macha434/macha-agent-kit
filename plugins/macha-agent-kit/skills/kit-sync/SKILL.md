---
name: kit-sync
description: macha-agent-kit の手元の clone と GitHub の main の差分を扱う。手元の改善を別の PC で手入力するための短いプロンプトにするとき、main の更新を手元に取り込むときに使う。「main との差分を確認して」「持ち帰り用のプロンプトを出して」「main を取り込んで」などが合図。スキルや共通指示の中身を直すのは skill-improvement を使う。
---

# main との差分の持ち帰りと取り込み

push できない PC（社用 PC など）で直した内容を、別の PC を通して main に入れ、また取り込む。

## 共通の決まり

- push しない。指示されても、push できる PC かを先に確かめる。
- clone の場所: 今の作業フォルダ → 手元のフォルダから導入している `macha434-agent-kit` の場所（下の「導入先の更新」の一覧で調べる） → 利用者に聞く。`instructions/common.md` と `plugins/macha-agent-kit/` があるフォルダが clone。Git から導入した導入先のコピーは clone ではない。
- 始める前に `git fetch origin` で main を最新にする。失敗した場合は次のとおり。
  - 取り込み: 中止する。何も変更せず、失敗の内容を伝える。
  - 持ち帰り（差分の確認だけ）: 続けてよい。古い情報との比較であることを、`git log -1 --format="%h %cs" origin/main` の commit と日付を添えて明示する。

## 持ち帰り（差分の確認）

1. 手元で足した内容を出す: `git diff $(git merge-base HEAD origin/main)`。commit していない変更も含まれる。新しいファイルは `git status --porcelain` で確かめる。
2. origin/main に同じ意味の記述があるものは、反映済みとして除く。
3. 残りを、何が追加・変更・削除されたかの一覧で示す。
4. 下の形で、手入力用のプロンプトをコードブロックで出す。

```
macha-agent-kit に反映して
- japanese-writing 追加: 日付には曜日を付ける
```

- 1件を1行にする。手で打てるように短くし、意味が変わる省略はしない。
- 対象はスキル名か `common`。文章を作る3スキル共通の基準は `文章共通`。
- `追加` `変更` `削除` を書く。変更と削除は、どの記述かが分かる言葉を入れる。
- 社内の固有名詞、顧客名、URL、個人情報は入れない。言い換えた箇所と、外した項目は、プロンプトの外で知らせる。
- 特定の取引先や案件だけに当てはまる決まりは、言い換えずに外し、手元だけに残すと伝える。
- 社外で入力してよい内容かは利用者が判断する。そのことを一言添える。

## 取り込み（main の反映）

1. `git fetch origin` に失敗したら中止する。
2. clone の状態を記録する。手順4の承認まで、`git add` も commit もしない。
   - ブランチ名: `git symbolic-ref --short HEAD`（ブランチにいなければ中止）
   - commit: `git rev-parse HEAD` と `git rev-parse origin/main`
   - 変更の一覧: `git -c core.quotePath=false status --porcelain --untracked-files=all`
   - 内容: 一覧の各ファイルの `git hash-object -- <ファイル>`（削除されたファイルは「削除」と記録する）。一覧の表示は、変更済みや未追跡のファイルの中身がさらに変わっても同じになる
   - stage した内容: `git ls-files -s`
3. 手元の変更を1件ずつ、追加・変更・削除の別を付けて、次の3つに分ける。対象は `git diff $(git merge-base HEAD origin/main)`（commit していない追跡中の変更も含む）と、未追跡ファイルの中身。

   | 分類 | 基準 |
   |---|---|
   | 反映済み | origin/main に同じ意味の内容がある（削除は main でも消えている）。文言が違っても意味が同じなら反映済み。迷うものは未反映 |
   | 未反映 | main に無い |
   | 手元限定 | この PC だけに残すもの（特定の取引先や案件向けの決まりなど） |

4. 一覧と、commit していないファイル（追跡中の変更と未追跡を分ける）を示し、どのファイルを commit に含めるかと、main に合わせてよいかを聞く。承認を待つ。
   - 未追跡ファイルは、承認されたものだけを含める。含めないものは触らずに残し、取り込みの対象からも外す。
   - 追跡中の変更を含めないと言われたら中止する。利用者が退避した後に手順1から行う。
   - `git diff --name-only` と `git diff --cached --name-only` の両方に出るファイルは、stage した内容も示す。commit されるのは作業ツリーの内容なので、stage した方を残したい場合は中止し、利用者が整理した後に手順1から行う。
5. 手順2の記録を同じコマンドで取り直す。1つでも違えば、commit せずに手順2からやり直し、一覧を示し直して承認を取り直す。含めるファイルがあれば、未追跡のものだけ `git add -- <ファイル>` してから、`git commit -m <内容> -- <ファイル>`（削除や改名は元のパスも指定する）で commit する。`git add -A` と `git add .` は使わない。commit した後、含めた各ファイルの `git rev-parse HEAD:<ファイル>` が記録した内容と同じことを確かめ、違えば中止して伝える。
6. 退避ブランチを作る: `git branch backup/<日時>`。`git rev-parse` で HEAD と同じ commit を指すことを確かめる。
7. clone の外の一時フォルダに作業フォルダを作る: `git worktree add --detach <一時フォルダ> <手順2の origin/main の commit>`。照合が終わるまで clone は変えない（clone のフォルダを直接読む導入先には、書き換えた時点で反映されるため）。
8. 作業フォルダに未反映と手元限定の追加・変更・削除を入れ直して commit する。
9. 作業フォルダで `git diff backup/<日時> HEAD` と `git diff <手順2の origin/main の commit> HEAD` を見て、一覧と照合する。
   - 未反映と手元限定の追加・変更・削除の意図が、すべて保たれている。
   - 反映済みの内容が、同じ意味で入っている。
   - 手順2の origin/main の commit との差が、未反映と手元限定だけである（意図しない変更がない）。
10. 別のサブエージェントにも照合させる。可能なら会話履歴を引き継がず、依頼、退避ブランチ名、手順2の origin/main の commit、作業フォルダの場所、一覧、手順9の基準を渡す。自分の照合結果は渡さない。読み取りだけで作業し、再委任しないよう指示する。
11. 復元漏れや意図しない変更があれば、差分と照合して直し、同じサブエージェントに再確認させる。解消できる問題がなくなるまで繰り返す。
12. 解消できなければ、clone も導入先も変えずに中止する。残った問題、退避ブランチ名、作業フォルダの場所と復旧方法（clone は元のまま使える。やり直す場合は `git worktree remove --force <一時フォルダ>` の後に手順1から）を伝える。
13. 解消したら、clone が次のすべてを満たすことを確かめる。
    - `git symbolic-ref --short HEAD` が、手順2のブランチ名と同じ。
    - `git rev-parse HEAD` が、退避ブランチと同じ。
    - `git status --porcelain --untracked-files=all` が、手順4で含めなかった未追跡ファイルだけ。

    満たさなければ（照合中に変更やブランチの切り替えがあった）clone を動かさず、ブランチも勝手に切り替えずに、作業フォルダを消して状況を伝える。やり直しは手順1から。満たせば clone で `git reset --keep <作業フォルダの commit>` を実行し、作業フォルダの外に出てから `git worktree remove <一時フォルダ>` で消す。`reset --keep` が失敗したら中止して伝える。
14. 下の「導入先の更新」を実行する。
15. 取り込んだ内容、残した内容、退避ブランチ名、エージェントごとの結果を伝える。取り込み前に戻す場合は、手順2のブランチにいて、HEAD が取り込んだ直後の commit と同じことを確かめてから `git reset --keep backup/<日時>` を実行し、「導入先の更新」を行う。違えば（後から commit が増えている、ブランチが違う）戻さずに聞く。

サブエージェントを使えない環境では自分で照合し、別のエージェントの確認をしていないことを伝えて、手順13に進んでよいかを聞く。

## 導入先の更新

clone の内容を、導入済みのエージェントに反映する。判別、更新、確認の順に、エージェントごとに行う。

### 1. 判別

`claude`、`codex`、`copilot` のコマンドがあるかを確かめる。コマンドが無いエージェントは対象外にする（`~/.codex` などのフォルダがあるだけでは導入済みとみなさない）。

プラグインが一覧に無いエージェントは、プラグインの更新の対象外にする。新しく導入しない。一覧のコマンドが失敗した場合は、未導入とせず「判別できない」と伝える。

| エージェント | プラグインの一覧 | 導入方法の見分け方 |
|---|---|---|
| Claude Code | `claude plugin list --json` の `macha-agent-kit@macha434-agent-kit` | `claude plugin marketplace list --json` の `source` が `directory` なら手元のフォルダ、それ以外は Git |
| Codex CLI | `codex plugin list --json` の `installed` | `codex plugin marketplace list --json` の `marketplaceSource.sourceType` が `git` なら Git、それ以外は手元のフォルダ |
| Copilot CLI | `copilot plugin list --json` | `copilot plugin marketplace list` の取得元がパスなら手元のフォルダ、それ以外は Git |

手元のフォルダから導入している場合は、そのフォルダがこの clone かを確かめる。違えば聞く。

無効にしているプラグイン（一覧の `enabled` が `false`）は更新せず、更新してよいかを聞く。`codex plugin add` は無効なプラグインを有効に戻すので、了承を得て更新した後は、有効に戻ったことを伝える。

共通指示は、コマンドがあるエージェントについて、書き込み先のファイルで判別する。書き込み先は `~/.claude/AGENTS.md`、`~/.codex/AGENTS.md`、`~/.copilot/copilot-instructions.md`（`CLAUDE_CONFIG_DIR`、`CODEX_HOME`、`COPILOT_HOME` があればそのフォルダ）。

| 書き込み先の状態 | 扱い |
|---|---|
| ファイルが無い | 未導入。対象外 |
| `instructions/common.md` の今の版か過去の版と同じ | 導入済み。更新する |
| どの版とも違う | 手で編集されている可能性がある。差分を示し、置き換えるかを聞く |

版の照合は clone で行う。`git hash-object --path=instructions/common.md <書き込み先>` の値が、`git log --all --raw --no-abbrev --format= -- instructions/common.md` に出れば、どれかの版と同じ。

### 2. 更新

| エージェント | Git から導入 | 手元のフォルダから導入 |
|---|---|---|
| Claude Code | `claude plugin marketplace update macha434-agent-kit` の後に `claude plugin update macha-agent-kit@macha434-agent-kit` | 同じ |
| Codex CLI | `codex plugin marketplace upgrade macha434-agent-kit` の後に `codex plugin add macha-agent-kit@macha434-agent-kit --json` | `codex plugin add` だけ（`upgrade` は Git 用） |
| Copilot CLI | `copilot plugin marketplace update macha434-agent-kit` の後に `copilot plugin update macha-agent-kit` | コマンドは不要（フォルダを直接読む） |

- Claude Code の導入先が user スコープでなければ、`--scope <一覧の scope>` を付ける。
- `codex plugin add` が導入済みを理由に失敗する場合は、`codex plugin remove macha-agent-kit@macha434-agent-kit` をしてから `add` する。`add` に失敗すると未導入のまま残るので、そのことと `add` のコマンドを伝える。
- 共通指示は clone で `bash scripts/install-instructions.sh <対象名>`（PowerShell では `pwsh -File scripts/install-instructions.ps1 <対象名>`）を実行する。対象名（`claude` `codex` `copilot`）は必ず指定する。省くと、コマンドが無いエージェントの設定フォルダにも書き込む。
- コマンドの終了コードが0でなければ、そのエージェントの更新はそこで止めて伝える。Claude Code は、取得に失敗した後でも `plugin update` が「最新」と表示することがある。

### 3. 反映の確認

コマンドの成功表示では判断せず、導入先のファイルを比較元と比べる。

| 導入方法 | 比較元 |
|---|---|
| 手元のフォルダ | clone の今の内容 |
| Git | `git fetch origin` 後の `origin/main`。clone と違う場合は `git worktree add --detach <一時フォルダ> origin/main` で取り出し、確認後に `git worktree remove` で消す |

| エージェント | プラグインの導入先 |
|---|---|
| Claude Code | `claude plugin list --json` の `installPath`。`readFromFolder` がある場合は、下の直接読み込みの確認をする |
| Codex CLI | `codex plugin add --json` の `installedPath` |
| Copilot CLI | `<COPILOT_HOME、無ければ ~/.copilot>/installed-plugins/macha434-agent-kit/macha-agent-kit`。手元のフォルダから導入していて、ここにコピーが無ければ、下の直接読み込みの確認をする |

- プラグイン: `git diff --no-index --ignore-cr-at-eol <比較元>/plugins/macha-agent-kit/skills <導入先>/skills`
- 比較元と導入先が同じフォルダになる比較は、古くても差分が出ないので、反映の根拠にしない。
- フォルダを直接読む場合は、ファイルを比べずに次を確かめる。
  - Claude Code: `readFromFolder` がこの clone の `plugins/macha-agent-kit` を指せば「反映済み（clone を直接読む）」。別のフォルダなら「未反映」。
  - Copilot CLI: `copilot plugin marketplace list` の登録先がこの clone かを確かめる。一致しても「登録先は確認、読み込みは未確認」と伝え、反映済みとは言わない（直接読み込みは公式ドキュメントの記載で、実機では確かめていない）。
- 共通指示: `git diff --no-index --ignore-cr-at-eol <clone>/instructions/common.md <書き込み先>`
- 共通指示は、内容が一致していても、次の場合は読み込まれないので「未反映」とする。
  - Codex CLI: 書き込み先と同じフォルダの `AGENTS.override.md` が空でない。このファイルは書き換えず、理由を伝えて扱いを聞く。
  - Claude Code: 書き込み先と同じフォルダの `CLAUDE.md` に、`@AGENTS.md` か `@~/.claude/AGENTS.md` の行が無い。導入スクリプトを実行し直して確かめる。
- ここまでの比較と確認を満たせば反映済み。差がある場合やパスが見つからない場合は、更新を1回やり直す。それでも直らなければ「未反映」として、差分と復旧のコマンドを伝える。反映できたとは言わない。
- Git の比較元を `git fetch origin` で取得できなければ、そのエージェントは「確認できない」とする。古い `origin/main` と一致しても、反映済みとは言わない。
- Git から導入しているエージェントのプラグインには、push していない変更は届かない。そのことを伝える。
- 対象にしたエージェント、対象外にした理由、確認の結果を伝える。反映は次のセッションから効く。
