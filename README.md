# Enterprise Identity and Access Management Lab

I built an Active Directory lab for Gulf Coast Technologies, a fictional company, to answer a practical question: **When an employee changes departments, do they gain the access they need and lose the access they no longer need?**

I tested file access from a Windows 11 workstation and used PowerShell to manage accounts across five departments. The completed access review covered **100 active employees** and returned **zero exceptions**.

## Employee transfer · Finance to Operations

I signed in as Maya Brooks and tested both department shares. After moving her from Finance to Operations, I started a fresh Windows session and repeated the tests.

| Department share | Before transfer | After transfer |
| --- | --- | --- |
| Finance | Opened | Permission denied |
| Operations | Permission denied | Opened |

| Finance access removed | Operations access granted |
| --- | --- |
| ![Windows denies Maya access to the Finance share](evidence/finance-after.png) | ![Maya opens the Operations share in File Explorer](evidence/operations-after.png) |

<details>
<summary>View the workstation tests before the transfer</summary>

| Finance opened | Operations denied |
| --- | --- |
| ![Maya opens Finance before the transfer](evidence/finance-before.png) | ![Windows denies Maya access to Operations before the transfer](evidence/operations-before.png) |

</details>

## Access review · Finding and correcting excess access

I added Jordan Reed, a Finance employee, to the Operations group as a controlled test. The review compared his memberships against the employee roster and flagged the extra access.

**Finding:** Jordan belonged to both `GG-Finance` and `GG-Operations`. The roster expected only `GG-Finance`.

![PowerShell shows Jordan’s extra Operations membership and a failed roster check](evidence/review-finding.png)

**Correction:** I removed `GG-Operations` and queried Active Directory again. Jordan retained `GG-Finance`, and the roster check passed.

![A fresh directory query shows Jordan’s corrected membership and a passing roster check](evidence/review-remediation.png)

[View the 100-employee access review report](access-review-100.csv)

## Account provisioning · From 3 pilot hires to 100 employees

I tested provisioning with three hires, then reran it against the same roster. The script skipped all three existing usernames. I added another 97 hires and verified the final directory count: **20 active employees each** in Finance, HR, IT, Marketing, and Operations. Maya’s offboarded account remained disabled.

![Directory query showing 100 active employees across five departments and Maya’s disabled account](evidence/100-employees.png)

## PowerShell workflows

| Script | Purpose |
| --- | --- |
| [New-LabEmployee.ps1](New-LabEmployee.ps1) | Create disabled accounts from a CSV, assign department groups, and skip existing usernames. |
| [Move-LabEmployee.ps1](Move-LabEmployee.ps1) | Update the employee’s department, title, organizational unit, and group membership during a transfer. |
| [Disable-LabEmployee.ps1](Disable-LabEmployee.ps1) | Disable the account and remove department group memberships during offboarding. |
| [Review-DepartmentAccess.ps1](Review-DepartmentAccess.ps1) | Check account status and department memberships against the roster and export the findings to CSV. |

<details>
<summary>View provisioning, transfer, and offboarding screenshots</summary>

**Provisioning rerun** — Existing accounts were skipped.

![Provisioning skips the three existing usernames](evidence/safe-rerun.png)

**Automated transfer** — A separate test shows Jordan’s updated title, organizational unit, and Operations group.

![Jordan’s directory attributes and membership after a transfer](evidence/automated-transfer.png)

**Automated offboarding** — Jordan’s test account was disabled with zero department groups remaining.

![PowerShell confirms the account was disabled and its department membership removed](evidence/automated-offboarding.png)

**Workstation verification** — Windows blocked Maya’s sign-in after her account was disabled.

![Windows sign-in screen reports that Maya’s account is disabled](evidence/blocked-sign-in.png)

</details>

## Lab environment

| Component | Role |
| --- | --- |
| DC01 · Windows Server 2025 | Active Directory Domain Services, DNS, and department file shares |
| WS01 · Windows 11 Enterprise | Domain-joined workstation for employee sign-in and file access tests |
| VirtualBox internal network | Isolated lab network for the `gct.example.test` domain |

I assigned file access through groups. For example, Maya’s Finance account belonged to `GG-Finance`. That group belonged to `DL-Finance-Read`, which held read permission on the Finance share and its underlying folder.
