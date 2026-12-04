# unlock-account.ps1
# Lists locked-out accounts and unlocks one.
# Example: .\unlock-account.ps1            (shows the list, then asks)
#          .\unlock-account.ps1 -User maria.garcia
param([string]$User)
Import-Module ActiveDirectory
if (-not $User) {
    $locked = Search-ADAccount -LockedOut -UsersOnly
    if (-not $locked) { Write-Host "No accounts are locked out." -ForegroundColor Green; return }
    $locked | Select-Object Name, SamAccountName | Format-Table
    $User = Read-Host "Username to unlock"
}
Unlock-ADAccount -Identity $User
Get-ADUser $User -Properties LockedOut, BadLogonCount | Select-Object Name, LockedOut, BadLogonCount