# 使い方: check-links.ps1 <リポジトリのルート>  docs 内の相対リンク切れを調べる。
param([Parameter(Mandatory)][string]$Root)
$ErrorActionPreference = 'Stop'
$docs = Join-Path $Root 'docs'
if (-not (Test-Path $docs)) { Write-Error "中止: $docs が無い" }
$ng = 0
foreach ($f in Get-ChildItem $docs -Recurse -Filter *.md) {
    $text = Get-Content $f.FullName -Raw -Encoding utf8
    foreach ($m in [regex]::Matches("$text", '\]\(([^)]+)\)')) {
        $t = $m.Groups[1].Value.Split('#')[0]
        if ($t -eq '' -or $t -match '://|^mailto:') { continue }
        if (-not (Test-Path (Join-Path $f.DirectoryName $t))) { Write-Output "NG: $($f.FullName) -> $t"; $ng = 1 }
    }
}
if ($ng -eq 0) { Write-Output 'OK: リンク切れなし' }
exit $ng
