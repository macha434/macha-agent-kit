#!/usr/bin/env bash
# スキル間で同じ内容にする節（文章共通の基準、導入先の更新）を確かめる。
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/../plugins/macha-agent-kit/skills"

block() { tr -d '\r' < "$1/SKILL.md" | sed -n '/^## 文章共通の基準$/,$p'; }

base=$(block japanese-writing)
[ -n "$base" ] || { echo "NG: japanese-writing に共通の基準が無い" >&2; exit 1; }
for s in findings-report change-summary tech-article; do
    [ "$(block $s)" = "$base" ] || { echo "NG: $s の共通の基準が japanese-writing と違う" >&2; exit 1; }
done
echo "OK: 文章共通の基準は一致している"

update_block() { tr -d '\r' < "$1/SKILL.md" | sed -n '/^## 導入先の更新$/,$p'; }

base=$(update_block kit-sync)
[ -n "$base" ] || { echo "NG: kit-sync に導入先の更新が無い" >&2; exit 1; }
[ "$(update_block skill-improvement)" = "$base" ] || { echo "NG: 導入先の更新が kit-sync と skill-improvement で違う" >&2; exit 1; }
echo "OK: 導入先の更新は一致している"
