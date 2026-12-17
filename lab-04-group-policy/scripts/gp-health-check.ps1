# gp-health-check.ps1
# First look for "my drive / setting is missing" tickets. Run as the signed-in user; no admin rights needed.

Write-Host "`n=== Who and where ===" -ForegroundColor Cyan
$userDN = ([adsisearcher]"(sAMAccountName=$env:USERNAME)").FindOne().Properties['distinguishedname']
$pcDN   = ([adsisearcher]"(&(objectCategory=computer)(name=$env:COMPUTERNAME))").FindOne().Properties['distinguishedname']
"User:         $env:USERDOMAIN\$env:USERNAME"
"User OU:      $userDN"
"Computer:     $env:COMPUTERNAME"
"Computer OU:  $pcDN"
"Logon server: $env:LOGONSERVER"

Write-Host "`n=== Network ===" -ForegroundColor Cyan
$dns = (Get-DnsClientServerAddress -AddressFamily IPv4 | Where-Object ServerAddresses).ServerAddresses -join ', '
"DNS servers:  $dns"
$smb = Test-NetConnection -ComputerName DC01 -Port 445 -InformationLevel Quiet -WarningAction SilentlyContinue
"DC01 reachable for file shares (port 445): $smb"

Write-Host "`n=== LAB groups in this sign-in's token ===" -ForegroundColor Cyan
whoami /groups /fo csv | ConvertFrom-Csv | Where-Object { $_.'Group Name' -like 'LAB\*' } |
    ForEach-Object { $_.'Group Name' }

Write-Host "`n=== Mapped drives ===" -ForegroundColor Cyan
Get-PSDrive -PSProvider FileSystem | Where-Object DisplayRoot -like '\\*' |
    Format-Table Name, DisplayRoot -AutoSize | Out-String | Write-Host

Write-Host "=== Group Policy for this user ===" -ForegroundColor Cyan
gpresult /r /scope:user | Select-String 'Last time Group Policy', 'Group Policy was applied from', 'Applied Group Policy Objects' -Context 0, 5