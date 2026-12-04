# Lab 3 Ticket Log

Simulated hospital service desk tickets worked in the lab.local domain.
All users, names and requests are fictional.

---

### REQ-3001 | New hire account: Maria Garcia, RN
- **Requested by:** Nursing manager, 4 West
- **Date resolved:** 2026-12-02
- **Category:** Account provisioning (new hire)
- **Verification:** Confirmed the request came from the hiring manager and matched an approved new-hire start date before creating the account
- **Action taken:**
  1. Created user account `maria.garcia` (Maria Garcia) in LAB > Users > Nursing using ADUC
  2. Set a temporary password and enabled "User must change password at next logon"
  3. Populated account attributes: Title (Registered Nurse), Department (Nursing), Company (Lab Medical Center), Office (4 West), Telephone (713-555-0141) and Description
  4. Added the user to the SG-Nursing security group for standard nursing access
  5. Automated the same process with `new-hire.ps1` and tested it by creating `aisha.patel`; confirmed the script blocks duplicate accounts
- **Result / verification:** `Get-ADUser maria.garcia -Properties Title, Department, PasswordExpired` showed the correct title and department and PasswordExpired = True (password change will be forced at first sign-in). Member Of tab showed Domain Users and SG-Nursing.
- **Status:** Resolved

---

### REQ-3002 | New hire from template: Marcus Lee, Radiologic Technologist
- **Requested by:** Radiology manager
- **Date resolved:** 2026-12-03
- **Category:** Account provisioning (new hire)
- **Verification:** Confirmed the request came from the Radiology manager and matched an approved new-hire start date. Manager asked for the same access as existing rad techs.
- **Action taken:**
  1. Built a reusable template account, `_template.radtech`, in LAB > Users > Radiology: Department (Radiology), Company (Lab Medical Center), groups SG-Radiology and SG-PACS-Users. Left the template **disabled** so it can never be signed in to, with "must change password at next logon" set so copies inherit it.
  2. Copied the template in ADUC to create `marcus.lee` (Marcus Lee) with a temporary password, "must change password at next logon" checked, and "Account is disabled" unchecked
  3. Confirmed group memberships, Department and Company copied from the template. Added Job Title (Radiologic Technologist) by hand, since ADUC doesn't copy the title.
  4. Automated template-based onboarding with `copy-from-template.ps1`, which reads the template's OU, department, company and groups and applies them to the new user. Tested it by creating `priya.shah`.
- **Result / verification:** Marcus's Member Of tab showed Domain Users, SG-Radiology and SG-PACS-Users, matching the template. Account enabled, with a password change required at first sign-in. Script test created `priya.shah` with the same groups.
- **Why a template:** "Same access as the others" requests are error-prone when groups are added by hand. A disabled template keeps every new rad tech's access consistent and makes onboarding faster.
- **Status:** Resolved

---

### INC-3003 | Forgot password: Nina Nurse
- **Reported by:** Nina Nurse (4 West), by phone
- **Date resolved:** 2026-12-03
- **Category:** Password reset
- **Issue:** User returned from vacation, could not remember her password and could not sign in to the nurses' station workstation.
- **Verification:** Verified caller identity by sending a one-time code to the mobile number on file in HR records; caller read the code back before the reset. (Simulated: no SMS system in the lab.)
- **Action taken:**
  1. Located the account with ADUC's Find Users, Contacts, and Groups search (lab.local, name "nina")
  2. Checked the account's lockout status in the Reset Password dialog: Unlocked
  3. Reset the password to a temporary password, checked "User must change password at next logon", and checked "Unlock the user's account" as a precaution
  4. Automated the process with `reset-password.ps1`, which resets the password with a hidden prompt (Read-Host), forces a change at next sign-in, and unlocks the account if it's locked. Tested it on `aisha.patel`.
- **Result / verification:** ADUC confirmed "The password for Nina Nurse has been changed." User signed in to WIN11-01 with the temporary password and was prompted to set a new one. An 8-character password was rejected, confirming the PSO-Clinical-Staff 12-character minimum is enforced; a compliant 12+ character password was accepted. Script test showed PasswordExpired = True and LockedOut = False for aisha.patel.
- **Status:** Resolved

---

