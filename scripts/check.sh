#!/usr/bin/env bash
# 文章を作る3スキルの「文章共通の基準」が同じ内容かを確かめる。
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/../plugins/macha-agent-kit/skills"

block() { tr -d '\r' < "$1/SKILL.md" | sed -n '/^## 文章共通の基準$/,$p'; }

base=$(block japanese-writing)
[ -n "$base" ] || { echo "NG: japanese-writing に共通の基準が無い" >&2; exit 1; }
for s in findings-report change-summary; do
    [ "$(block $s)" = "$base" ] || { echo "NG: $s の共通の基準が japanese-writing と違う" >&2; exit 1; }
done
echo "OK: 文章共通の基準は一致している"
