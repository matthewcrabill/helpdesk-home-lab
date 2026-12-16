# Ticket 1: Account lockout (Priya Patel)

- **Help topic:** Account Lockout / Password Reset
- **Priority:** High
- **SLA:** Priority - 4 hours
- **Opened by:** Phone call (I created the ticket for her in the staff panel)

## What the user reported

Priya called from a coworker's desk. She tried her password several times, and now Windows says her account is locked.

## What I did

1. Verified her identity by calling back the number on file before changing anything.
2. Ran `Search-ADAccount -LockedOut` to confirm the account was locked.
3. Unlocked the account in Active Directory Users and Computers (Account tab > Unlock account), using my everyday help desk account. The Helpdesk group has delegated rights to unlock accounts, so I didn't need Domain Admin.
4. Confirmed she could sign in, replied to her, and closed the ticket.

## Something I noticed

The first time I checked, `Search-ADAccount -LockedOut` came back empty. The 15-minute lockout duration had already passed, so Windows had unlocked the account on its own. That's why a user sometimes calls back to say "never mind, it works now," and why it's worth checking the lockout status before unlocking anything.

## Resolution

- **Issue:** User locked out of her account.
- **Cause:** Too many wrong password attempts triggered the domain lockout policy (5 attempts).
- **Fix:** Unlocked the account in ADUC.
- **Verified:** User signed in successfully on CLIENT01.

## Screenshots

![Priya's locked account](../screenshots/08-t1-locked-out.png)
