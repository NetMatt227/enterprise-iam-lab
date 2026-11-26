param(
    [Parameter(Mandatory)]
    [string]$Username
)

$ErrorActionPreference = 'Stop'
$employeeOU = 'OU=Employees,DC=gct,DC=example,DC=test'
$departmentGroups = 'GG-Finance', 'GG-HR', 'GG-IT', 'GG-Marketing', 'GG-Operations'

$user = Get-ADUser -Identity $Username
if (-not $user.DistinguishedName.EndsWith(",$employeeOU", [StringComparison]::OrdinalIgnoreCase)) {
    throw "$Username is outside the lab Employees OU."
}

if ($user.Enabled) {
    Disable-ADAccount -Identity $user
    Write-Output "Disabled $Username."
} else {
    Write-Output "$Username was already disabled."
}

$groups = Get-ADPrincipalGroupMembership -Identity $user
foreach ($group in $groups) {
    if ($group.SamAccountName -in $departmentGroups) {
        Remove-ADGroupMember -Identity $group -Members $user -Confirm:$false
        Write-Output "Removed $Username from $($group.Name)."
    }
}

$remaining = @(Get-ADPrincipalGroupMembership -Identity $user |
    Where-Object { $_.SamAccountName -in $departmentGroups })

[pscustomobject]@{
    Username                  = $user.SamAccountName
    Enabled                   = (Get-ADUser -Identity $user).Enabled
    DepartmentGroupsRemaining = $remaining.Count
}