### INC-3004 | Account locked out: Maria Garcia
- **Reported by:** Maria Garcia (4 West), by phone
- **Date resolved:** 2026-12-03
- **Category:** Account lockout
- **Issue:** User reported "my account is locked" while sure she was typing the right password.
- **Verification:** Verified caller identity by sending a one-time code to the mobile number on file in HR records; caller read the code back before any account changes. (Simulated: no SMS system in the lab.)
- **Investigation:**
  1. Reproduced the issue on WIN11-01 with 5 bad password attempts. After repeated failures Windows showed "Invalid credentials, delaying next attempt..." (a local sign-in delay on the PC, not the AD lockout itself). The next attempt returned "The referenced account is currently locked out and may not be logged on to."
  2. Confirmed the lockout from the admin side with `Search-ADAccount -LockedOut` (maria.garcia was the only locked account) and `Get-ADUser -Properties LockedOut, BadLogonCount, LastBadPasswordAttempt, AccountLockoutTime`
  3. Checked event ID 4740 in DC01's Security log to identify the source of the lockout: Caller Computer Name = WIN11-01
  4. Confirmed the lockout was caused by PSO-Clinical-Staff (threshold 5 bad attempts, 15-minute lockout)
- **Action taken:**
  1. Unlocked the account in ADUC (Properties > Account > Unlock account). No password reset was needed, since the user knew her password.
  2. Repeated the lockout and resolved it with `unlock-account.ps1`, which lists all locked accounts and prompts for the one to unlock
  3. First script run failed with "Cannot find an object with identity: 'maria.garica'" because of a typo in the username. Re-ran it and copied the username from the script's locked-accounts list to avoid retyping it.
- **Result / verification:** Script returned LockedOut = False. User signed in to WIN11-01 successfully and set a permanent password.
- **Notes:** A lockout (too many bad attempts) is different from a forgotten password. Don't reset a password the user still knows. For repeat lockouts, event 4740 identifies the device sending bad passwords (often an old password saved on a phone, mapped drive or second PC).
- **Status:** Resolved

---

### REQ-3005 | Access request: staffing scheduler for Maria Garcia
- **Requested by:** Nina Nurse, unit manager (approver)
- **Date resolved:** 2026-12-03
- **Category:** Access request
- **Request:** User is taking on charge nurse shifts and needs access to the nurse staffing scheduler.
- **Verification:** Confirmed the request was approved by the user's unit manager before granting access. Access to the scheduler is controlled by the SG-Staffing-Scheduler security group.
- **Action taken:**
  1. Recorded the user's groups before the change by running `whoami /groups | findstr SG-` in her session on WIN11-01: SG-Nursing only
  2. Added `maria.garcia` to SG-Staffing-Scheduler in ADUC (equivalent PowerShell: `Add-ADGroupMember -Identity SG-Staffing-Scheduler -Members maria.garcia`)
- **Problem encountered:** After the change, the user signed back in, but `whoami /groups` still showed only SG-Nursing. `net user maria.garcia /domain` confirmed SG-Staffing-Scheduler was listed under Global Group memberships, so the AD change was correct. Cause: the user's original session was still active (resumed rather than signed out), and Windows reads group memberships into the Kerberos ticket and access token only at sign-in, so the session kept the old group list.
- **Resolution:** Fully signed the user out and restarted WIN11-01 to clear the old session, then signed in fresh as maria.garcia.
- **Result / verification:** `whoami /groups | findstr SG-` showed both SG-Nursing and SG-Staffing-Scheduler.
- **Notes:** After any group or access change, the user must fully sign out and back in (or restart). Lock or Switch user is not enough. "I was added to the group but still can't get in" is a common follow-up ticket; checking `net user <user> /domain` (AD side) against `whoami /groups` (session side) quickly shows whether the problem is the AD change or a stale session.
- **Status:** Resolved

---

### REQ-3006 | Department transfer: Nina Nurse, Nursing to Radiology
- **Requested by:** HR
- **Date resolved:** 2026-12-03
- **Category:** User transfer / access change
- **Request:** User is transferring from 4 West Nursing to Radiology as an Interventional Radiology (IR) nurse, effective today. Needs Radiology and PACS access; 4 West access to be removed.
- **Verification:** Confirmed the transfer with HR and the new department's effective date before changing access.
- **Action taken:**
  1. Moved the account from LAB > Users > Nursing to LAB > Users > Radiology in ADUC (right-click > Move)
  2. Updated account attributes: Job Title (IR Nurse), Department (Radiology)
  3. Removed the old department access: SG-Nursing
  4. Added the new department access: SG-Radiology and SG-PACS-Users
  5. Confirmed the password and lockout policy still applies after the move: `Get-ADUserResultantPasswordPolicy nina.nurse` returned PSO-Clinical-Staff, now applied through SG-Radiology
  6. Automated transfers with `transfer-user.ps1`, which removes old groups, adds new groups, updates title and department, moves the account to the new department OU, and prints group memberships before and after. Tested it by transferring `aisha.patel` from Nursing to Radiology.
