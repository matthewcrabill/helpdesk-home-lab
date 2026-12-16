# Ticket 5: Offboarding (Daniel Brooks)

- **Help topic:** User Offboarding
- **Priority:** High
- **SLA:** Priority - 4 hours
- **Opened by:** Maria Lopez (HR), through the osTicket user portal

## What the user reported

Maria from HR let IT know that Daniel Brooks (Payroll Specialist, Finance) was leaving, that it was his last day, and asked for his access to be removed at 5 pm.

## What I did

I ran these in PowerShell as my admin account:

```powershell
Disable-ADAccount -Identity dbrooks
Get-ADPrincipalGroupMembership dbrooks | Where-Object Name -ne "Domain Users" | ForEach-Object { Remove-ADGroupMember -Identity $_ -Members dbrooks -Confirm:$false }
Set-ADUser -Identity dbrooks -Description "Disabled per ticket #<106098>"
Get-ADUser dbrooks | Move-ADObject -TargetPath "OU=Disabled Users,OU=_LAB,DC=lab,DC=internal"
```

1. Disabled the account so it can't sign in.
2. Removed him from every group except Domain Users, which every account has to keep.
3. Added a description with the ticket number, so anyone who finds the account later knows why it was disabled.
4. Moved the account to the Disabled Users OU.
5. Replied to Maria to confirm his access was removed, and closed the ticket.

## Why disable instead of delete

A deleted account can't simply be turned back on, and managers often need a former employee's files afterward. Disabling the account removes access right away and keeps everything in place.

## Resolution

- **Issue:** Offboarding request for Daniel Brooks.
- **Cause:** Service request: employee leaving.
- **Fix:** Disabled the account, removed group memberships, added a description with the ticket number, and moved it to the Disabled Users OU.
- **Verified:** `Get-ADUser` shows Enabled: False, the new description, and the Disabled Users OU. The account shows as disabled in ADUC.

## Screenshots

![Daniel Brooks in the Disabled Users OU](../screenshots/08-t5-offboarded.png)
