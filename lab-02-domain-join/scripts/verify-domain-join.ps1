# verify-domain-join.ps1
# Quick health check for a domain-joined Windows PC. Run in an admin PowerShell window.
$info = Get-ComputerInfo -Property CsName, CsDomain, CsPartOfDomain
$dns  = (Get-DnsClientServerAddress -AddressFamily IPv4 | Where-Object ServerAddresses).ServerAddresses -join ", "
[PSCustomObject]@{
    Computer        = $info.CsName
    Domain          = $info.CsDomain
    DomainJoined    = $info.CsPartOfDomain
    DnsServers      = $dns
    SecureChannelOK = Test-ComputerSecureChannel
    NetworkProfile  = (Get-NetConnectionProfile).NetworkCategory -join ", "
    LogonServer     = $env:LOGONSERVER
} | Format-List