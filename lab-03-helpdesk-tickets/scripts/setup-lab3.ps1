# setup-lab3.ps1
# Lab 3 setup: department OUs, security groups and a lockout policy for clinical staff.
Import-Module ActiveDirectory
$domainDN = (Get-ADDomain).DistinguishedName
$usersOU  = "OU=Users,OU=LAB,$domainDN"
$groupsOU = "OU=Groups,OU=LAB,$domainDN"

# 1. New department OUs under LAB > Users
foreach ($name in "Radiology", "Contractors") {
    if (Get-ADOrganizationalUnit -Filter "Name -eq '$name'" -SearchBase $usersOU) {
        Write-Host "Exists:  OU $name" -ForegroundColor Yellow
    } else {
        New-ADOrganizationalUnit -Name $name -Path $usersOU -ProtectedFromAccidentalDeletion $true
        Write-Host "Created: OU $name" -ForegroundColor Green
    }
}

# 2. Security groups in LAB > Groups
$groups = @(
    @{ Name = "SG-Nursing";            Desc = "All nursing staff" },
    @{ Name = "SG-Radiology";          Desc = "All radiology staff" },
    @{ Name = "SG-PACS-Users";         Desc = "Access to the PACS imaging system" },
    @{ Name = "SG-Staffing-Scheduler"; Desc = "Access to the nurse staffing scheduler" },
    @{ Name = "SG-Contractors";        Desc = "Travel nurses and other contractors" },
    @{ Name = "SG-IT-HelpDesk";        Desc = "IT service desk staff" }
)
foreach ($g in $groups) {
    if (Get-ADGroup -Filter "Name -eq '$($g.Name)'") {
        Write-Host "Exists:  group $($g.Name)" -ForegroundColor Yellow
    } else {
        New-ADGroup -Name $g.Name -GroupScope Global -GroupCategory Security -Path $groupsOU -Description $g.Desc
        Write-Host "Created: group $($g.Name)" -ForegroundColor Green
    }
}
Add-ADGroupMember -Identity "SG-Nursing"     -Members "nina.nurse"
Add-ADGroupMember -Identity "SG-IT-HelpDesk" -Members "rob.admin"

# 3. Lockout policy for clinical staff: lock after 5 bad passwords for 15 minutes
$psoName = "PSO-Clinical-Staff"
if (-not (Get-ADFineGrainedPasswordPolicy -Filter "Name -eq '$psoName'")) {
    New-ADFineGrainedPasswordPolicy -Name $psoName -Precedence 10 `
        -LockoutThreshold 5 -LockoutDuration "00:15:00" -LockoutObservationWindow "00:15:00" `
        -MinPasswordLength 12 -ComplexityEnabled $true -PasswordHistoryCount 24 `
        -MaxPasswordAge "90.00:00:00" -MinPasswordAge "0.00:00:00" -ReversibleEncryptionEnabled $false
    Write-Host "Created: $psoName" -ForegroundColor Green
}
Add-ADFineGrainedPasswordPolicySubject -Identity $psoName -Subjects "SG-Nursing", "SG-Radiology", "SG-Contractors"

Write-Host "Lab 3 setup complete." -ForegroundColor Cyan