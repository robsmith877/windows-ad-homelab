# transfer-user.ps1
# Moves a user to a new department: new OU, title and department, old groups out, new groups in.
# Example: .\transfer-user.ps1 -User aisha.patel -NewDepartment Radiology -NewTitle "IR Nurse" `
#            -RemoveGroups SG-Nursing -AddGroups SG-Radiology, SG-PACS-Users
param(
    [Parameter(Mandatory)] [string]$User,
    [Parameter(Mandatory)] [ValidateSet("Nursing", "Radiology", "IT", "Contractors")] [string]$NewDepartment,
    [Parameter(Mandatory)] [string]$NewTitle,
    [string[]]$RemoveGroups = @(),
    [string[]]$AddGroups = @()
)
Import-Module ActiveDirectory
function Show-Groups($sam) {
    (Get-ADUser $sam -Properties MemberOf).MemberOf | ForEach-Object { "  " + (($_ -split ",")[0] -replace "CN=") }
}

Write-Host "Groups before:" -ForegroundColor Yellow; Show-Groups $User

foreach ($g in $RemoveGroups) { Remove-ADGroupMember -Identity $g -Members $User -Confirm:$false }
foreach ($g in $AddGroups)    { Add-ADGroupMember    -Identity $g -Members $User }
Set-ADUser $User -Department $NewDepartment -Title $NewTitle
$dn = (Get-ADUser $User).DistinguishedName
Move-ADObject -Identity $dn -TargetPath "OU=$NewDepartment,OU=Users,OU=LAB,DC=lab,DC=local"

Write-Host "Groups after:" -ForegroundColor Green; Show-Groups $User
Get-ADUser $User -Properties Title, Department | Select-Object Name, Title, Department, DistinguishedName