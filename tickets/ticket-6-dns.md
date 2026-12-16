# Ticket 6: Internet not working (DNS)

- **Help topic:** Network / Internet Issue
- **Priority:** High
- **SLA:** Priority - 4 hours
- **Opened by:** Maria Lopez, through the osTicket user portal

## What the user reported

None of Maria's websites would load, and the help desk page wouldn't open by name either. It only opened when she typed the IP address (http://10.10.10.20). That was the first clue.

## How I set it up

To create the problem, I set CLIENT01's DNS server to an address that doesn't exist:

```powershell
Set-DnsClientServerAddress -InterfaceAlias "Ethernet" -ServerAddresses 10.10.10.99
```

## What I did

I troubleshot from the bottom up:

1. `ipconfig /all`: the IP address and gateway were correct, but the DNS server was 10.10.10.99 instead of the domain controller (10.10.10.10).
2. `ping 10.10.10.1`: worked, so the local network was fine.
3. `ping 1.1.1.1`: worked, so the internet connection was fine.
4. `nslookup google.com`: timed out, so the problem was name resolution (DNS).
5. Reset DNS back to automatic (DHCP) and cleared the DNS cache:

```powershell
Set-DnsClientServerAddress -InterfaceAlias "Ethernet" -ResetServerAddresses
ipconfig /flushdns
```

6. Confirmed `nslookup google.com` answered and websites loaded, replied to Maria, and closed the ticket.

## What I learned

"The internet is down" almost never tells you what's actually wrong. Testing one layer at a time (address, gateway, internet by IP, then by name) pointed straight to DNS. On a domain, computers also find the domain controller through DNS, so a DNS problem can break sign-ins and Group Policy too.

## Resolution

- **Issue:** User couldn't load websites or the help desk by name.
- **Cause:** DNS server was manually set to 10.10.10.99 instead of the domain controller (10.10.10.10).
- **Fix:** Reset DNS to DHCP and ran `ipconfig /flushdns`.
- **Verified:** `nslookup google.com` resolves and websites load.

## Screenshots

![DNS troubleshooting in PowerShell](../screenshots/08-t6-dns-troubleshooting.png)
