# promote-dc.ps1
# Installs AD DS and creates the lab.local forest. Prompts for the DSRM password.
Install-WindowsFeature AD-Domain-Services -IncludeManagementTools
Install-ADDSForest -DomainName "lab.local" -DomainNetbiosName "LAB" -InstallDns