- **Result / verification:** Nina appears in the Radiology OU with Title = IR Nurse and Department = Radiology. Member Of showed Domain Users, SG-Radiology and SG-PACS-Users, with SG-Nursing removed. Script test showed aisha.patel's before/after group lists and new OU location.
- **Notes:** A transfer is three changes: move the account, update its details, and swap the groups. Removing old access matters as much as adding new access; only adding groups leads to access creep, where users build up permissions from every role they've held. Because the PSO is linked to all clinical department groups, the user stayed under the same password and lockout rules after the move.
- **Status:** Resolved

---

### REQ-3007 | Name change: Maria Garcia to Maria Lopez
- **Requested by:** HR
- **Date resolved:** 2026-12-03
- **Category:** Account update (legal name change)
- **Request:** User's legal name changed after marriage; payroll already updated. Account to be updated to match.
- **Verification:** Confirmed the name change with HR (payroll record already updated) before changing the account.
- **Action taken:**
  1. Recorded the account's SID before the change with `Get-ADUser maria.garcia | Select-Object Name, SID`
  2. Renamed the account in ADUC (right-click > Rename) and completed the Rename User dialog: Full name and Display name (Maria Lopez), Last name (Lopez), User logon name (`maria.lopez@lab.local`), pre-Windows 2000 logon name (`maria.lopez`)
  3. Confirmed the change with `Get-ADUser maria.lopez | Select-Object Name, SamAccountName, UserPrincipalName, SID`
- **Result / verification:** SID was identical before and after the rename, so group memberships and access were unchanged. User signed in to WIN11-01 as `LAB\maria.lopez` with her existing password; `whoami` returned `lab\maria.lopez` and `whoami /groups | findstr SG-` showed the same groups as before (SG-Nursing, SG-Staffing-Scheduler).
- **User communication:** Advised the user that her sign-in name is now maria.lopez and her password is unchanged.
- **Notes:** Permissions are tied to the account's SID, not its name, so a rename keeps all access. The user's profile folder on the workstation stays C:\Users\maria.garcia; this is expected and should not be renamed, or the profile breaks. In production, the ticket would also be routed to the email and EHR teams to update the name in those systems.
- **Status:** Resolved

---

