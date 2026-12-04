# offboard-user.ps1
# Disables a departing user: saves their groups, disables, scrambles the password,
# removes groups, stamps the description, and moves the account to Disabled Accounts.
# Example: .\offboard-user.ps1 -User priya.shah -Ticket REQ-3008
param(
    [Parameter(Mandatory)] [string]$User,
    [Parameter(Mandatory)] [string]$Ticket
)
Import-Module ActiveDirectory
$u    = Get-ADUser $User -Properties MemberOf
$date = Get-Date -Format "yyyy-MM-dd"

# 1. Save the group list for the record
$log = "C:\Scripts\offboard-$User-$date.txt"
$u.MemberOf | ForEach-Object { ($_ -split ",")[0] -replace "CN=" } | Out-File $log
Write-Host "Saved $($u.MemberOf.Count) groups to $log"

# 2. Disable first, so access stops immediately
Disable-ADAccount -Identity $u

# 3. Scramble the password (24 random characters plus one of each required type)
$chars  = [char[]]"ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz23456789"
$random = (-join (1..24 | ForEach-Object { $chars | Get-Random })) + "Aa1"
Set-ADAccountPassword -Identity $u -Reset -NewPassword (ConvertTo-SecureString $random -AsPlainText -Force)

# 4. Remove every group (Domain Users stays: it's the primary group)
foreach ($g in $u.MemberOf) { Remove-ADGroupMember -Identity $g -Members $u -Confirm:$false }

# 5. Stamp the description, 6. move to Disabled Accounts
Set-ADUser $u -Description "Disabled $date per $Ticket"
Move-ADObject -Identity $u.DistinguishedName -TargetPath "OU=Disabled Accounts,OU=LAB,DC=lab,DC=local"

Get-ADUser $User -Properties Description, MemberOf |
    Select-Object Name, Enabled, Description, @{ Name = "Groups"; Expression = { $_.MemberOf.Count } }, DistinguishedName