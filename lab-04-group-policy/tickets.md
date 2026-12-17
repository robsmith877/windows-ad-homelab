# Lab 4 - Ticket Log

Resolution notes for the Group Policy and file share tickets worked in Lab 4. Same format as the Lab 3 ticket log.

---

### INC-4001 - Missing R: drive after access change (Maria Lopez)

- **Reported:** Maria Lopez (4 West, Nursing) was approved for Radiology cross-training. After IT added her access, she had no R: drive and could not open the Radiology folder on \\DC01\Departments.
- **Verification:** Access approved by the 4 West unit manager before the change (simulated). Worked the ticket in the user's session without signing her out, using Run as administrator with LAB\rob.admin credentials.
- **Change made:** Added maria.lopez to SG-Radiology with `Add-ADGroupMember -Identity SG-Radiology -Members maria.lopez`.
- **Investigation:**
  - Ran `gpupdate /force` as the user. R: still did not map.
  - Ran `gp-health-check.ps1` in her session: user and computer in the correct OUs, DC01 reachable, User - Mapped Drives applied from DC01, but SG-Radiology was missing from her sign-in token (only SG-Nursing and SG-Staffing-Scheduler). Mapped drives showed only N: and S:.
  - Confirmed in AD with `Get-ADPrincipalGroupMembership maria.lopez`: SG-Radiology was listed. AD and the token disagreed.
- **Root cause:** Group memberships are copied into the user's access token at sign-in. The R: drive map uses item-level targeting on SG-Radiology, and the Radiology folder's NTFS permissions check the same token, so the group change had no effect on the existing session.
- **Resolution:** User fully signed out (not Switch user) and signed back in. Token then included SG-Radiology. Ran `gpupdate /force` and signed in once more; R: mapped to \\DC01\Departments\Radiology and the health check listed N:, R: and S: with all three user GPOs applied.
- **Note:** The drive appeared only on the second sign-in after the token updated. Windows lets users reach the desktop before Group Policy finishes, so drive map changes can take an extra sign-in.
- **Prevention:** Add "sign out and back in" to the closing message for every access request. Consider enabling *Always wait for the network at computer startup and logon* (Computer Configuration > Policies > Administrative Templates > System > Logon) in the Computer - Workstation Security GPO so new drives map on the first sign-in.
- **Lab clean-up:** Removed maria.lopez from SG-Radiology after testing; confirmed with `Get-ADPrincipalGroupMembership`.
- **Evidence:** screenshots/25-inc4001-token-missing-group.png

---

### INC-4002 - Can open the Nursing folder but can't save (Maria Lopez)

- **Reported:** Maria Lopez (4 West, Nursing) could open the N: drive and see its files, but every attempt to create or save a file returned Access Denied.
- **Verification:** Confirmed the caller's identity and that she is a current Nursing staff member who should have write access to the Nursing folder (simulated). Worked the ticket in the user's session using Run as administrator with LAB\rob.admin credentials.
- **Investigation:**
  - Confirmed the user is in SG-Nursing, so group membership was not the cause.
  - Tried the Effective Access tab on \\DC01\Departments\Nursing. Windows could not evaluate effective access through the Departments share ("You do not have permission to evaluate effective access rights for the remote resource"). The \\DC01\C$ admin share was not an option from the user's own Explorer window because it requires admin rights.
  - Checked both permission layers from an elevated PowerShell window with PowerShell remoting:
    - NTFS on C:\Shares\Departments\Nursing: `LAB\SG-Nursing - Modify`
    - Share permissions on Departments (`Get-SmbShareAccess`): `Authenticated Users - Read`
- **Root cause:** The Departments share permission had been changed from Full Control to Read. When share and NTFS permissions differ, the more restrictive one wins, so the share's Read overrode the user's NTFS Modify for anyone connecting over the network.
- **Resolution:** Set the share permission back to Full Control for Authenticated Users on DC01 (`Revoke-SmbShareAccess` then `Grant-SmbShareAccess -AccessRight Full`) and confirmed with `Get-SmbShareAccess`. User signed out and back in and successfully created and saved a file on N:.
- **Prevention:** Keep share permissions open (Authenticated Users, Full Control) and control access only through NTFS permissions on security groups, so there is one place to check. Document share permission changes through change control.
- **Evidence:** screenshots/26-inc4002-share-vs-ntfs.png

---

### INC-4003 - Workstation missing logon banner and auto-lock (WIN11-01)

- **Reported:** Compliance walk-through found a nursing station PC (WIN11-01) with no security banner at sign-in and no 15-minute auto-lock.
- **Verification:** Request came from the Compliance team through the ticket queue; no user account changes involved (simulated).
- **Investigation:**
  - Restarted WIN11-01: no logon banner shown.
  - Ran `gpresult /r /scope:computer` in an elevated window. The computer's location showed `CN=WIN11-01,CN=Computers,DC=lab,DC=local` instead of the Workstations OU, and Computer - Workstation Security was missing from Applied Group Policy Objects.
- **Root cause:** The computer object was in the default Computers container, where newly joined PCs land. It is a container, not an OU, so GPOs cannot be linked to it, and any PC left there misses every workstation GPO.
- **Resolution:** Moved WIN11-01 back to the Workstations OU with `Move-ADObject -TargetPath 'OU=Workstations,OU=Computers,OU=LAB,DC=lab,DC=local'`, ran `gpupdate /force` and restarted. The logon banner returned and gpresult listed Computer - Workstation Security.
- **Prevention:** Ran `redircmp 'OU=Workstations,OU=Computers,OU=LAB,DC=lab,DC=local'` on DC01 ("Redirection was successful"), so newly joined computers now land in the Workstations OU and get workstation GPOs from their first startup.
- **Related issue found while working this ticket:** Before the drill, `gpupdate /force` failed for both computer and user policy ("Windows could not resolve the computer name" and "LDAP Bind function call failed"), even with WIN11-01 back in Workstations. DC01 was reachable, the clocks were within a minute and `Test-ComputerSecureChannel` returned True. Cause: the VMs had been left running while the host Mac slept, and DC01's directory services came back in a bad state. Fixed with a clean restart of DC01, then WIN11-01; gpupdate then succeeded. Prevention: shut down the lab VMs before the host sleeps.
- **Evidence:** screenshots/27-inc4003-wrong-ou.png
