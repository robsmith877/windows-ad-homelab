{\rtf1\ansi\ansicpg1252\cocoartf2907
\cocoatextscaling0\cocoaplatform0{\fonttbl\f0\froman\fcharset0 Times-Bold;\f1\froman\fcharset0 Times-Roman;}
{\colortbl;\red255\green255\blue255;\red0\green0\blue0;}
{\*\expandedcolortbl;;\cssrgb\c0\c0\c0;}
{\*\listtable{\list\listtemplateid1\listhybrid{\listlevel\levelnfc23\levelnfcn23\leveljc0\leveljcn0\levelfollow0\levelstartat0\levelspace360\levelindent0{\*\levelmarker \{disc\}}{\leveltext\leveltemplateid1\'01\uc0\u8226 ;}{\levelnumbers;}\fi-360\li720\lin720 }{\listname ;}\listid1}
{\list\listtemplateid2\listhybrid{\listlevel\levelnfc0\levelnfcn0\leveljc0\leveljcn0\levelfollow0\levelstartat1\levelspace360\levelindent0{\*\levelmarker \{decimal\}}{\leveltext\leveltemplateid101\'01\'00;}{\levelnumbers\'01;}\fi-360\li720\lin720 }{\listname ;}\listid2}
{\list\listtemplateid3\listhybrid{\listlevel\levelnfc23\levelnfcn23\leveljc0\leveljcn0\levelfollow0\levelstartat0\levelspace360\levelindent0{\*\levelmarker \{disc\}}{\leveltext\leveltemplateid201\'01\uc0\u8226 ;}{\levelnumbers;}\fi-360\li720\lin720 }{\listname ;}\listid3}
{\list\listtemplateid4\listhybrid{\listlevel\levelnfc23\levelnfcn23\leveljc0\leveljcn0\levelfollow0\levelstartat0\levelspace360\levelindent0{\*\levelmarker \{disc\}}{\leveltext\leveltemplateid301\'01\uc0\u8226 ;}{\levelnumbers;}\fi-360\li720\lin720 }{\listname ;}\listid4}}
{\*\listoverridetable{\listoverride\listid1\listoverridecount0\ls1}{\listoverride\listid2\listoverridecount0\ls2}{\listoverride\listid3\listoverridecount0\ls3}{\listoverride\listid4\listoverridecount0\ls4}}
\margl1440\margr1440\vieww11520\viewh8400\viewkind0
\deftab720
\pard\pardeftab720\sa321\partightenfactor0

\f0\b\fs48 \cf0 \expnd0\expndtw0\kerning0
\outl0\strokewidth0 \strokec2 Lab 1: Windows Server Domain Controller (lab.local)\
\pard\pardeftab720\sa298\partightenfactor0

\fs36 \cf0 Goal\
\pard\pardeftab720\sa240\partightenfactor0

\f1\b0\fs24 \cf0 Build a new Active Directory forest on a Windows Server VM to serve as the\uc0\u8232 foundation for a desktop support / help desk home lab.\
\pard\pardeftab720\sa298\partightenfactor0

\f0\b\fs36 \cf0 Environment\
\pard\tx220\tx720\pardeftab720\li720\fi-720\partightenfactor0
\ls1\ilvl0
\f1\b0\fs24 \cf0 \kerning1\expnd0\expndtw0 \outl0\strokewidth0 {\listtext	\uc0\u8226 	}\expnd0\expndtw0\kerning0
\outl0\strokewidth0 \strokec2 Host: MacBook Pro (Apple M3 Pro, 18 GB RAM), UTM (x86_64 emulation)\
\ls1\ilvl0\kerning1\expnd0\expndtw0 \outl0\strokewidth0 {\listtext	\uc0\u8226 	}\expnd0\expndtw0\kerning0
\outl0\strokewidth0 \strokec2 VM: DC01, Windows Server 2025 Standard Evaluation, Server Core (no desktop)\
\ls1\ilvl0\kerning1\expnd0\expndtw0 \outl0\strokewidth0 {\listtext	\uc0\u8226 	}\expnd0\expndtw0\kerning0
\outl0\strokewidth0 \strokec2 Network: UTM bridged to home network, static IP 192.168.1.20/24\
\pard\tx720\pardeftab720\partightenfactor0
\cf0 \
\pard\pardeftab720\sa298\partightenfactor0

\f0\b\fs36 \cf0 \strokec2 What I did\
\pard\tx220\tx720\pardeftab720\li720\fi-720\partightenfactor0
\ls2\ilvl0
\f1\b0\fs24 \cf0 \kerning1\expnd0\expndtw0 \outl0\strokewidth0 {\listtext	1	}\expnd0\expndtw0\kerning0
\outl0\strokewidth0 \strokec2 Installed Windows Server 2025 Server Core using an unattended answer file (autounattend.xml)\
\ls2\ilvl0\kerning1\expnd0\expndtw0 \outl0\strokewidth0 {\listtext	2	}\expnd0\expndtw0\kerning0
\outl0\strokewidth0 \strokec2 Used SConfig to set a static IP, rename the server to DC01 and verify activation\
\ls2\ilvl0\kerning1\expnd0\expndtw0 \outl0\strokewidth0 {\listtext	3	}\expnd0\expndtw0\kerning0
\outl0\strokewidth0 \strokec2 Installed the AD DS role and promoted DC01 to the first DC in a new forest (lab.local) with PowerShell\
\ls2\ilvl0\kerning1\expnd0\expndtw0 \outl0\strokewidth0 {\listtext	4	}\expnd0\expndtw0\kerning0
\outl0\strokewidth0 \strokec2 Pointed DC01's DNS at itself and confirmed a DNS forwarder for internet name resolution\
\ls2\ilvl0\kerning1\expnd0\expndtw0 \outl0\strokewidth0 {\listtext	5	}\expnd0\expndtw0\kerning0
\outl0\strokewidth0 \strokec2 Verified the domain with dcdiag, nslookup, Resolve-DnsName and the ActiveDirectory PowerShell module\
\ls2\ilvl0\kerning1\expnd0\expndtw0 \outl0\strokewidth0 {\listtext	6	}\expnd0\expndtw0\kerning0
\outl0\strokewidth0 \strokec2 Built an OU structure (IT, Nursing, Workstations, Groups, Disabled Accounts) with a PowerShell script\
\ls2\ilvl0\kerning1\expnd0\expndtw0 \outl0\strokewidth0 {\listtext	7	}\expnd0\expndtw0\kerning0
\outl0\strokewidth0 \strokec2 Created a named admin account in Domain Admins instead of using the built-in Administrator\
\pard\tx720\pardeftab720\partightenfactor0
\cf0 \strokec2 \
\
## Screenshots\
\
### 1. Server built and on the network\
Windows Server 2025 Server Core running in UTM, renamed to DC01 with a static IP.\
\
![SConfig before joining a domain (WORKGROUP)](screenshots/02-sconfig-before-domain.png)\
![Static IP 192.168.1.20 set in SConfig](screenshots/04-static-ip-settings.png)\
\
### 2. Creating the lab.local domain\
Installed the AD DS role, checked prerequisites, and promoted DC01 to the first domain controller in a new forest.\
\
![AD DS role installed](screenshots/05-adds-role-installed.png)\
![Prerequisite check passed](screenshots/07-prereq-check-passed.png)\
![Promoting DC01 with Install-ADDSForest](screenshots/06-promote-new-forest.png)\
\
### 3. Signed in to the new domain\
Before and after: DC01 moved from WORKGROUP to the lab.local domain.\
\
![Sign-in screen showing LAB\\Administrator](screenshots/08-login-lab-administrator.png)\
![SConfig after joining lab.local](screenshots/09-sconfig-domain-lab-local.png)\
\
### 4. DNS and domain health checks\
DC01 forwards internet lookups to the router, hosts the lab.local zone, and publishes the SRV records clients use to find a domain controller.\
\
![DNS forwarder to 192.168.1.254](screenshots/10-dns-forwarder.png)\
![lab.local DNS zones and A records](screenshots/11a-dns-lab-local-zone.png)\
![SRV record lookup for the domain controller](screenshots/11b-dns-lab-local-zone.png)\
![DC01 in the Domain Controllers OU](screenshots/12-dc-in-domain-controllers-ou.png)\
![Health checks: Get-ADDomain, nslookup, net share, dcdiag](screenshots/13-health-checks-powershell.png)\
\
### 5. OU structure built with PowerShell\
Copied create-ous.ps1 to DC01 from my Mac over the network and ran it to build the OU tree.\
\
![create-ous.ps1 on DC01](screenshots/14-script-on-dc01.png)\
![Script output creating 8 OUs](screenshots/15-ous-script-output.png)\
![Final OU structure](screenshots/16-ou-tree-powershell.png)\
\
### 6. Named admin account\
Created rob.admin in the IT OU and added it to Domain Admins instead of using the built-in Administrator.\
\
![rob.admin group membership](screenshots/17-rob-admin-domain-admins.png)\
\
\pard\pardeftab720\sa298\partightenfactor0

\f0\b\fs36 \cf0 \strokec2 Scripts\
\pard\tx220\tx720\pardeftab720\li720\fi-720\partightenfactor0
\ls3\ilvl0
\f1\b0\fs24 \cf0 \kerning1\expnd0\expndtw0 \outl0\strokewidth0 {\listtext	\uc0\u8226 	}\expnd0\expndtw0\kerning0
\outl0\strokewidth0 \strokec2 [promote-dc.ps1](scripts/promote-dc.ps1): installs AD DS and creates the lab.local forest\
\ls3\ilvl0\kerning1\expnd0\expndtw0 \outl0\strokewidth0 {\listtext	\uc0\u8226 	}\expnd0\expndtw0\kerning0
\outl0\strokewidth0 \strokec2 [create-ous.ps1](scripts/create-ous.ps1): builds the OU tree, skips OUs that already exist\
\ls3\ilvl0\kerning1\expnd0\expndtw0 \outl0\strokewidth0 {\listtext	\uc0\u8226 	}\expnd0\expndtw0\kerning0
\outl0\strokewidth0 \strokec2 [create-admin.ps1](scripts/create-admin.ps1): creates a named Domain Admin account (prompts for the password)\
\pard\tx720\pardeftab720\partightenfactor0
\cf0 \
\pard\pardeftab720\sa298\partightenfactor0

\f0\b\fs36 \cf0 \strokec2 Problems I hit and how I fixed them\
\pard\tx220\tx720\pardeftab720\li720\fi-720\partightenfactor0
\ls4\ilvl0
\f1\b0\fs24 \cf0 \kerning1\expnd0\expndtw0 \outl0\strokewidth0 {\listtext	\uc0\u8226 	}\expnd0\expndtw0\kerning0
\outl0\strokewidth0 \strokec2 Windows Server for ARM is only a preview build and didn't work out on Apple Silicon, I switched to the official x64 evaluation in UTM.\
\ls4\ilvl0\kerning1\expnd0\expndtw0 \outl0\strokewidth0 {\listtext	\uc0\u8226 	}\expnd0\expndtw0\kerning0
\outl0\strokewidth0 \strokec2 Couldn\'92t sign in with Ctrl+Alt+Del on a Mac keyboard. Found that Control + Option + Fn + Delete sends it to the VM\
\ls4\ilvl0\kerning1\expnd0\expndtw0 \outl0\strokewidth0 {\listtext	\uc0\u8226 	}VM booted into the UEFI Shell instead of Windows. Used exit > Bott Manager to pick the correct disk\
{\listtext	\uc0\u8226 	}\expnd0\expndtw0\kerning0
\outl0\strokewidth0 \strokec2 PowerShell errors from typos and merged commands. For example, Select- Object with a space, .psl instead of .ps1, and two commands pasted onto one line. Fixed by reading the error message, which pointed to the exact spot, and by using Tab completion to avoid typing file names.\
\ls4\ilvl0\kerning1\expnd0\expndtw0 \outl0\strokewidth0 {\listtext	\uc0\u8226 	}\expnd0\expndtw0\kerning0
\outl0\strokewidth0 \strokec2 Needed to get a script from my Mac onto a server with no desktop
\f0\b \strokec2 .
\f1\b0 \strokec2  Ran a temporary web server on the Mac (python3 -m http.server) and downloaded the file with Invoke-WebRequest.\
\pard\tx720\pardeftab720\partightenfactor0
\cf0 \strokec2 \
## What I learned\
\
- **Why companies build their own OUs.**\
  The default Users and Computers folders are containers, and you can't link\
  Group Policy to a container. I built OUs by department and purpose (IT,\
  Nursing, Workstations, Disabled Accounts) so policies and permissions can be\
  applied to the right people and devices later.\
\
- **Managing a server with no desktop.**\
  Server Core has no Server Manager or graphical tools, so I did everything in\
  SConfig and PowerShell. I learned to read error messages carefully, run one\
  command at a time, and use Tab completion. Most of my errors were typos the\
  error message pointed straight to.\
\
- **Scripting makes work repeatable.**\
  I wrote create-ous.ps1 to build the whole OU structure in one run. It checks\
  for OUs that already exist, so it's safe to run more than once.\
\pard\pardeftab720\partightenfactor0
\cf0 \strokec2 \
}