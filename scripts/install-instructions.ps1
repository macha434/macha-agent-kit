# 共通指示 (instructions/common.md) を各エージェントの個人設定へコピーする。
#
#   pwsh -File scripts/install-instructions.ps1 [-DryRun] [claude] [codex] [copilot]
#
# 対象を省くと、設定ディレクトリがあるエージェントすべてが対象になる。
# 内容が違う既存ファイルは <ファイル名>.bak-<日時> に退避してから上書きする。
param(
    [switch]$DryRun,
    [Parameter(ValueFromRemainingArguments = $true)]
    [ValidateSet('claude', 'codex', 'copilot')]
    [string[]]$Targets
)
$ErrorActionPreference = 'Stop'

$src = Join-Path (Split-Path -Parent $PSScriptRoot) 'instructions/common.md'
$claudeDir = if ($env:CLAUDE_CONFIG_DIR) { $env:CLAUDE_CONFIG_DIR } else { Join-Path $HOME '.claude' }
$codexDir = if ($env:CODEX_HOME) { $env:CODEX_HOME } else { Join-Path $HOME '.codex' }
$copilotDir = if ($env:COPILOT_HOME) { $env:COPILOT_HOME } else { Join-Path $HOME '.copilot' }

if (-not $Targets) {
    $Targets = @(
        if (Test-Path $claudeDir) { 'claude' }
        if (Test-Path $codexDir) { 'codex' }
        if (Test-Path $copilotDir) { 'copilot' }
    )
}
if (-not $Targets) { Write-Host '対象のエージェントが見つからない'; return }

function Read-Text($path) { [IO.File]::ReadAllText($path) -replace "`r", '' }

function Test-HasContent($path) { (Test-Path $path) -and (Get-Item $path -Force).Length -gt 0 }

function Backup-File($path) {
    $bak = "$path.bak-$(Get-Date -Format 'yyyyMMdd-HHmmss')"
    Write-Host "  退避: $bak"
    if (-not $DryRun) { Copy-Item -LiteralPath $path -Destination $bak }
}

function Set-Instructions($dst) {
    if ((Test-Path $dst) -and (Read-Text $src).TrimEnd() -eq (Read-Text $dst).TrimEnd()) {
        Write-Host "  変更なし: $dst"
        return
    }
    if (Test-HasContent $dst) { Backup-File $dst }
    Write-Host "  配置: $dst"
    if ($DryRun) { return }
    New-Item -ItemType Directory -Force -Path (Split-Path -Parent $dst) | Out-Null
    Copy-Item -LiteralPath $src -Destination $dst -Force
}

# CLAUDE.md は AGENTS.md を直接読まないので、import の行を足す
function Add-ClaudeImport {
    $md = Join-Path $claudeDir 'CLAUDE.md'
    if ((Test-Path $md) -and (Read-Text $md) -cmatch '(?m)^@(~/\.claude/)?AGENTS\.md$') {
        Write-Host "  import 済み: $md"
        return
    }
    if (Test-HasContent $md) { Backup-File $md }
    Write-Host "  @AGENTS.md を追記: $md"
    if ($DryRun) { return }
    $prefix = if ((Test-HasContent $md) -and -not (Read-Text $md).EndsWith("`n")) { "`n" } else { '' }
    [IO.File]::AppendAllText($md, "$prefix@AGENTS.md`n")
}

if ($DryRun) { Write-Host '(dry-run: 書き込まない)' }
foreach ($t in $Targets) {
    Write-Host "${t}:"
    switch ($t) {
        'claude' {
            Set-Instructions (Join-Path $claudeDir 'AGENTS.md')
            Add-ClaudeImport
        }
        'codex' {
            Set-Instructions (Join-Path $codexDir 'AGENTS.md')
            if (Test-HasContent (Join-Path $codexDir 'AGENTS.override.md')) {
                Write-Warning 'AGENTS.override.md があるため AGENTS.md は読まれない'
            }
        }
        'copilot' { Set-Instructions (Join-Path $copilotDir 'copilot-instructions.md') }
    }
}
