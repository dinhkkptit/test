# vCenter PowerCLI Multi-vCenter Report (SMTP AUTH - Port 25 No SSL)

This version includes:
- Per-vCenter encrypted credential files
- SMTP authentication (Port 25, NO SSL)
- CSV export
- Email with attachments
- Task Scheduler ready

IMPORTANT:
Credential XML files only work for the same Windows user on the same machine.

## SMTP Configuration
SMTP uses:
- Port 25
- Authentication enabled
- No SSL

Before first run, create SMTP credential:

```powershell
Get-Credential | Export-Clixml "creds\smtp.xml"
```

Then edit Run-VCReport.ps1 and set:
- $SmtpServer
- $MailFrom
- $MailTo
