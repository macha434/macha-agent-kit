# 使い方: init-docs.ps1 <リポジトリのルート> <ディレクトリ名>...
param(
    [Parameter(Mandatory)][string]$Root,
    [Parameter(Mandatory, ValueFromRemainingArguments)][string[]]$Dirs
)
$ErrorActionPreference = 'Stop'
$desc = @{
    '00_common' = '用語集、ロードマップ'; '01_adr' = '決定の記録（ADR）'
    '10_requirements' = '要件定義'; '20_basic-design' = '概要設計'
    '30_detailed-design' = '詳細設計'; '40_test' = 'テスト'
    '50_operation' = '利用手順、管理者の手順'; '90_notes' = '設計メモ'
}
$docs = Join-Path $Root 'docs'
if (Test-Path $docs) { Write-Error "中止: $docs がすでにある。既存の構成に合わせる。" }
foreach ($d in $Dirs) { if (-not $desc.ContainsKey($d)) { Write-Error "中止: 未定義のディレクトリ名: $d" } }
New-Item -ItemType Directory -Path $docs | Out-Null
$lines = @('# ドキュメント', '', '| ディレクトリ | 内容 |', '|---|---|')
foreach ($d in $Dirs) {
    New-Item -ItemType Directory -Path (Join-Path $docs $d) | Out-Null
    New-Item -ItemType File -Path (Join-Path $docs "$d/.gitkeep") | Out-Null
    $lines += "| [$d]($d/) | $($desc[$d]) |"
}
$lines += @('', '`docs` の直下に置くファイルは、この README だけにする。')
Set-Content -Path (Join-Path $docs 'README.md') -Value $lines -Encoding utf8
Write-Output "作成: $docs"
