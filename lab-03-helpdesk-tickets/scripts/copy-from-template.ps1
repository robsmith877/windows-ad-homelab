# copy-from-template.ps1
# Creates a new user from a template account: same OU, department, company and groups.
# Example: .\copy-from-template.ps1 -Template _template.radtech -FirstName Priya -LastName Shah -Title "Radiologic Technologist"
param(
    [Parameter(Mandatory)] [string]$Template,
    [Parameter(Mandatory)] [string]$FirstName,
    [Parameter(Mandatory)] [string]$LastName,
    [Parameter(Mandatory)] [string]$Title
)
Import-Module ActiveDirectory
$t   = Get-ADUser $Template -Properties Department, Company, MemberOf
$ou  = ($t.DistinguishedName -split ",", 2)[1]      # the template's OU
$sam = "$FirstName.$LastName".ToLower()

if (Get-ADUser -Filter "SamAccountName -eq '$sam'") { Write-Warning "$sam already exists."; return }

$pw = Read-Host "Temporary password for $sam" -AsSecureString
New-ADUser -Name "$FirstName $LastName" -GivenName $FirstName -Surname $LastName `
    -DisplayName "$FirstName $LastName" -SamAccountName $sam -UserPrincipalName "$sam@lab.local" `
    -Path $ou -Title $Title -Department $t.Department -Company $t.Company `
    -AccountPassword $pw -ChangePasswordAtLogon $true -Enabled $true

foreach ($g in $t.MemberOf) { Add-ADGroupMember -Identity $g -Members $sam }
Write-Host "Created $sam from $Template with $($t.MemberOf.Count) groups." -ForegroundColor Green