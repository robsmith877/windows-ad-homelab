# export-gpo-reports.ps1
# Lab 4: saves an HTML report of each lab GPO for GitHub, and a full backup of all GPOs.
Import-Module GroupPolicy
$reports = 'C:\Scripts\gpo-reports'
$backups = 'C:\GPO-Backups'
New-Item -Path $reports, $backups -ItemType Directory -Force | Out-Null

$labGpos = 'Default Domain Policy', 'User - Mapped Drives', 'User - Desktop Wallpaper',
           'User - Restrict Control Panel', 'Computer - Workstation Security'
foreach ($name in $labGpos) {
    $file = Join-Path $reports (($name -replace '[^A-Za-z0-9]+', '-').Trim('-').ToLower() + '.html')
    Get-GPOReport -Name $name -ReportType Html -Path $file
    Write-Host "Report: $file" -ForegroundColor Green
}

# A backup lets you restore a GPO you break later (Restore-GPO). Keep it on WIN11-01; it doesn't go to GitHub.
Backup-GPO -All -Path $backups | Select-Object DisplayName, Timestamp | Format-Table -AutoSize