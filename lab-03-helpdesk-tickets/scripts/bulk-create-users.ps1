# bulk-create-users.ps1
# Creates users from a CSV (FirstName, LastName, Department, Title, Groups).
# Skips existing users, reports errors without stopping, and saves a results file.
# Example: .\bulk-create-users.ps1 -CsvPath C:\Scripts\new-hires.csv
param([string]$CsvPath = "C:\Scripts\new-hires.csv")
Import-Module ActiveDirectory
$rows = Import-Csv $CsvPath
$pw   = Read-Host "Temporary password for this cohort (12+ characters)" -AsSecureString

$results = foreach ($r in $rows) {
    $sam = "$($r.FirstName).$($r.LastName)".ToLower()

    if (Get-ADUser -Filter "SamAccountName -eq '$sam'") {
        Write-Host "Skipped: $sam already exists" -ForegroundColor Yellow
        [pscustomobject]@{ User = $sam; Result = "Skipped"; Detail = "Already exists" }
        continue
    }
    try {
        New-ADUser -Name "$($r.FirstName) $($r.LastName)" -GivenName $r.FirstName -Surname $r.LastName `
            -DisplayName "$($r.FirstName) $($r.LastName)" -SamAccountName $sam -UserPrincipalName "$sam@lab.local" `
            -Path "OU=$($r.Department),OU=Users,OU=LAB,DC=lab,DC=local" `
            -Title $r.Title -Department $r.Department -Company "Lab Medical Center" `
            -Description "New hire - orientation cohort" `
            -AccountPassword $pw -ChangePasswordAtLogon $true -Enabled $true -ErrorAction Stop
        foreach ($g in ($r.Groups -split ";")) { Add-ADGroupMember -Identity $g.Trim() -Members $sam -ErrorAction Stop }
        Write-Host "Created: $sam" -ForegroundColor Green
        [pscustomobject]@{ User = $sam; Result = "Created"; Detail = $r.Groups }
    }
    catch {
        Write-Host "Failed:  $sam - $($_.Exception.Message)" -ForegroundColor Red
        [pscustomobject]@{ User = $sam; Result = "Failed"; Detail = $_.Exception.Message }
    }
}

$results | Export-Csv "C:\Scripts\bulk-create-results.csv" -NoTypeInformation
Write-Host "`nSummary:" -ForegroundColor Cyan
$results | Group-Object Result | Select-Object Name, Count