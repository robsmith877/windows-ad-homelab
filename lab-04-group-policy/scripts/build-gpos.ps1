# build-gpos.ps1
# Lab 4: creates (or re-checks) the wallpaper and Control Panel GPOs as code, then links them.
Import-Module GroupPolicy, ActiveDirectory
$usersOU = "OU=Users,OU=LAB,$((Get-ADDomain).DistinguishedName)"

$gpos = @(
    @{ Name  = 'User - Desktop Wallpaper'
       Links = @($usersOU)
       Settings = @(
           @{ Key = 'HKCU\Software\Microsoft\Windows\CurrentVersion\Policies\System'; ValueName = 'Wallpaper';      Type = 'String'; Value = '\\lab.local\NETLOGON\lab-wallpaper.jpg' },
           @{ Key = 'HKCU\Software\Microsoft\Windows\CurrentVersion\Policies\System'; ValueName = 'WallpaperStyle'; Type = 'String'; Value = '4' }  # 4 = Fill
       ) },
    @{ Name  = 'User - Restrict Control Panel'
       Links = @("OU=Nursing,$usersOU", "OU=Radiology,$usersOU")
       Settings = @(
           @{ Key = 'HKCU\Software\Microsoft\Windows\CurrentVersion\Policies\Explorer'; ValueName = 'NoControlPanel'; Type = 'DWord'; Value = 1 }
       ) }
)

foreach ($g in $gpos) {
    if (Get-GPO -Name $g.Name -ErrorAction SilentlyContinue) {
        Write-Host "Exists:  GPO $($g.Name)" -ForegroundColor Yellow
    } else {
        New-GPO -Name $g.Name -Comment 'Lab 4 - created by build-gpos.ps1' | Out-Null
        Write-Host "Created: GPO $($g.Name)" -ForegroundColor Green
    }
    foreach ($s in $g.Settings) {
        Set-GPRegistryValue -Name $g.Name -Key $s.Key -ValueName $s.ValueName -Type $s.Type -Value $s.Value | Out-Null
    }
    foreach ($target in $g.Links) {
        $linked = (Get-GPInheritance -Target $target).GpoLinks | Where-Object DisplayName -eq $g.Name
        if ($linked) { Write-Host "  Exists:  link to $target" -ForegroundColor Yellow }
        else { New-GPLink -Name $g.Name -Target $target | Out-Null; Write-Host "  Created: link to $target" -ForegroundColor Green }
    }
}