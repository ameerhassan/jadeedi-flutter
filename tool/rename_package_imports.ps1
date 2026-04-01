$ErrorActionPreference = "Stop"

$projectRoot = (Get-Location).Path

$roots = @("lib", "test", "integration_test", "tool") | ForEach-Object { Join-Path -Path (Get-Location) -ChildPath $_ } | Where-Object { Test-Path $_ }

$excludedDirNames = @("build", ".dart_tool", ".idea", ".git", "ios", "android", "macos", "linux", "windows", "web")

$dartFiles = New-Object System.Collections.Generic.List[string]

foreach ($root in $roots) {
  Get-ChildItem -LiteralPath $root -Recurse -File -Filter "*.dart" | ForEach-Object {
    $fullPath = $_.FullName
    if (-not $fullPath.StartsWith($projectRoot)) {
      return
    }
    $relative = $fullPath.Substring($projectRoot.Length).TrimStart("\", "/")
    $parts = $relative -split "[/\\\\]"
    foreach ($excluded in $excludedDirNames) {
      if ($parts -contains $excluded) {
        return
      }
    }
    $dartFiles.Add($fullPath) | Out-Null
  }
}

$changedFiles = 0
$changedOccurrences = 0

foreach ($filePath in $dartFiles) {
  $before = Get-Content -LiteralPath $filePath -Raw
  if ($before -notmatch "package:listify/") {
    continue
  }
  $occurrences = ([regex]::Matches($before, [regex]::Escape("package:listify/"))).Count
  $after = $before.Replace("package:listify/", "package:jadeedi/")
  if ($before -ne $after) {
    Set-Content -LiteralPath $filePath -Value $after -NoNewline
    $changedFiles++
    $changedOccurrences += $occurrences
  }
}

Write-Output ("Updated {0} imports across {1} files." -f $changedOccurrences, $changedFiles)

