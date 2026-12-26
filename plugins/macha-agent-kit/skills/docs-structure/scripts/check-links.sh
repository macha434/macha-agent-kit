#!/usr/bin/env bash
# 使い方: check-links.sh <リポジトリのルート>  docs 内の相対リンク切れを調べる。
set -euo pipefail
docs="${1:?使い方: check-links.sh <ルート>}/docs"
[ -d "$docs" ] || { echo "中止: $docs が無い" >&2; exit 2; }
ng=0
while IFS= read -r -d '' f; do
    while IFS= read -r t; do
        t="${t#](}"; t="${t%)}"; t="${t%%#*}"
        case "$t" in ''|*://*|mailto:*) continue ;; esac
        [ -e "$(dirname "$f")/$t" ] || { echo "NG: $f -> $t"; ng=1; }
    done < <(grep -oE '\]\([^)]+\)' "$f" || true)
done < <(find "$docs" -name '*.md' -print0)
[ $ng -eq 0 ] && echo "OK: リンク切れなし"
exit $ng
