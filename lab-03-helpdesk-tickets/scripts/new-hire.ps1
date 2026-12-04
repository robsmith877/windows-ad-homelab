# new-hire.ps1
# Creates a new user in the right department OU with a temporary password and groups.
# Example: .\new-hire.ps1 -FirstName Aisha -LastName Patel -Department Nursing -Title "Registered Nurse" -Groups SG-Nursing
param(
    [Parameter(Mandatory)] [string]$FirstName,
    [Parameter(Mandatory)] [string]$LastName,
    [Parameter(Mandatory)] [ValidateSet("Nursing", "Radiology", "IT", "Contractors")] [string]$Department,
    [Parameter(Mandatory)] [string]$Title,
    [string[]]$Groups = @()
)
Import-Module ActiveDirectory
$sam = "$FirstName.$LastName".ToLower()
$ou  = "OU=$Department,OU=Users,OU=LAB,DC=lab,DC=local"

if (Get-ADUser -Filter "SamAccountName -eq '$sam'") {
    Write-Warning "$sam already exists. Nothing was created."
    return
}

$pw = Read-Host "Temporary password for $sam" -AsSecureString
New-ADUser -Name "$FirstName $LastName" -GivenName $FirstName -Surname $LastName `
    -DisplayName "$FirstName $LastName" -SamAccountName $sam -UserPrincipalName "$sam@lab.local" `
    -Path $ou -Title $Title -Department $Department -Company "Lab Medical Center" `
    -AccountPassword $pw -ChangePasswordAtLogon $true -Enabled $true

foreach ($g in $Groups) { Add-ADGroupMember -Identity $g -Members $sam }

Get-ADUser $sam -Properties Title, Department, MemberOf |
    Select-Object Name, SamAccountName, Title, Department, Enabled,
        @{ Name = "Groups"; Expression = { ($_.MemberOf | ForEach-Object { ($_ -split ",")[0] -replace "CN=" }) -join ", " } }