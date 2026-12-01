# join-domain.ps1
# Joins this PC to lab.local and restarts. Run in an admin PowerShell window.
# Prereq: this PC's DNS points to the domain controller (192.168.1.20).
$cred = Get-Credential -Message "Account allowed to join PCs" -UserName "LAB\rob.admin"
Add-Computer -DomainName "lab.local" -Credential $cred -Restart
# Optional: choose the OU yourself instead of relying on redircmp
# Add-Computer -DomainName "lab.local" -OUPath "OU=Workstations,OU=Computers,OU=LAB,DC=lab,DC=local" -Credential $cred -Restart