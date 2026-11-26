param(
    [Parameter(Mandatory)]
    [string]$Username,

    [Parameter(Mandatory)]
    [ValidateSet('Finance', 'HR', 'IT', 'Marketing', 'Operations')]
    [string]$Department,

    [Parameter(Mandatory)]
    [string]$Title
)

$ErrorActionPreference = 'Stop'
$parent = 'OU=Employees,DC=gct,DC=example,DC=test'
$labGroups = 'GG-Finance', 'GG-HR', 'GG-IT', 'GG-Marketing', 'GG-Operations'

$user = Get-ADUser -Identity $Username
if (-not $user.Enabled -or
    -not $user.DistinguishedName.EndsWith(",$parent", [StringComparison]::OrdinalIgnoreCase)) {
    throw 'Choose an enabled employee in the lab Employees OU.'
}

$id = $user.ObjectGUID
$targetOU = Get-ADOrganizationalUnit -Identity "OU=$Department,$parent"
$targetGroup = Get-ADGroup -Identity "GG-$Department"
$groups = @(Get-ADPrincipalGroupMembership -Identity $id)

foreach ($group in $groups) {
    if ($group.Name -in $labGroups -and $group.Name -ne $targetGroup.Name) {
        Remove-ADGroupMember -Identity $group -Members $user -Confirm:$false
    }
}

if ($targetGroup.Name -notin $groups.Name) {
    Add-ADGroupMember -Identity $targetGroup -Members $user
}

Set-ADUser -Identity $id -Department $Department -Title $Title
if (-not $user.DistinguishedName.EndsWith(",$($targetOU.DistinguishedName)", [StringComparison]::OrdinalIgnoreCase)) {
    Move-ADObject -Identity $id -TargetPath $targetOU.DistinguishedName
}

Get-ADUser -Identity $id -Properties Department, Title |
    Select-Object SamAccountName, Department, Title, DistinguishedName |
    Format-List

Get-ADPrincipalGroupMembership -Identity $id | Select-Object -ExpandProperty Name