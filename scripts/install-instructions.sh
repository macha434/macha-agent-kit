#!/usr/bin/env bash
# 共通指示 (instructions/common.md) を各エージェントの個人設定へコピーする。
#
#   scripts/install-instructions.sh [--dry-run] [claude] [codex] [copilot]
#
# 対象を省くと、設定ディレクトリがあるエージェントすべてが対象になる。
# 内容が違う既存ファイルは <ファイル名>.bak-<日時> に退避してから上書きする。
set -euo pipefail

SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/instructions/common.md"
CLAUDE_DIR="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
CODEX_DIR="${CODEX_HOME:-$HOME/.codex}"
COPILOT_DIR="${COPILOT_HOME:-$HOME/.copilot}"

dry_run=0
targets=()
for arg in "$@"; do
    case "$arg" in
        --dry-run) dry_run=1 ;;
        claude|codex|copilot) targets+=("$arg") ;;
        *) echo "知らない引数: $arg" >&2; exit 1 ;;
    esac
done

if [ ${#targets[@]} -eq 0 ]; then
    [ -d "$CLAUDE_DIR" ] && targets+=(claude)
    [ -d "$CODEX_DIR" ] && targets+=(codex)
    [ -d "$COPILOT_DIR" ] && targets+=(copilot)
fi
[ ${#targets[@]} -gt 0 ] || { echo "対象のエージェントが見つからない"; exit 0; }

same() { [ "$(tr -d '\r' < "$1")" = "$(tr -d '\r' < "$2")" ]; }

backup() {
    local bak
    bak="$1.bak-$(date +%Y%m%d-%H%M%S)"
    echo "  退避: $bak"
    [ "$dry_run" = 1 ] || cp "$1" "$bak"
}

place() {
    local dst=$1
    if [ -f "$dst" ] && same "$SRC" "$dst"; then
        echo "  変更なし: $dst"
        return
    fi
    [ -s "$dst" ] && backup "$dst"
    echo "  配置: $dst"
    [ "$dry_run" = 1 ] && return
    mkdir -p "$(dirname "$dst")"
    cp "$SRC" "$dst"
}

# CLAUDE.md は AGENTS.md を直接読まないので、import の行を足す
import_into_claude_md() {
    local md="$CLAUDE_DIR/CLAUDE.md"
    if [ -f "$md" ] && tr -d '\r' < "$md" | grep -qxE '@(~/\.claude/)?AGENTS\.md'; then
        echo "  import 済み: $md"
        return
    fi
    [ -s "$md" ] && backup "$md"
    echo "  @AGENTS.md を追記: $md"
    [ "$dry_run" = 1 ] && return
    if [ -s "$md" ] && [ -n "$(tail -c1 "$md")" ]; then echo >> "$md"; fi
    echo '@AGENTS.md' >> "$md"
}

[ "$dry_run" = 1 ] && echo "(dry-run: 書き込まない)"
for t in "${targets[@]}"; do
    echo "$t:"
    case "$t" in
        claude)
            place "$CLAUDE_DIR/AGENTS.md"
            import_into_claude_md
            ;;
        codex)
            place "$CODEX_DIR/AGENTS.md"
            if [ -s "$CODEX_DIR/AGENTS.override.md" ]; then
                echo "  注意: AGENTS.override.md があるため AGENTS.md は読まれない" >&2
            fi
            ;;
        copilot)
            place "$COPILOT_DIR/copilot-instructions.md"
            ;;
    esac
done
