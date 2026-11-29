
# Active Directory Identity and Access Management Lab

I built a Windows domain for Gulf Coast Technologies, a fictional company, to manage employee access from onboarding through offboarding. I used Active Directory and PowerShell to provision 100 employees across five departments, test access from a Windows workstation, and identify permissions that no longer matched an employee’s role.

## Step 1 — Build the Windows domain

I created a virtual machine named DC01 in VirtualBox and installed Windows Server 2025. This server hosted the employee directory, DNS, and department file shares.

**DC01 virtual machine configuration**

![DC01 configuration in VirtualBox](Screenshots/01-dc01-vm-summary.png)

**Windows Server installed on DC01**

![Windows Server running on DC01](Screenshots/02-windows-server-installed.png)

I assigned DC01 a static IP address so the workstation could consistently reach it. I then verified that DC01 was the domain controller for `gct.example.test`.

**Static IP configuration**

![Static IP address configured on DC01](Screenshots/03-dc01-static-ip.png)

**Domain controller verification**

![DC01 verified as the domain controller](Screenshots/04-domain-controller-verified.png)

## Step 2 — Set up department accounts and permissions

I created organizational units for Finance, HR, IT, Marketing, and Operations. These kept employee accounts organized by department. Security groups controlled which shared folders employees could open.

![Five department organizational units in Active Directory](Screenshots/05-department-ou-structure.png)

I used Maya Brooks as my Finance test employee. I verified her account and checked her Finance security group membership.

**Maya’s Finance account**

![Maya Brooks’s Finance account](Screenshots/06-finance-user-verified.png)

**Finance group membership**

![Finance security group membership](Screenshots/07-finance-group-membership.png)

I assigned read access through groups. Maya belonged to `GG-Finance`, which belonged to `DL-Finance-Read`. The resource group held read permission on the Finance share and its underlying folder.

![Department folder permissions](Screenshots/08-department-folder-permissions.png)

## Step 3 — Test access before an employee transfer

I signed in as Maya on WS01, a Windows 11 workstation joined to the domain. I tried both department shares to establish what she could access before her transfer.

**Finance opened.** Maya could reach her department’s shared folder.

![Maya opens the Finance share](Screenshots/09-maya-finance-access-before-transfer.png)

**Operations denied access.** Windows blocked Maya from opening the other department’s share.

![Windows denies Maya access to Operations](Screenshots/10-maya-operations-denied-before-transfer.png)

## Step 4 — Transfer Maya and verify the change

I moved Maya from Finance to Operations and updated her group membership. I then started a fresh Windows session as Maya and repeated the same two tests.

![Maya’s updated membership after the transfer](Screenshots/11-maya-membership-after-transfer.png)

**New access granted.** Maya could now open the Operations share.

![Maya opens Operations after her transfer](Screenshots/12-maya-operations-access-after-transfer.png)

**Previous access removed.** Windows denied access to the Finance share she could open before the transfer.

![Finance access denied after Maya’s transfer](Screenshots/13-maya-finance-denied-after-transfer.png)

## Step 5 — Offboard Maya and verify access removal

I disabled Maya’s account and removed her department group memberships. I tested sign-in from the workstation and checked the account in Active Directory.

**Workstation result.** Windows reported that Maya’s account was disabled.

![Windows blocks Maya’s sign-in](Screenshots/14-disabled-account-sign-in-denied.png)

**Directory result.** Maya’s account retained only the default Domain Users membership.

![Maya’s department group memberships removed](Screenshots/15-offboarding-groups-removed.png)

## Step 6 — Automate onboarding with PowerShell

I started with a CSV roster of three hires. PowerShell created their accounts in a disabled state and assigned each employee to the security group for their department.

![Three staged accounts with department groups assigned](Screenshots/16-bulk-onboarding-staged-accounts.png)

I set temporary passwords, enabled the accounts, and verified that all three employees were required to change their passwords at the next sign-in.

![Pilot accounts enabled with a password change required](Screenshots/17-bulk-onboarding-enabled.png)

## Step 7 — Detect and correct excess access

I deliberately added Jordan Reed, a Finance employee, to the Operations group. My access review compared his actual memberships with the roster and flagged the extra group.

**Finding.** Jordan had both `GG-Finance` and `GG-Operations`. The roster expected only `GG-Finance`.

![Access review detects Jordan’s extra Operations group](Screenshots/18-access-review-detected-extra-group.png)

**Correction.** I removed `GG-Operations` and queried Active Directory again. Jordan kept his Finance membership, and the roster check passed.

![Follow-up review verifies the correction](Screenshots/19-access-review-remediation-verified.png)

## Step 8 — Expand onboarding to 100 employees

Before adding more users, I reran provisioning against the original roster. The script skipped all three existing usernames. A separate directory query confirmed that the accounts remained enabled.

![Provisioning skips existing usernames on a repeat run](Screenshots/20-onboarding-rerun-skips-existing-users.png)

I staged 97 more hires and checked that each account was disabled, in the expected department organizational unit, and assigned to its expected department group.

![Readiness checks for 97 staged accounts](Screenshots/21-bulk-onboarding-97-staged.png)

After activation, I counted **100 active employees**, with **20 in each department**. I also verified that Maya’s offboarded account remained disabled.

![100 active employees across five departments](Screenshots/22-verified-100-active-employees.png)

## Step 9 — Verify automated offboarding and transfers

I tested my offboarding script on Jordan’s enabled lab account. The script disabled the account and removed its Finance membership. The final check showed zero department groups remaining.

![Automated offboarding disables Jordan and removes department access](Screenshots/23-automated-offboarding-verified.png)

For a separate transfer test, I restored Jordan’s Finance membership and re-enabled his account. At that point, the full roster review returned **100 employees reviewed and zero exceptions**. I then ran the transfer script and verified Jordan’s new Operations title, organizational unit, and group membership.

![Roster review and automated transfer to Operations](Screenshots/24-automated-department-transfer.png)

## Project files

| File | Purpose |
| --- | --- |
| [New-LabEmployee.ps1](New-LabEmployee.ps1) | Stages accounts from a CSV and skips existing usernames. |
| [Move-LabEmployee.ps1](Move-LabEmployee.ps1) | Updates department, title, organizational unit, and group membership. |
| [Disable-LabEmployee.ps1](Disable-LabEmployee.ps1) | Disables an account and removes department groups. |
| [Review-DepartmentAccess.ps1](Review-DepartmentAccess.ps1) | Compares account status and department memberships with the roster. |
| [access-review-100.csv](access-review-100.csv) | Contains the results of the 100-employee access review. |
