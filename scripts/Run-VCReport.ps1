
#Requires -Modules VMware.PowerCLI

$ErrorActionPreference = "Stop"

$RepoRoot = Split-Path -Parent $PSScriptRoot
$CsvMapPath = Join-Path $RepoRoot "config\vcenters.csv"
$OutDir = Join-Path $RepoRoot "out"
$LogDir = Join-Path $RepoRoot "logs"

New-Item -ItemType Directory -Force -Path $OutDir,$LogDir | Out-Null

# SMTP CONFIG (EDIT THESE)
$SmtpServer = "smtp.lab.local"
$SmtpPort   = 25
$MailFrom   = "vcenter-report@lab.local"
$MailTo     = "you@lab.local"
$MailSubjectPrefix = "vCenter Report"

# SMTP AUTH (NO SSL)
$SmtpUseSsl = $false
$SmtpCred   = Import-Clixml (Join-Path $RepoRoot "creds\smtp.xml")

$stamp = Get-Date -Format "yyyyMMdd_HHmmss"

$summaryPath  = Join-Path $OutDir "summary_$stamp.csv"
$snapshotPath = Join-Path $OutDir "snapshots_$stamp.csv"
$errorPath    = Join-Path $OutDir "errors_$stamp.csv"

Start-Transcript -Path (Join-Path $LogDir "run_$stamp.log") | Out-Null

Set-PowerCLIConfiguration -InvalidCertificateAction Ignore -Confirm:$false | Out-Null
Set-PowerCLIConfiguration -ParticipateInCEIP:$false -Confirm:$false | Out-Null

$rows = Import-Csv $CsvMapPath

$summary = @()
$snapshots = @()
$errors = @()

foreach ($r in $rows) {
    try {
        $cred = Import-Clixml $r.credxml
        Connect-VIServer -Server $r.vcenter -Credential $cred -WarningAction SilentlyContinue

        $vms = Get-VM
        $hosts = Get-VMHost
        $ds = Get-Datastore

        $summary += [pscustomobject]@{
            vCenter = $r.vcenter
            VMCount = $vms.Count
            HostCount = $hosts.Count
            DatastoreCount = $ds.Count
        }

        $sn = Get-VM | Get-Snapshot -ErrorAction SilentlyContinue
        foreach ($s in $sn) {
            $snapshots += [pscustomobject]@{
                vCenter = $r.vcenter
                VMName = $s.VM.Name
                Snapshot = $s.Name
                Created = $s.Created
                SizeGB = $s.SizeGB
            }
        }

        Disconnect-VIServer -Server $r.vcenter -Confirm:$false
    }
    catch {
        $errors += [pscustomobject]@{
            vCenter = $r.vcenter
            Error = $_.Exception.Message
        }
    }
}

$summary | Export-Csv $summaryPath -NoTypeInformation
$snapshots | Export-Csv $snapshotPath -NoTypeInformation
$errors | Export-Csv $errorPath -NoTypeInformation

$subject = "$MailSubjectPrefix - $stamp"
$body = "vCenter report attached."

$mailParams = @{
    From = $MailFrom
    To = $MailTo
    Subject = $subject
    Body = $body
    SmtpServer = $SmtpServer
    Port = $SmtpPort
    UseSsl = $SmtpUseSsl
    Credential = $SmtpCred
    Attachments = @($summaryPath,$snapshotPath,$errorPath)
}

Send-MailMessage @mailParams

Stop-Transcript
