#!/usr/bin/env bash
# 使い方: init-docs.sh <リポジトリのルート> <ディレクトリ名>...
set -euo pipefail
[ $# -ge 2 ] || { echo "使い方: init-docs.sh <ルート> <ディレクトリ名>..." >&2; exit 2; }
docs="$1/docs"
shift
[ ! -e "$docs" ] || { echo "中止: $docs がすでにある。既存の構成に合わせる。" >&2; exit 1; }
for d in "$@"; do
    case "$d" in
        00_common|01_adr|10_requirements|20_basic-design|30_detailed-design|40_test|50_operation|90_notes) ;;
        *) echo "中止: 未定義のディレクトリ名: $d" >&2; exit 2 ;;
    esac
done
desc() {
    case "$1" in
        00_common) echo "用語集、ロードマップ" ;;
        01_adr) echo "決定の記録（ADR）" ;;
        10_requirements) echo "要件定義" ;;
        20_basic-design) echo "概要設計" ;;
        30_detailed-design) echo "詳細設計" ;;
        40_test) echo "テスト" ;;
        50_operation) echo "利用手順、管理者の手順" ;;
        90_notes) echo "設計メモ" ;;
    esac
}
mkdir -p "$docs"
{
    printf '# ドキュメント\n\n| ディレクトリ | 内容 |\n|---|---|\n'
    for d in "$@"; do
        mkdir -p "$docs/$d"
        : > "$docs/$d/.gitkeep"
        printf '| [%s](%s/) | %s |\n' "$d" "$d" "$(desc "$d")"
    done
    printf '\n`docs` の直下に置くファイルは、この README だけにする。\n'
} > "$docs/README.md"
echo "作成: $docs"
