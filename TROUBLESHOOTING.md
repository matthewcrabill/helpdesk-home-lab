# Troubleshooting notes

These are the problems I ran into while building this lab and how I fixed them.

## 1. My user script broke when I pasted it

- **Problem:** I copied my bulk user script into Notepad on DC01, and the long `New-ADUser` command got squished onto one line.
- **Cause:** The script used backticks (`` ` ``) at the end of each line to continue the command. When the line breaks got lost in the paste, the backticks ended up in the middle of the line and the command wouldn't run.
- **Fix:** I rewrote the script to use splatting. All the account settings go in a hashtable (`$params = @{ ... }`) and get passed with `New-ADUser @params`, so there are no backticks to break.
- **Lesson:** Splatting is easier to read and safer to copy and paste.

## 2. Get-ADUser said it was missing an argument

- **Problem:** `Get-ADUser -Filter * -SearchBase "OU=_LAB,DC=lab,DC=internal"` failed with "Missing an argument for parameter 'SearchBase'."
- **Cause:** The command got split across two lines when I pasted it, so PowerShell ran the first half by itself. The `>>` prompt was the clue.
- **Fix:** I ran it again on one line.

## 3. I couldn't find lockoutTime in the Delegation wizard

- **Problem:** When I was giving the Helpdesk group permission to unlock accounts, "Read/Write lockoutTime" wasn't in the permission list.
- **Cause:** That setting only shows up for user objects, and only in the property-specific list.
- **Fix:** In the custom task I picked **Only the following objects in the folder > User objects**, then checked **Property-specific**. The command-line way is `dsacls "OU=_LAB,DC=lab,DC=internal" /I:S /G "LAB\Helpdesk:RPWP;lockoutTime;user"`.

## 4. The HR permissions were on the wrong folder

- **Problem:** While taking a screenshot, I noticed SG-HR had Modify rights on `C:\Shares` instead of `C:\Shares\HR`.
- **Why it mattered:** HR would have gotten access to every future folder under Shares. That breaks least privilege.
- **Fix:** I removed it with `icacls C:\Shares /remove:g "LAB\SG-HR"`, re-created the share on the right folder with `New-SmbShare`, gave SG-HR Modify with `icacls C:\Shares\HR /grant "LAB\SG-HR:(OI)(CI)M"`, and checked everything with `Get-SmbShareAccess` and `icacls`.
- **Lesson:** Domain users still had inherited NTFS read access on the folder, so the share permission was the only thing keeping them out. On a real file server I'd also turn off inheritance and remove Users.

## 5. Server Manager showed every role in red

- **Problem:** All the tiles on the Server Manager dashboard were red.
- **Cause:** The Manageability details said "Online - Restart pending." Updates were waiting on a reboot.
- **Fix:** I restarted DC01. I also checked that the important services were running with `Get-Service NTDS, DNS, DHCPServer, Netlogon, Kdc`.
- **Lesson:** Red doesn't always mean broken. Read the details first.

## 6. DC01 wouldn't boot after that restart

- **Problem:** After the restart, DC01 showed a PXE (network boot) screen instead of Windows.
- **What I tried:** I turned on UEFI in the VM settings, but that just gave me a black screen. DC01 was installed in BIOS mode, so I turned UEFI back off.
- **Fix:** I restored my "DC01 – share and GPOs" snapshot and it booted normally. I never found the exact cause, so I took a new snapshot right away.
- **Lesson:** Taking a snapshot at the end of each part saved me from rebuilding my domain controller.

## 7. Updating VirtualBox

- **Problem:** My first download was the VirtualBox SDK, which is for developers, not the installer. Then the real installer said its files were in use by "VirtualBox Interface."
- **Fix:** I downloaded the **Windows hosts** installer instead. Then I powered off every VM, closed VirtualBox, waited for the background service to stop, and clicked Retry.
- **Lesson:** Shut VMs all the way down before updating VirtualBox. Saved states don't always work after an update.

## 8. CLIENT01 was stuck on a black screen

- **Problem:** CLIENT01 showed only a black screen on first boot, with no "Press any key to boot from CD or DVD" prompt. DC01 ran fine.
- **Clue:** There was a green turtle icon in the VM's status bar. That means VirtualBox is running in a slower compatibility mode because Windows' own hypervisor is already running on my laptop. Windows 11 VMs use UEFI, and UEFI VMs can hang in that mode. DC01 uses BIOS, which is why it still worked.
- **What I tried:**
    - Turned off Memory integrity and restarted. `msinfo32` showed it was off, but it still said "A hypervisor has been detected."
    - Before changing any boot settings, I looked for my BitLocker recovery key so a recovery prompt wouldn't lock me out.
    - Ran `bcdedit /set hypervisorlaunchtype off` and restarted. The hypervisor was still detected. (In PowerShell I had to put quotes around `"{current}"`, because curly braces mean something in PowerShell.)
- **Fix:** Since none of that worked, I turned the security settings back on so my laptop wasn't less secure for nothing. Then I rebuilt CLIENT01 in BIOS mode, with UEFI and Secure Boot off. Windows 11 setup normally refuses that, so on the first setup screen I pressed Shift+F10, opened regedit, and added `BypassTPMCheck` and `BypassSecureBootCheck` (both set to 1) under `HKLM\SYSTEM\Setup\LabConfig`.
- **Mistake I caught:** I first typed `BypassSecurityBootCheck`. The name has to be exactly `BypassSecureBootCheck`, or setup ignores it.
- **More black screens after the install:** The first part of the install finished, but Windows froze on a black screen during the second stage of setup. I set **Display** to VBoxSVGA with 3D acceleration off and 128 MB of video memory, which got the screen working. Then it froze again during "Installing," so I compared CLIENT01's settings with DC01's, since DC01 runs fine on my laptop. The only difference was the TPM, so I set it to None. After that, setup went through.
- **Lesson:** That bypass is only for a lab VM. On a real PC, "This PC can't run Windows 11" means fixing the TPM or Secure Boot settings, or replacing the hardware. And when one VM works and another doesn't on the same computer, compare their settings and make the broken one match the working one.

## 9. HELPDESK01 froze on its first boot

- **Problem:** After installing Ubuntu Server, the first boot filled the screen with a kernel call trace and stopped responding. Pressing Enter did nothing.
- **Cause:** The trace showed Linux crashing while loading a driver (`init_module_from_file`). Because VirtualBox is running in compatibility mode on my laptop, drivers that check for CPU features, like `kvm_intel` and `intel_rapl_msr`, can fail inside the VM.
- **Fix:** I held Shift during boot to open the GRUB menu, pressed **e**, and added `modprobe.blacklist=kvm_intel,kvm,intel_rapl_msr` to the end of the `linux` line for one boot. That got me to the login prompt. Then I made it permanent by putting those three drivers in `/etc/modprobe.d/lab-blacklist.conf` and running `sudo update-initramfs -u`.
- **Lesson:** The red `FAILED ... cdrom.mount` line at the end of the install was harmless. The call trace was the real problem, and the lines in it pointed me to a driver.

## 10. Copied commands lost their dashes

- **Problem:** Downloading osTicket with `wget` failed with **404 Not Found**.
- **Cause:** The URL in the output ended at `.../osTicket` instead of `.../osTicket-v1.18.4.zip`. The dash got lost when I copied the command from the PDF, where the line wrapped at the dash. The same thing happened to `ost-config.php`.
- **Fix:** I ran the commands again with the full file names on one line.
- **Lesson:** Read the error. A 404 means the address is wrong, and the output showed exactly what was requested.

## 11. An AD command said "command not found"

- **Problem:** `Search-ADAccount -LockedOut` said "command not found."
- **Cause:** I was still connected to the Ubuntu server over SSH. The prompt said `mcrabill@helpdesk01`, and Linux doesn't have the Active Directory tools.
- **Fix:** I typed `exit` to leave the SSH session and ran the command in PowerShell on CLIENT01.
- **Lesson:** Check the prompt first. `PS C:\...>` is Windows PowerShell, and `user@host:~$` is Linux.

## 12. Remove-ADGroupMember couldn't find "James"

- **Problem:** `Remove-ADGroupMember James Carter` failed with "Cannot find an object with identity: 'James'."
- **Cause:** In that command, `-Identity` is the group, not the person. PowerShell also split "James Carter" at the space into two separate words.
- **Fix:** `Remove-ADGroupMember -Identity SG-HR -Members jcarter -Confirm:$false`
- **Lesson:** Use usernames like `jcarter` in commands instead of display names, and check which parameter means what.
