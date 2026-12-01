# Lab 2: Join a Windows 11 Workstation to Active Directory

## Goal
Join a Windows 11 Pro workstation to the lab.local domain built in Lab 1,
sign in as a standard domain user, and manage Active Directory and DNS
remotely from the workstation with RSAT.

## Environment
| Machine | Details |
|---|---|
| DC01 | Windows Server 2025 Server Core, UTM (bridged), static IP 192.168.1.20, AD DS + DNS |
| WIN11-01 | Windows 11 Pro 26H2 on Arm, VMware Fusion (bridged), DHCP address, DNS = DC01 (IPv4 only) |
| Host | MacBook Pro (Apple M3 Pro, 18 GB RAM) |

## What I did
1. Confirmed WIN11-01 was Windows 11 Pro and in a workgroup, and verified it could reach DC01 on DNS (TCP 53) and LDAP (TCP 389)
2. Pointed WIN11-01's DNS at DC01 and confirmed the domain's SRV records resolved (`_ldap._tcp.dc._msdcs.lab.local`)
3. Redirected new computer accounts from the default Computers container to a Workstations OU with `redircmp`
4. Created a standard user (Nina Nurse) in the Nursing OU with a forced password change at first sign-in
5. Joined WIN11-01 to lab.local and signed in as the domain user
6. Verified the join from three angles: the user (`whoami`, `klist`), the workstation (`Test-ComputerSecureChannel`, `nltest /sc_verify`) and the domain controller (`Get-ADComputer`, DNS A record)
7. Installed RSAT on Windows 11 on Arm and managed AD (ADUC) and DNS (DNS Manager) from the workstation
8. Wrote PowerShell scripts for joining a PC and for a post-join health check

## Screenshots
**DNS before and after pointing WIN11-01 at DC01**
![Before: router refuses lab.local](screenshots/03-dns-before-fails.png)
![After: DC01 resolves lab.local](screenshots/04a-dns-after-works.png)
![After: SRV record points to DC01](screenshots/04b-dns-after-works.png)

**Domain join**
![Welcome to the lab.local domain](screenshots/07-welcome-to-lab-local.png)
![Sign in to: LAB](screenshots/08-sign-in-to-lab.png)

**Verification**
![Domain user Kerberos tickets](screenshots/10-nina-whoami-klist.png)
![Join verified from the workstation](screenshots/11-join-verified-admin.png)
![verify-domain-join.ps1 health check output](screenshots/11b-verify-script-output.png)
![DC01 sees WIN11-01 in the Workstations OU](screenshots/12-dc01-sees-win11-01.png)

**Managing AD from the workstation (RSAT)**
![WIN11-01 in the Workstations OU in ADUC](screenshots/14-aduc-win11-in-workstations.png)
![WIN11-01 registered its own DNS record](screenshots/15-dns-manager-records.png)

All 15+ screenshots are in the [screenshots](screenshots/) folder.

## Scripts
- [join-domain.ps1](scripts/join-domain.ps1): joins a PC to lab.local with a prompted credential
- [verify-domain-join.ps1](scripts/verify-domain-join.ps1): post-join health check (domain, DNS, secure channel, network profile, logon server)
- [set-default-computer-ou.ps1](scripts/set-default-computer-ou.ps1): sends new computer accounts to the Workstations OU
- [create-test-user.ps1](scripts/create-test-user.ps1): creates a standard domain user with a forced password change at first sign-in

## Problems I hit and how I fixed them
| Problem | Cause | Fix |
|---|---|---|
| `Test-NetConnection` to DC01 failed; ping returned **DestinationHostUnreachable** | DC01 wasn't running. "Unreachable" (not "timed out") meant nothing answered at that IP at all, so it wasn't a firewall issue | Started DC01 and waited for AD and DNS to come up; both port tests passed |
| `nslookup lab.local` returned **Query refused** after setting DNS | My router hands out its own DNS server over IPv6, and Windows prefers IPv6, so lookups still went to the router | Disabled IPv6 on WIN11-01's adapter (lab only) so DNS went to DC01 |
| `redircmp` printed its **Usage** help instead of running | I ran two commands on one line, so it received an extra argument | Ran each command separately |
| Domain user's first sign-in password change failed with **The user name or password is incorrect** | DC01 showed `badPwdCount = 1` at the time of my attempt, so the DC received the request but the stored temporary password didn't match | Reset the password, confirmed the reset with `PasswordLastSet`, and the user signed in |
| RSAT Active Directory tools weren't listed in Windows Features on Windows 11 26H2 (Arm) | The AD tools weren't exposed in that dialog on this build | Installed them with `Enable-WindowsOptionalFeature -Online -FeatureName ActiveDirectory-DS-LDS-Tools -All` |
| ADUC showed **Naming information cannot be located** and a red X | I was signed in with a local account, which AD doesn't recognize | Signed in as the domain admin account (`LAB\rob.admin`) |

## What I learned
- **DNS is what makes a domain work.** A workstation finds its domain controller through DNS SRV records, so it must use the DC for DNS, with no router as a backup.
- **IPv6 can quietly override IPv4 settings.** Changing the IPv4 DNS server wasn't enough while the router was still advertising DNS over IPv6.
- **Computers belong in an OU, not the default container.** Group Policy can't be linked to the built-in Computers container, so I redirected new computers to a Workstations OU.
- **The secure channel is the computer's trust with the domain.** It's a machine password shared with the DC, and I verified it with `Test-ComputerSecureChannel` and `nltest`.
- **Always verify a password reset.** Checking `PasswordLastSet` and `badPwdCount` showed whether the problem was the password or the connection.
- **Admin tools run as whoever is signed in.** RSAT needs a domain account; a local admin account can't manage AD.