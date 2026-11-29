& {
    $ErrorActionPreference = 'Stop'
    $zip = Join-Path "$env:USERPROFILE\Downloads" 'Screenshots.zip'
    if (!(Test-Path -LiteralPath $zip)) {
        throw 'Move Screenshots.zip into Downloads, then paste this block again.'
    }

    $work = Join-Path $env:TEMP ([guid]::NewGuid().ToString())
    Expand-Archive -LiteralPath $zip -DestinationPath $work

    $images = @{}
    foreach ($file in Get-ChildItem $work -Recurse -File) {
        if ($file.Extension -ieq '.png' -and $file.Name -match '^(\d{2})-') {
            $number = [int]$Matches[1]
            if ($images.ContainsKey($number)) {
                throw "Two images start with number $number. Tell me which number appeared."
            }
            $images[$number] = $file
        }
    }

    $missing = @(1..24 | Where-Object { !$images.ContainsKey($_) })
    if ($missing.Count) {
        throw "The ZIP is missing these numbered PNGs: $($missing -join ', ')."
    }

    $out = Join-Path "$env:USERPROFILE\Downloads" (
        'IAM-Portfolio-' + (Get-Date -Format 'yyyyMMdd-HHmmss')
    )
    $gallery = Join-Path $out 'lab-gallery'
    New-Item -ItemType Directory -Path $gallery -Force | Out-Null

    $captions = @(
        'DC01 virtual machine configuration'
        'Windows Server installation'
        'Static IP configuration on DC01'
        'Domain controller verification'
        'Department organizational units'
        'Finance user account'
        'Finance group membership'
        'Department folder permissions'
        'Maya opens Finance before her transfer'
        'Operations denies Maya access before her transfer'
        'Maya’s group membership after her transfer'
        'Maya opens Operations after her transfer'
        'Finance denies Maya access after her transfer'
        'Windows blocks sign-in for the disabled account'
        'Department groups removed during offboarding'
        'Pilot accounts staged for onboarding'
        'Pilot accounts enabled'
        'Access review detects Jordan’s extra department group'
        'Follow-up review verifies the correction'
        'A repeat provisioning run skips existing usernames'
        '97 additional accounts staged for onboarding'
        '100 active employees verified across five departments'
        'Automated offboarding verification'
        'Automated department transfer'
    )

    $sections = @{
        1  = 'Domain and permissions'
        9  = 'Employee transfer and offboarding'
        16 = 'Pilot onboarding and access review'
        21 = 'Bulk onboarding and lifecycle automation'
    }

    $page = @('# IAM lab evidence gallery', '',
        '[Back to the project overview](../README.md)', '')
    foreach ($n in 1..24) {
        $name = '{0:D2}.png' -f $n
        Copy-Item -LiteralPath $images[$n].FullName -Destination (Join-Path $gallery $name)
        if ($sections.ContainsKey($n)) {
            $page += "## $($sections[$n])", ''
        }
        $caption = $captions[$n - 1]
        $page += "### $n. $caption", '', "![$caption]($name)", ''
    }
    $page | Set-Content (Join-Path $gallery 'README.md') -Encoding UTF8

    @'
# Active Directory Identity and Access Management Lab

I built a Windows domain for Gulf Coast Technologies, a fictional company, and used PowerShell to manage employee access from onboarding through offboarding. I tested the results from a domain-joined workstation and audited department memberships against the employee roster.

**100 active employees · 5 departments · 0 exceptions in the completed roster review**

[Explore the 24-screenshot evidence gallery](lab-gallery/README.md) · [Open the access review report](access-review-100.csv)

## Provisioning 100 employee accounts

I started with three pilot hires and confirmed that a second provisioning run skipped their existing usernames. I then staged and activated 97 more accounts. A directory query found 20 active employees in each department and confirmed that Maya Brooks’s offboarded account was still disabled.

![PowerShell shows 20 active employees in each department and 100 total](lab-gallery/22.png)

## Verifying a department transfer

Maya Brooks moved from Finance to Operations. I signed in as Maya on WS01 and opened both shares before and after the transfer. A fresh sign-in after the move picked up her updated group memberships.

| Share | Before transfer | After transfer |
| --- | --- | --- |
| Finance | Opened | Access denied |
| Operations | Access denied | Opened |

**Former department access was removed.** Windows denied Maya access to the Finance share after the transfer.

<img src="lab-gallery/13.png" width="580" alt="Windows denies Maya access to the Finance share">

**New department access worked.** Maya opened the Operations share in the same session.

<img src="lab-gallery/12.png" width="580" alt="Maya opens the Operations share in File Explorer">

## Finding and correcting excess access

I deliberately added Jordan Reed to Operations while his roster entry still listed Finance. The review flagged his two department groups. I removed the extra Operations membership and queried Active Directory again. Jordan retained Finance, and the roster check passed.

**Finding** — Jordan’s actual memberships differed from the roster.

![Jordan has both Finance and Operations and the roster check returns False](lab-gallery/18.png)

**Verified correction** — Finance was Jordan’s only remaining department group.

![Jordan retains Finance and the follow-up roster check returns True](lab-gallery/19.png)

## PowerShell workflows

| Script | What it does |
| --- | --- |
| [New-LabEmployee.ps1](New-LabEmployee.ps1) | Stages disabled accounts from a CSV, assigns department groups, and skips existing usernames. |
| [Move-LabEmployee.ps1](Move-LabEmployee.ps1) | Updates the employee’s department, title, organizational unit, and group membership. |
| [Disable-LabEmployee.ps1](Disable-LabEmployee.ps1) | Disables the account and removes department group memberships. |
| [Review-DepartmentAccess.ps1](Review-DepartmentAccess.ps1) | Checks rostered accounts and department memberships, then exports the results. |

## Lab environment

DC01 hosted Active Directory Domain Services, DNS, and the file shares on Windows Server 2025. WS01 was a Windows 11 Enterprise workstation joined to `gct.example.test` over a VirtualBox internal network.

I assigned file permissions through groups. For example, `GG-Finance` belonged to `DL-Finance-Read`, which held read permission on the Finance share and underlying folder.
'@ | Set-Content (Join-Path $out 'README.md') -Encoding UTF8

    Start-Process explorer.exe -ArgumentList "`"$out`""
}
