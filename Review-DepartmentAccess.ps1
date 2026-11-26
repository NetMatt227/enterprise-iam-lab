$ErrorActionPreference = 'Stop'
$lab = 'C:\IAM-Lab'
$roster = @(Import-Csv "$lab\new-hires.csv") + @(Import-Csv "$lab\new-hires-97.csv")

$report = foreach ($hire in $roster) {
    $user = Get-ADUser -Identity $hire.Username
    $expected = "GG-$($hire.Department)"
    $groups = Get-ADPrincipalGroupMembership -Identity $user
    $actual = @($groups.Name | Where-Object { $_ -like 'GG-*' } | Sort-Object)

    [pscustomobject]@{
        Username      = $user.SamAccountName
        Enabled       = $user.Enabled
        ExpectedGroup = $expected
        ActualGroups  = $actual -join ', '
        MatchesRoster = $user.Enabled -and $actual.Count -eq 1 -and $actual[0] -eq $expected
    }
}

$report | Export-Csv "$lab\access-review-100.csv" -NoTypeInformation
$exceptions = @($report | Where-Object { -not $_.MatchesRoster })

"Employees reviewed: $($report.Count)"
"Exceptions: $($exceptions.Count)"
$exceptions | Format-Table -AutoSize