# Enterprise IAM lab | Gulf Coast Technologies

I built a two-machine Active Directory lab to answer a practical access question: when an employee changes departments, can they open the new department’s files, and does their former access actually end? I tested both outcomes from a Windows 11 workstation, then automated provisioning and access reviews for 100 fictional employees across five departments.

## Environment

| Component | Role |
|---|---|
| DC01 | Windows Server 2025 domain controller, DNS, and lab file shares |
| WS01 | Domain-joined Windows 11 Enterprise workstation for employee sign-in and access tests |
| GCT-Lab | VirtualBox internal network for the domain gct.example.test |
| Employee roster | 20 active employees each in Finance, HR, IT, Marketing, and Operations |

I assigned employees to global department groups and nested those groups in domain-local resource groups. For example, Maya Brooks belonged to GG-Finance, which belonged to DL-Finance-Read. The latter had read access to the Finance share and underlying folder.

## Transfer and offboarding

I signed in as Maya and tested both shares in File Explorer. After transferring her from Finance to Operations, I started a fresh sign-in session and repeated the same tests.

| Maya’s session | Finance share | Operations share |
|---|---|---|
| Before transfer | [Opened](evidence/finance-before.png) | [Permission denied](evidence/operations-before.png) |
| After transfer | [Permission denied](evidence/finance-after.png) | [Opened](evidence/operations-after.png) |

For offboarding, I disabled Maya’s account, tested a fresh domain sign-in, and removed her department membership. Windows explicitly identified the disabled account as the reason for denying sign-in. [Sign-in result](evidence/blocked-sign-in.png)

## Provisioning and automation

I staged three pilot employees from a CSV, checked their group assignments, then enabled their accounts with a password change required at first sign-in. When I reran provisioning against the same roster, the loop skipped each existing username. A fresh directory query showed all three accounts still enabled. [Rerun output](evidence/safe-rerun.png)

I then staged and activated 97 more hires. The final directory count showed 100 enabled employees, evenly distributed across five departments, with Maya still disabled. [Verified totals](evidence/100-employees.png)

| PowerShell workflow | What I tested |
|---|---|
| New-LabEmployee.ps1 | Stage users from a CSV, assign the department group, and skip existing logon names. Password setup and activation are separate steps. |
| Move-LabEmployee.ps1 | Update department, job title, OU, and group membership. [Transfer output](evidence/automated-transfer.png) |
| Disable-LabEmployee.ps1 | Disable an enabled account and remove its department membership. [Before and after](evidence/automated-offboarding.png) |
| Review-DepartmentAccess.ps1 | Compare enabled status and direct GG-* memberships for rostered users with the expected department group and export a CSV. |

## Finding and remediation

I added Jordan Reed, a Finance employee, to Operations as a controlled test. The roster review detected both groups and flagged the mismatch. I removed only the Operations membership and queried Active Directory again to confirm Jordan retained Finance access. [Finding](evidence/review-finding.png) · [Verified remediation](evidence/review-remediation.png)

The full review returned 100 employees reviewed and zero exceptions. Its scope was the supplied employee roster and direct department group memberships. The separate workstation tests above validated actual share access for Maya.
