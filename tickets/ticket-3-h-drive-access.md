# Ticket 3: H: drive access denied (James Carter)

- **Help topic:** Shared Drive / File Access
- **Priority:** Normal
- **SLA:** Standard - 24 hours
- **Opened by:** James, through the osTicket user portal

## What the user reported

James got an access denied error when he opened his H: drive. The day before, he could open the HR share with no problems.

## What I did

1. Asked the first scoping question: is it one person or everyone? Maria, who's also in HR, could still open the share, so it was just James.
2. Compared their group memberships with `Get-ADPrincipalGroupMembership jcarter` and `Get-ADPrincipalGroupMembership mlopez`. Maria was in SG-HR, and James wasn't.
3. My everyday account can't change group membership, so I used my admin account to add James back to SG-HR.
4. Had James sign out and back in, then confirmed the H: drive opened.
5. Replied to James and closed the ticket.

## Why the drive still showed up

The H: drive letter appeared even while James had no access. The Group Policy drive map applies to everyone in the HR OU, but the share and NTFS permissions are based on the SG-HR group. So the drive was mapped, but opening it was denied.

## Why he had to sign out

Windows reads a user's group memberships once, at sign-in, and keeps them in an access token. Adding James to the group didn't take effect until he signed in again.

## Resolution

- **Issue:** User got access denied on the H: drive.
- **Cause:** Account was not a member of SG-HR, so the share denied access.
- **Fix:** Added jcarter back to SG-HR. User signed out and back in to refresh group membership.
- **Verified:** H: drive opens, and `whoami /groups` lists LAB\SG-HR.

## Screenshots

![Comparing James's and Maria's groups](../screenshots/08-t3-group-compare.png)
