param(
    [Parameter(Mandatory)]
    [string]$CsvPath
)

$ErrorActionPreference = 'Stop'
$parent = 'OU=Employees,DC=gct,DC=example,DC=test'
$hires = Import-Csv -LiteralPath $CsvPath

foreach ($hire in $hires) {
    $username = $hire.Username
    $upn = "$username@gct.example.test"
    $existing = Get-ADObject -Filter {
        SamAccountName -eq $username -or UserPrincipalName -eq $upn
    }

    if ($existing) {
        Write-Output "Skipped $username - logon name already exists."
        continue
    }

    $ou = Get-ADOrganizationalUnit -Identity "OU=$($hire.Department),$parent"
    $group = Get-ADGroup -Identity "GG-$($hire.Department)"

    $account = @{
        Name              = "$($hire.FirstName) $($hire.LastName)"
        GivenName         = $hire.FirstName
        Surname           = $hire.LastName
        SamAccountName    = $username
        UserPrincipalName = $upn
        Department        = $hire.Department
        Title             = $hire.Title
        Path              = $ou.DistinguishedName
        Enabled           = $false
    }

    $user = New-ADUser @account -PassThru
    try {
        Add-ADGroupMember -Identity $group -Members $user
    } catch {
        throw "Created $username disabled, but group assignment failed. Review this account before enabling it. $($_.Exception.Message)"
    }

    Write-Output "Staged $username in $($group.Name)."
}