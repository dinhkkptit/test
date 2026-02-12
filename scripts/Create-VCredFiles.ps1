
$RepoRoot = Split-Path -Parent $PSScriptRoot
$CsvPath  = Join-Path $RepoRoot "config\vcenters.csv"

$rows = Import-Csv $CsvPath

foreach ($r in $rows) {
    $vc = $r.vcenter
    $credFile = $r.credxml
    $folder = Split-Path -Parent $credFile

    if (-not (Test-Path $folder)) {
        New-Item -ItemType Directory -Force -Path $folder | Out-Null
    }

    Write-Host "Create credential for $vc"
    Get-Credential | Export-Clixml $credFile
}

Write-Host "Done."