### REQ-3008 | Termination: Marcus Lee
- **Requested by:** HR
- **Date resolved:** 2026-12-03
- **Category:** Offboarding / account termination
- **Request:** User resigned; last day is today. All access to be removed at 5 PM.
- **Verification:** Confirmed the termination and effective time with HR before making changes.
- **Action taken:**
  1. Recorded the user's group memberships for the record before removing them: SG-Radiology, SG-PACS-Users (plus Domain Users, the primary group)
  2. Disabled the account in ADUC (right-click > Disable Account)
  3. Reset the password to a long random value known to no one, so the old password can't be used if the account is ever re-enabled by mistake
  4. Removed all group memberships except Domain Users (primary group, can't be removed)
  5. Set Description to "Disabled 2026-12-03 per REQ-3008 - resigned"
  6. Moved the account to LAB > Disabled Accounts
  7. Automated all of these steps with `offboard-user.ps1`, which saves the group list to a log file, disables the account, scrambles the password, removes groups, stamps the description and moves the account. Tested it on `priya.shah`.
- **Problem encountered:** After disabling the account, a test sign-in as marcus.lee on WIN11-01 **still succeeded**, even though ADUC showed the account as disabled ("Enable Account" in the right-click menu, `Enabled = False`). Cause: Windows did not check with the domain controller. The user's earlier session was still open (left running with Switch user), and unlocking an existing session is checked against credentials cached on the PC, not against AD. Cached credentials are also used if the domain controller doesn't respond in time.
- **Resolution:** Signed the user's session out, signed out all other open sessions, and restarted WIN11-01. A fresh sign-in attempt as marcus.lee then returned "Your account has been disabled. Please see your system administrator."
- **Result / verification:** Account shows Enabled = False, no group memberships beyond Domain Users, the termination description, and its new location in Disabled Accounts. Script test on priya.shah returned Enabled = False and Groups = 0, and moved the account to Disabled Accounts.
- **Notes:** Accounts are disabled, not deleted. Deleting permanently removes the SID, orphans file ownership, and makes a rehire a brand-new identity; disabled accounts are typically kept 30-90 days, then deleted. Disabling an account does **not** end sessions that are already open or stop cached sign-ins on a PC that can't reach a domain controller, so offboarding should also force sign-out of active sessions (and, for cloud accounts, revoke sign-in sessions in Entra ID).
- **Status:** Resolved

---

### REQ-3009 | Contractor account with end date: Jordan Taylor, Travel RN
- **Requested by:** Staffing office
- **Date resolved:** 2026-12-03
- **Category:** Account provisioning (contractor)
- **Request:** Travel RN from an agency partner starts a 13-week contract Monday, Dec 7, 2026. Contract ends Friday, March 5, 2027. Access must end automatically on that date.
- **Verification:** Confirmed the contract start and end dates with the staffing office before creating the account.
- **Action taken:**
  1. Created `jordan.taylor` in LAB > Users > Contractors with `new-hire.ps1`: Title (Travel RN (Contract)), Department (Contractors), groups SG-Nursing and SG-Contractors, temporary password with "must change at next logon"
  2. Set the account expiration in ADUC (Properties > Account > Account expires > End of: Friday, March 5, 2027). PowerShell equivalent: `Set-ADAccountExpiration -Identity jordan.taylor -DateTime "2027-03-06"` ("End of March 5" means the account expires at the start of March 6)
  3. Set Description to "Travel RN - contract ends 2027-03-05"
  4. Tested the expiration: temporarily set the expiration date to yesterday with `Set-ADAccountExpiration -DateTime (Get-Date).AddDays(-1)`. A sign-in attempt on WIN11-01 returned "Your account has expired. Please see your system administrator."
- **Follow-up (contract extension):** Staffing office extended the contract 4 weeks. Updated the expiration with `Set-ADAccountExpiration -Identity jordan.taylor -DateTime "2027-04-03"` (end of Friday, April 2, 2027).
- **Result / verification:** `Search-ADAccount -AccountExpiring -TimeSpan 150.00:00:00` listed jordan.taylor with the new expiration date. Account is enabled and active until the contract ends.
- **Notes:** An expiration date shuts off contractor access automatically, so access doesn't outlive the contract if no termination ticket is filed. Locked = too many bad passwords (temporary); Disabled = turned off by an admin (usually a termination); Expired = passed its end date (usually a contractor). The `Search-ADAccount -AccountExpiring` report helps staffing renew contracts before access lapses.
- **Status:** Resolved

---

### REQ-3010 | Bulk onboarding: new graduate nurse and rad tech cohort
- **Requested by:** Nursing education
- **Date resolved:** 2026-12-03
- **Category:** Account provisioning (bulk)
- **Request:** New graduate nurse cohort and 6 new radiologic technologists start orientation Monday. Spreadsheet of new hires attached; all accounts needed by Friday.
- **Verification:** Confirmed the new-hire list came from Nursing education and matched the orientation start date before creating accounts.
- **Action taken:**
  1. Saved the attached list as `new-hires.csv` (columns: FirstName, LastName, Department, Title, Groups; multiple groups separated by semicolons). 22 rows.
  2. Reviewed the list before running it and found two problem rows: Aisha Patel already had an account, and Noah Price was listed under Pharmacy, a department with no OU in the domain
  3. Ran `bulk-create-users.ps1`, which for each row builds the username (first.last), places the user in the department OU, sets title, department, company and description, sets one temporary password with "must change at next logon", and adds the listed groups. The script skips existing accounts, catches errors without stopping the run, and exports a results file (`bulk-create-results.csv`).
- **Result / verification:**
  - Summary: **20 Created, 1 Skipped, 1 Failed**
  - Skipped: aisha.patel (account already exists), so no duplicate was created
  - Failed: noah.price (Pharmacy OU does not exist). Sent back to Nursing education to confirm the correct department before creating the account.
  - Verified with `Get-ADUser -Filter * -SearchBase` counts for the Nursing and Radiology OUs and `Get-ADGroupMember SG-PACS-Users`, which listed all 6 new rad techs. ADUC showed the new accounts in LAB > Users > Nursing and Radiology.
- **Notes:** Creating 20 accounts by hand takes over an hour and invites typos; the script does it in minutes, the same way every time. Real spreadsheets often contain duplicates and bad data, so a bulk script needs to check for existing accounts, handle errors per row, and produce a results file to send back to the requester. The temporary password was entered with a hidden prompt (Read-Host) and is never stored in the script or the CSV.
- **Status:** Resolved (1 account pending department confirmation)
