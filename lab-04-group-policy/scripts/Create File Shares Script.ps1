# create-file-shares.ps1
# Lab 4: builds \\DC01\Departments with group-based NTFS permissions and access-based enumeration.
# Run from WIN11-01 as LAB\rob.admin. The work runs on DC01 through PowerShell remoting.
Invoke-Command -ComputerName DC01 -ScriptBlock {
    $root = 'C:\Shares\Departments'
    # Folder name = the group that gets Modify
    $folders = [ordered]@{
        'Nursing'   = 'LAB\SG-Nursing'
        'Radiology' = 'LAB\SG-Radiology'
        'IT'        = 'LAB\SG-IT-HelpDesk'
        'Policies'  = 'LAB\SG-IT-HelpDesk'
    }

    # 1. Top folder: stop inheriting from C:\, remove BUILTIN\Users, let Domain Users list this folder only
    if (Test-Path $root) { Write-Host "Exists:  $root" -ForegroundColor Yellow }
    else { New-Item -Path $root -ItemType Directory | Out-Null; Write-Host "Created: $root" -ForegroundColor Green }
    icacls $root /inheritance:d | Out-Null
    icacls $root /remove:g 'BUILTIN\Users' | Out-Null
    icacls $root /grant 'LAB\Domain Users:(RX)' | Out-Null

    # 2. Department folders: the group gets Modify on the folder, subfolders and files
    foreach ($name in $folders.Keys) {
        $path = Join-Path $root $name
        if (Test-Path $path) { Write-Host "Exists:  $path" -ForegroundColor Yellow }
        else { New-Item -Path $path -ItemType Directory | Out-Null; Write-Host "Created: $path" -ForegroundColor Green }
        icacls $path /grant "$($folders[$name]):(OI)(CI)M" | Out-Null
    }
    # Policies is read-only for everyone else
    icacls (Join-Path $root 'Policies') /grant 'LAB\Domain Users:(OI)(CI)RX' | Out-Null

    # 3. The share: open to Authenticated Users, NTFS does the real work. AccessBased hides folders users can't open.
    if (Get-SmbShare -Name 'Departments' -ErrorAction SilentlyContinue) {
        Write-Host "Exists:  share Departments" -ForegroundColor Yellow
    } else {
        New-SmbShare -Name 'Departments' -Path $root -FullAccess 'NT AUTHORITY\Authenticated Users' -Description 'Department shared folders' | Out-Null
        Write-Host "Created: share \\DC01\Departments" -ForegroundColor Green
    }
    Grant-SmbShareAccess -Name 'Departments' -AccountName 'NT AUTHORITY\Authenticated Users' -AccessRight Full -Force | Out-Null
    if (Get-SmbShareAccess -Name 'Departments' | Where-Object AccountName -eq 'Everyone') {
        Revoke-SmbShareAccess -Name 'Departments' -AccountName 'Everyone' -Force | Out-Null
    }
    Set-SmbShare -Name 'Departments' -FolderEnumerationMode AccessBased -Force

    # 4. Show the result
    Get-SmbShare -Name 'Departments' | Format-List Name, Path, FolderEnumerationMode
    Get-SmbShareAccess -Name 'Departments' | Format-Table AccountName, AccessRight -AutoSize
    foreach ($name in $folders.Keys) {
        Write-Host "`n$name" -ForegroundColor Cyan
        (Get-Acl (Join-Path $root $name)).Access | Where-Object { $_.IdentityReference -like 'LAB\*' } |
            Format-Table IdentityReference, FileSystemRights -AutoSize | Out-String | Write-Host
    }
}