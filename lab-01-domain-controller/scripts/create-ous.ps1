# create-ous.ps1
# Builds the lab OU structure in lab.local. Skips OUs that already exist.
Import-Module ActiveDirectory

$domainDN = (Get-ADDomain).DistinguishedName   # DC=lab,DC=local

# Each entry: OU name, and the path it goes under (relative to the domain)
$ous = @(
    @{ Name = "LAB";               Path = "" },
    @{ Name = "Users";             Path = "OU=LAB" },
    @{ Name = "IT";                Path = "OU=Users,OU=LAB" },
    @{ Name = "Nursing";           Path = "OU=Users,OU=LAB" },
    @{ Name = "Computers";         Path = "OU=LAB" },
    @{ Name = "Workstations";      Path = "OU=Computers,OU=LAB" },
    @{ Name = "Groups";            Path = "OU=LAB" },
    @{ Name = "Disabled Accounts"; Path = "OU=LAB" }
)

foreach ($ou in $ous) {
    $parent = if ($ou.Path) { "$($ou.Path),$domainDN" } else { $domainDN }
    $fullDN = "OU=$($ou.Name),$parent"

    if (Get-ADOrganizationalUnit -Filter "DistinguishedName -eq '$fullDN'" -ErrorAction SilentlyContinue) {
        Write-Host "Exists:  $fullDN" -ForegroundColor Yellow
    } else {
        New-ADOrganizationalUnit -Name $ou.Name -Path $parent -ProtectedFromAccidentalDeletion $true
        Write-Host "Created: $fullDN" -ForegroundColor Green
    }
}