---
name: kit-sync
description: macha-agent-kit の手元の clone と GitHub の main の差分を扱う。手元の改善を別の PC で手入力するための短いプロンプトにするとき、main の更新を手元に取り込むときに使う。「main との差分を確認して」「持ち帰り用のプロンプトを出して」「main を取り込んで」などが合図。スキルや共通指示の中身を直すのは skill-improvement を使う。
---

# main との差分の持ち帰りと取り込み

push できない PC（社用 PC など）で直した内容を、別の PC を通して main に入れ、また取り込む。

## 共通の決まり

- push しない。指示されても、push できる PC かを先に確かめる。
- clone の場所: 今の作業フォルダ → `claude plugin marketplace list --json` の `macha434-agent-kit` の場所 → 利用者に聞く。`instructions/common.md` と `plugins/macha-agent-kit/` があるフォルダが clone。
- 始める前に `git fetch origin` で main を最新にする。取得できなければ、古い main との比較になると伝える。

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

1. commit していない変更があれば、手元に commit する。
2. 手元の内容を、origin/main に「反映済み」と「未反映」に分ける。文言が違っても、意味が同じなら反映済み。迷うものは未反映にする。
3. 分けた結果を示し、main に合わせてよいかを聞く。承認を待つ。
4. 退避ブランチを作る: `git branch backup/<日時>`。
5. `git reset --keep origin/main` で main に合わせる。
6. 未反映の内容だけを入れ直して、手元に commit する。
7. 反映する: `claude plugin marketplace update macha434-agent-kit` と `claude plugin update macha-agent-kit@macha434-agent-kit`。`instructions/common.md` が変わった場合は README の「共通指示」のスクリプトも実行する。
8. 取り込んだ内容、残した内容、退避ブランチ名を伝える。
