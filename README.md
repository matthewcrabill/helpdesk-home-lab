# Help Desk Home Lab (Active Directory + osTicket)

I set up this lab while finishing my bachelor's in IT so I could practice help desk work on real systems, not just study it for certs. It's a small Windows domain with a ticketing system, all running in VirtualBox on my laptop.

## Setup

Three VMs on one VirtualBox NAT network (10.10.10.0/24):

| VM | What it does | OS | IP |
| --- | --- | --- | --- |
| DC01 | Domain controller (AD, DNS, DHCP) and the HR file share | Windows Server 2025 | 10.10.10.10 |
| CLIENT01 | Employee PC joined to lab.internal | Windows 11 Enterprise | DHCP |
| HELPDESK01 | osTicket on Apache, MariaDB, and PHP | Ubuntu Server 24.04 | 10.10.10.20 |

```mermaid
flowchart TB
    internet((Internet))
    router["VirtualBox NAT router<br>10.10.10.1"]
    subgraph adlab["ADLab network: 10.10.10.0/24"]
        dc01["DC01<br>AD, DNS, DHCP, HR share<br>10.10.10.10"]
        client01["CLIENT01<br>Windows 11<br>IP from DHCP"]
        helpdesk01["HELPDESK01<br>osTicket<br>10.10.10.20"]
    end
    internet --- router --- adlab
    client01 -->|sign-in, DNS, DHCP| dc01
    client01 -->|osTicket in browser| helpdesk01
    helpdesk01 -->|DNS| dc01
```

![All three VMs running](screenshots/06-all-vms-running.png)

## Active Directory

I created the lab.internal domain and set up OUs for HR, Sales, Finance, and IT, with a security group for each department. The users were created with a PowerShell script that reads from a CSV file (in the [scripts](scripts) folder).

I also made a separate admin account for myself, and gave a Helpdesk group permission to reset passwords and unlock accounts in the _LAB OU. That way, normal help desk work doesn't need Domain Admin.

![OU structure](screenshots/03-aduc-ou-structure.png)

![User script output](screenshots/03-bulk-user-script.png)

![Helpdesk delegation](screenshots/03-helpdesk-delegation.png)

## Group Policy and the HR share

I set up three GPOs:

- **HR - Map H Drive** maps `\\DC01\HR` as the H: drive for the HR OU
- **Default Domain Policy** locks an account for 15 minutes after 5 bad password attempts
- **Sales - Restrict Control Panel** blocks Control Panel and Settings for the Sales team

Only the SG-HR group can get into the HR share. I set that up with share and NTFS permissions, and made a mistake along the way that I caught later (troubleshooting #4).

![GPO links](screenshots/04-gpmc-links.png)

![gpresult on CLIENT01](screenshots/05-gpresult.png)

![HR share permissions](screenshots/04-hr-share-and-ntfs.png)

## osTicket

I installed osTicket on the Ubuntu server and set up two departments (Tier 1 and Tier 2), two SLA plans (4 hours and 24 hours), and help topics that pick the department, priority, and SLA when a ticket comes in.

![Help topics](screenshots/07-help-topics.png)

## Tickets

I broke things on purpose, opened tickets as the user, then worked them as the tech. Each write-up covers what the user reported, what I checked, and how I fixed it.

- [Ticket 1: Account lockout](tickets/ticket-1-lockout.md). Priya got locked out after too many wrong passwords. I verified her identity first, then unlocked her with my help desk account.
- [Ticket 3: H: drive access denied](tickets/ticket-3-h-drive-access.md). James lost access to the HR share after being taken out of SG-HR. I found it by comparing his groups to a coworker's.
- [Ticket 5: Offboarding](tickets/ticket-5-offboarding.md). Disabled a departing employee's account, removed his groups, and moved him to the Disabled Users OU.
- [Ticket 6: Internet not working](tickets/ticket-6-dns.md). The PC had the wrong DNS server. I tracked it down with ipconfig, ping, and nslookup.

![DNS troubleshooting](screenshots/08-t6-dns-troubleshooting.png)

![Full ticket](screenshots/08-ticket-thread.png)

![Closed tickets](screenshots/08-closed-queue.png)

## Troubleshooting

The hardest part of this project wasn't the help desk work. It was getting the VMs to run on my laptop. Windows' virtualization-based security forced VirtualBox into a compatibility mode, so the Windows 11 VM wouldn't boot and the Ubuntu server froze on its first startup. I ended up running the Windows VMs in BIOS mode and blocking a few Linux drivers through GRUB.

I wrote up all 12 problems I ran into in [TROUBLESHOOTING.md](TROUBLESHOOTING.md).

## What I'd change in a real environment

- At least two domain controllers, so sign-ins and DNS don't depend on one server
- The file share on its own server instead of the DC
- A unique temporary password for each new account instead of one shared one
- Inheritance turned off on the HR folder, so NTFS blocks non-HR users too
- osTicket connected to email, so users get updates on their tickets

## Tools used

Windows Server 2025, Active Directory, Group Policy, DNS, DHCP, PowerShell, Windows 11, RSAT, Ubuntu Server, Apache, MariaDB, PHP, osTicket, VirtualBox

The temporary password in the user script is only used in this lab.
