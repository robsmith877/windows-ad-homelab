# reset-password.ps1
# Resets a user's password to a temporary one, forces a change at next sign-in, and unlocks if locked.
# Example: .\reset-password.ps1 -User nina.nurse
param([Parameter(Mandatory)] [string]$User)
Import-Module ActiveDirectory
$u  = Get-ADUser $User -Properties LockedOut
$pw = Read-Host "New temporary password for $User" -AsSecureString
Set-ADAccountPassword -Identity $u -Reset -NewPassword $pw
Set-ADUser -Identity $u -ChangePasswordAtLogon $true
if ($u.LockedOut) {
    Unlock-ADAccount -Identity $u
    Write-Host "Account was locked out. Unlocked." -ForegroundColor Yellow
}
Write-Host "Password reset for $User. They must change it at next sign-in." -ForegroundColor Green