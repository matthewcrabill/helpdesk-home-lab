Import-Module ActiveDirectory
$domain = "lab.internal"
$base   = "OU=_LAB,DC=lab,DC=internal"
$tempPw = ConvertTo-SecureString "Welcome2Lab!" -AsPlainText -Force

Import-Csv "C:\LabScripts\users.csv" | ForEach-Object {
    # Username = first initial + last name, e.g. mlopez
    $sam = ($_.FirstName.Substring(0,1) + $_.LastName).ToLower()

    # All the settings for the new account
    $params = @{
        Name                  = "$($_.FirstName) $($_.LastName)"
        GivenName             = $_.FirstName
        Surname               = $_.LastName
        SamAccountName        = $sam
        UserPrincipalName     = "$sam@$domain"
        Department            = $_.Department
        Title                 = $_.Title
        Path                  = "OU=$($_.Department),$base"
        AccountPassword       = $tempPw
        ChangePasswordAtLogon = $true
        Enabled               = $true
    }
    New-ADUser @params

    Add-ADGroupMember -Identity "SG-$($_.Department)" -Members $sam
    Write-Host "Created $sam in $($_.Department)"
}