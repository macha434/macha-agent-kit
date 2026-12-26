#!/usr/bin/env bash
# shared/ の節を、使うスキルの SKILL.md に書き込む。--check は書き込まずに、ずれを確かめる。
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
mode=${1:-}
ng=0

apply() {
    local name=$1 src=shared/$1.md heading s f new
    shift
    heading=$(head -n 1 "$src" | tr -d '\r')
    for s in "$@"; do
        f=plugins/macha-agent-kit/skills/$s/SKILL.md
        grep -qxF -- "$heading" <(tr -d '\r' < "$f") || { echo "NG: $s に「$heading」が無い" >&2; exit 1; }
        # 見出しから次の「## 」の手前までを、共有元の内容に置き換える
        new=$(SRC="$src" HEADING="$heading" awk '
            { sub(/\r$/, "") }
            $0 == ENVIRON["HEADING"] { while ((getline l < ENVIRON["SRC"]) > 0) { sub(/\r$/, "", l); print l }; skip = 1; next }
            skip && /^## / { print ""; skip = 0 }
            !skip { print }
        ' "$f")
        if [ "$mode" != --check ]; then
            printf '%s\n' "$new" > "$f"
        elif [ "$(tr -d '\r' < "$f")" != "$new" ]; then
            echo "NG: $s の「$heading」が shared/$name.md と違う" >&2
            ng=1
        fi
    done
}

apply document-rules change-summary design-writing findings-report japanese-writing requirements-writing tech-article
apply writing-rules change-summary findings-report japanese-writing tech-article
apply update-installed kit-sync skill-improvement

[ "$ng" = 0 ] || exit 1
echo "OK: 共有の節は shared/ と一致している"
