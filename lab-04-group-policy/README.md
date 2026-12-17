# Lab 4 - Group Policy and File Shares

## Goal
Control access to department files with security groups, and manage users and workstations with Group Policy, the way a hospital IT team would. Then break things on purpose and troubleshoot them like real help desk tickets.

## Environment
| Machine | Details |
| --- | --- |
| DC01 | Windows Server 2025 Server Core in UTM (x64, emulated on an M3 MacBook Pro), 192.168.1.20, domain controller and DNS for `lab.local`. Also hosts the file share (lab only; production would use a separate file server). |
| WIN11-01 | Windows 11 Pro on Arm in VMware Fusion, joined to `lab.local`, in LAB > Computers > Workstations. Managed with RSAT (ADUC, Group Policy Management) and PowerShell remoting, so the DC console was never needed. |

## What I built

### Department file share
`\\DC01\Departments` is open to Authenticated Users at the share level; NTFS permissions on security groups do the real access control. Access-based enumeration hides folders a user can't open.

| Folder | Modify | Read only |
| --- | --- | --- |
| Departments (top level) | - | Domain Users, this folder only |
| Nursing | SG-Nursing | - |
| Radiology | SG-Radiology | - |
| IT | SG-IT-HelpDesk | - |
| Policies | SG-IT-HelpDesk | Domain Users |

Same share, different people, different folders:

| Maria (Nursing) | Nina (Radiology) |
| --- | --- |
| ![Maria's view](screenshots/06-abe-maria-view.png) | ![Nina's view](screenshots/07-abe-nina-view.png) |

### Group Policy Objects
| GPO | Linked to | What it does |
| --- | --- | --- |
| Default Domain Policy | lab.local | Account lockout: 10 bad passwords, 15-minute lockout (clinical staff keep their stricter fine-grained policy of 5) |
| User - Mapped Drives | LAB > Users | S: for everyone; N: and R: by security group using item-level targeting |
| User - Desktop Wallpaper | LAB > Users | Hospital wallpaper from `\\lab.local\NETLOGON` |
| User - Restrict Control Panel | Nursing, Radiology | Blocks Control Panel and Settings for clinical staff only (one GPO, two links) |
| Computer - Workstation Security | LAB > Computers > Workstations | Legal logon banner and 15-minute inactivity lock |

![Logon banner](screenshots/20-gpo5-logon-banner.png)

![Nina's mapped drives](screenshots/13-gpo2-nina-drives.png)

Full settings for each GPO are in [gpo-reports/](gpo-reports/).

## Tickets worked
See [tickets.md](tickets.md) for full resolution notes.

| Ticket | Problem | Root cause |
| --- | --- | --- |
| INC-4001 | User given Radiology access but no R: drive | Group membership is read into the access token at sign-in; AD had the group, her session didn't |
| INC-4002 | User can open the Nursing folder but can't save | Share permission set to Read overrode NTFS Modify (most restrictive wins) |
| INC-4003 | Workstation missing logon banner and auto-lock | PC sat in the default Computers container, which can't have GPOs linked; fixed and prevented with `redircmp` |

## Scripts
- [create-file-shares.ps1](scripts/create-file-shares.ps1) - builds the share, NTFS permissions and access-based enumeration on DC01 over PowerShell remoting
- [build-gpos.ps1](scripts/build-gpos.ps1) - creates and links the wallpaper and Control Panel GPOs as code; safe to re-run
- [gp-health-check.ps1](scripts/gp-health-check.ps1) - first-look script for "my drive or setting is missing" tickets: user and computer OU, DNS, DC reachability, token groups, mapped drives and applied GPOs, with no admin rights needed
- [export-gpo-reports.ps1](scripts/export-gpo-reports.ps1) - exports an HTML report of each lab GPO and backs up all GPOs

## Problems I hit
| Problem | Cause | Fix |
| --- | --- | --- |
| DC01 wouldn't start in UTM: "Could not read image... Resource deadlock avoided" | The install ISOs still attached to DC01's CD drives were in an iCloud-synced Documents folder, and macOS had moved them to the cloud | Cleared the ISOs from both CD drives and set the lab folder to Keep Downloaded |
| `Get-WindowsCapability -Name Rsat.GroupPolicy*` returned nothing | RSAT capability names differ on Windows 11 on Arm | `gpmc.msc` was already installed; checked by opening it first |
| No "DC01\Users" or "BUILTIN\Users" entry to remove from the folder permissions | On a domain controller the built-in Users group displays as LAB\Users | Removed the two LAB\Users entries |
| Computer Management couldn't connect to DC01's Event Viewer | Server Core blocks remote Event Log and DCOM by default | [What I did: enabled the firewall rules with `Enable-NetFirewallRule` over PowerShell remoting / let the script create the share] |
| Maria saw Radiology instead of Nursing in the share | Her account had Radiology groups (SG-Radiology, SG-PACS-Users) instead of SG-Nursing, likely from a Lab 3 transfer script run on the wrong user | Corrected her groups, signed her out and back in |
| `\\DC01\Departments` asked Nina for credentials | [Cause] | [Fix] |
| Nina's mapped drives didn't appear; gpresult showed no GPOs applied | The GPO link was correct; her sign-in predated the changes | `gpupdate /force` plus a fresh sign-out and sign-in |
| Settings didn't show "managed by your organization" for the wallpaper | The unactivated lab VM shows "activate Windows" instead | Proved the policy set it by reading `HKCU\Software\Microsoft\Windows\CurrentVersion\Policies\System` |
| `gpresult /h` returned Access Denied, even from an elevated window | Unclear; possibly specific to this Arm build | `Get-GPResultantSetOfPolicy -ReportType Html -User LAB\nina.nurse` produced the same report |
| Scripts wouldn't run for standard users | The Lab 3 execution policy only covered rob.admin (CurrentUser scope) | `Set-ExecutionPolicy RemoteSigned -Scope LocalMachine` |
| No "Run as different user" in the Windows 11 Start menu | Not offered from Start search | Used Run as administrator from the user's session and entered admin credentials |
| Effective Access couldn't evaluate permissions through the share | Remote evaluation blocked through the Departments share | Compared NTFS (`Get-Acl`) and share (`Get-SmbShareAccess`) permissions in PowerShell |
| `gpupdate` failed: "could not resolve the computer name" and "LDAP Bind function call failed" | DC01's directory services came back in a bad state after the VMs ran while the Mac slept | Clean restart of DC01, then WIN11-01; now I shut the VMs down before the Mac sleeps |

## What I learned
- User settings and computer settings must link to OUs holding that kind of object, or they never apply and nothing reports an error.
- Keep share permissions open and do the real access control in NTFS with security groups; when the two disagree, the more restrictive wins.
- Group changes don't reach a session that's already signed in. Drives and folders need a new sign-in, and a brand-new drive map can take two.
- The domain password and lockout policy has to live in a GPO linked at the domain; groups that need different rules get a fine-grained password policy.
- New PCs land in a container that can't have GPOs, so they must be moved to an OU, or redirected there with `redircmp`.
- When AD and the user's session disagree, compare both: `Get-ADPrincipalGroupMembership` for AD, `whoami /groups` for the token.
