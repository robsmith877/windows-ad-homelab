# Lab 1: Windows Server Domain Controller (lab.local)

## Goal
Build a new Active Directory forest on a Windows Server VM to serve as the
foundation for a desktop support / help desk home lab.

## Environment
- Host: MacBook Pro (Apple M3 Pro, 18 GB RAM), UTM (x86_64 emulation)
- VM: DC01, Windows Server 2025 Standard Evaluation, Server Core (no desktop)
- Network: UTM bridged to home network, static IP 192.168.1.20/24

## What I did
1. Installed Windows Server 2025 Server Core using an unattended answer file (autounattend.xml)
2. Used SConfig to set a static IP, rename the server to DC01 and verify activation
3. Installed the AD DS role and promoted DC01 to the first DC in a new forest (lab.local) with PowerShell
4. Pointed DC01's DNS at itself and confirmed a DNS forwarder for internet name resolution
5. Verified the domain with dcdiag, nslookup, Resolve-DnsName and the ActiveDirectory PowerShell module
6. Built an OU structure (IT, Nursing, Workstations, Groups, Disabled Accounts) with a PowerShell script
7. Created a named admin account in Domain Admins instead of using the built-in Administrator

## Screenshots

### 1. Server built and on the network
Windows Server 2025 Server Core running in UTM, renamed to DC01 with a static IP.

![UTM VM settings for DC01](screenshots/01-utm-vm-settings.png)
![SConfig before joining a domain (WORKGROUP)](screenshots/02-sconfig-before-domain.png)
![Static IP 192.168.1.20 set in SConfig](screenshots/04-static-ip-settings.png)

### 2. Creating the lab.local domain
Installed the AD DS role, checked prerequisites, and promoted DC01 to the first domain controller in a new forest.

![AD DS role installed](screenshots/05-adds-role-installed.png)
![Prerequisite check passed](screenshots/07-prereq-check-passed.png)
![Promoting DC01 with Install-ADDSForest](screenshots/06-promote-new-forest.png)

### 3. Signed in to the new domain
Before and after: DC01 moved from WORKGROUP to the lab.local domain.

![Sign-in screen showing LAB\Administrator](screenshots/08-login-lab-administrator.png)
![SConfig after joining lab.local](screenshots/09-sconfig-domain-lab-local.png)

### 4. DNS and domain health checks
DC01 forwards internet lookups to the router, hosts the lab.local zone, and publishes the SRV records clients use to find a domain controller.

![DNS forwarder to 192.168.1.254](screenshots/10-dns-forwarder.png)
![lab.local DNS zones and A records](screenshots/11a-dns-lab-local-zone.png)
![SRV record lookup for the domain controller](screenshots/11b-dns-lab-local-zone.png)
![DC01 in the Domain Controllers OU](screenshots/12-dc-in-domain-controllers-ou.png)
![Health checks: Get-ADDomain, nslookup, net share, dcdiag](screenshots/13-health-checks-powershell.png)

### 5. OU structure built with PowerShell
Copied create-ous.ps1 to DC01 from my Mac over the network and ran it to build the OU tree.

![create-ous.ps1 on DC01](screenshots/14-script-on-dc01.png)
![Script output creating 8 OUs](screenshots/15-ous-script-output.png)
![Final OU structure](screenshots/16-ou-tree-powershell.png)

### 6. Named admin account
Created rob.admin in the IT OU and added it to Domain Admins instead of using the built-in Administrator.

![rob.admin group membership](screenshots/17-rob-admin-domain-admins.png)

## Scripts
- [promote-dc.ps1](scripts/promote-dc.ps1): installs AD DS and creates the lab.local forest
- [create-ous.ps1](scripts/create-ous.ps1): builds the OU tree, skips OUs that already exist
- [create-admin.ps1](scripts/create-admin.ps1): creates a named Domain Admin account (prompts for the password)

## Problems I hit and how I fixed them
- **Setup kept stopping at the product key screen.** The evaluation ISO in UTM
  wouldn't continue without a key. I created an autounattend.xml answer file,
  packaged it as its own small ISO, and attached it as a second drive so Setup
  would skip that screen.
- **Setup ignored my answer file.** UTM's guest tools ISO had its own answer
  file that took priority. I ejected the guest tools ISO, rebooted from the
  install media, and Setup picked up mine.
- **Getting a script onto a server with no desktop.** I ran a temporary web
  server on my Mac (`python3 -m http.server`) and downloaded the file on DC01
  with `Invoke-WebRequest`.
- **PowerShell errors from typos.** Errors like `Select- Object` with a space
  and `.psl` instead of `.ps1`. Reading the error message showed me the exact
  spot, and I started using Tab completion to avoid typing file names.

## What I learned
- **Why a domain controller needs a static IP and uses itself for DNS.**
  Computers find the domain by asking DNS where the domain controller is. If
  DC01's IP changed, every computer would lose track of it. DC01 also points DNS
  at itself, because only it holds the lab.local records, including the SRV
  records clients use to find a DC. A forwarder to my router lets it still
  resolve internet names.
- **Installing the AD DS role is not the same as promoting the server.**
  Installing the role adds the software. Promoting (Install-ADDSForest) is what
  creates the domain, sets up DNS and turns the server into a domain controller.
- **Why companies build their own OUs.** The default Users and Computers folders
  are containers, and Group Policy can't be linked to a container. I built OUs
  by department and purpose so policies and permissions can be applied to the
  right people and devices later.
- **Managing a server with no desktop.** Server Core has no graphical tools, so
  I did everything in SConfig and PowerShell, one command at a time.
