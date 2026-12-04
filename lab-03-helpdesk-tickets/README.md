# Lab 3: Help Desk Ticket Drills in Active Directory

## Goal
Work 10 realistic hospital service desk tickets in Active Directory, end to end:
onboarding, password resets, lockouts, access requests, transfers, name changes,
offboarding, contractor expirations and bulk onboarding. Each fix was done in
Active Directory Users and Computers (ADUC) and automated in PowerShell.

## Environment
- **DC01:** Windows Server 2025 Server Core (UTM), domain `lab.local`
- **WIN11-01:** Windows 11 Pro on Arm (VMware Fusion), domain-joined, with RSAT. All admin work was done from this workstation, the way admins manage AD in production.
- **Host:** MacBook Pro (Apple M3 Pro, 18 GB RAM)

## Setup
- Added **Radiology** and **Contractors** OUs under LAB > Users
- Created six global security groups for department and application access: SG-Nursing, SG-Radiology, SG-PACS-Users, SG-Staffing-Scheduler, SG-Contractors, SG-IT-HelpDesk
- Created a **fine-grained password policy** (`PSO-Clinical-Staff`) for clinical staff groups: 12+ character complex passwords, 24-password history, lockout after 5 bad attempts for 15 minutes. Admin accounts are kept out of the lockout policy.

## Tickets worked
| Ticket | Type | Summary |
|---|---|---|
| REQ-3001 | New hire | Created user with attributes, security group and forced password change |
| REQ-3002 | New hire | Onboarded from a disabled template account |
| INC-3003 | Password reset | Verified identity, reset password, confirmed policy enforcement |
| INC-3004 | Lockout | Reproduced and investigated a lockout, unlocked the account |
| REQ-3005 | Access request | Added user to an application group; resolved a stale session token |
| REQ-3006 | Transfer | Moved OU, removed old access, added new access |
| REQ-3007 | Name change | Renamed account and sign-in name; SID and access unchanged |
| REQ-3008 | Termination | Disabled, scrambled password, removed groups, moved to Disabled Accounts |
| REQ-3009 | Contractor | Set account expiration; tested and extended it |
| REQ-3010 | Bulk onboarding | Created 20 users from CSV with duplicate and error handling |

Full resolution notes for every ticket: [tickets.md](tickets.md)

## Screenshots
![New OUs and security groups](screenshots/01-setup-ous-groups.png)
![Password reset with forced change and unlock](screenshots/07-t3-reset-password.png)
![Lockout investigation in PowerShell](screenshots/09-t4-lockout-details.png)
![Department transfer: new OU and groups](screenshots/14-t6-transfer-result.png)
![Bulk onboarding from CSV](screenshots/21-t10-bulk-output.png)
![Nursing OU after bulk onboarding](screenshots/22-t10-aduc-bulk-users.png)

All screenshots: [screenshots/](screenshots/)

## Scripts
| Script | What it does |
|---|---|
| [setup-lab3.ps1](scripts/setup-lab3.ps1) | Creates the department OUs, security groups and lockout policy; safe to run twice |
| [new-hire.ps1](scripts/new-hire.ps1) | Creates a user in the right department OU with title, groups and a forced password change; blocks duplicates |
| [copy-from-template.ps1](scripts/copy-from-template.ps1) | Onboards a new user from a template account's OU, department, company and groups |
| [reset-password.ps1](scripts/reset-password.ps1) | Resets a password with a hidden prompt, forces a change at next sign-in, unlocks if locked |
| [unlock-account.ps1](scripts/unlock-account.ps1) | Lists all locked-out accounts and unlocks the one you choose |
| [transfer-user.ps1](scripts/transfer-user.ps1) | Moves a user between departments: OU, title, department, old groups out, new groups in |
| [offboard-user.ps1](scripts/offboard-user.ps1) | Full offboarding: saves groups, disables, scrambles password, removes groups, stamps description, moves to Disabled Accounts |
| [bulk-create-users.ps1](scripts/bulk-create-users.ps1) | Creates users from [new-hires.csv](scripts/new-hires.csv); skips duplicates, logs errors per row, exports a results file |

No passwords are stored in any script or file. Temporary passwords are entered at run time with a hidden prompt (`Read-Host -AsSecureString`).

## Problems I hit and how I fixed them
- **Copy and paste from my Mac into the VM stopped working.** Copy/paste was enabled in Fusion, but the VMware Tools clipboard helper (`vmtoolsd -n vmusr`) wasn't running in my session after a restart. Restarting the VMTools service and the helper fixed it, and I used a temporary Python web server on the Mac (`python3 -m http.server`) with `Invoke-WebRequest` as a fallback for moving scripts into the VM.
- **`Stop-Process : Access is denied` and `Cannot find any service with service name 'WMTools'`.** The first was because my PowerShell window wasn't running as Administrator; the second was a typo (the service is `VMTools`). Fixed by opening Terminal (Admin) and checking names with `Get-Service *tools*`.
- **"Invalid credentials, delaying next attempt..." during the lockout drill.** This is Windows slowing down repeated sign-in attempts on the PC, not the AD lockout. After the delay, the next attempt returned the actual lockout message.
- **`Unlock-ADAccount : Cannot find an object with identity: 'maria.garica'`.** A typo in the username (garica vs garcia). Re-ran the script and copied the username from the locked-accounts list instead of retyping it.
- **User added to a group, but `whoami /groups` didn't show it.** `net user maria.garcia /domain` showed AD was correct. Her old session was still open, and Windows only reads group memberships at sign-in. A full sign-out and restart fixed it.
- **A disabled user could still sign in.** After disabling marcus.lee, a test sign-in still worked. His earlier session was still open, and unlocking a session is checked against credentials cached on the PC, not against the domain controller. After signing out all sessions and restarting, a fresh sign-in returned "Your account has been disabled."

## What I learned
- **Verify before you change an account.** Every reset or access change starts with confirming identity (for example, a one-time code to the phone number on file) or manager/HR approval, to block social engineering.
- **Group changes need a fresh sign-in.** Memberships are read into the Kerberos ticket and access token at sign-in, so users must sign out and back in after an access change.
- **Disable, don't delete.** Deleting an account permanently removes its SID; disabled accounts are kept 30-90 days. Disabling also doesn't end sessions that are already open, so offboarding should force sign-out too.
- **Transfers must remove old access, not just add new access**, or users build up permissions from every role they've held (access creep).
- **Locked, disabled and expired are different states**: too many bad passwords, turned off by an admin, or past an end date.
- **Template accounts and scripts make onboarding consistent.** A disabled template and a bulk CSV script with duplicate checks and error handling remove the manual steps where mistakes happen.
