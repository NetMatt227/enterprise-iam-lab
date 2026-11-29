# 🛡️ Windows Server & Active Directory: Identity Lifecycle & RBAC Lab

![Windows Server 2025](https://img.shields.io/badge/Windows_Server-2025-0078D6?style=flat-square) ![PowerShell automation](https://img.shields.io/badge/PowerShell-Automation-365BB3?style=flat-square) ![IAM and RBAC](https://img.shields.io/badge/IAM-RBAC-26734D?style=flat-square) ![Completed](https://img.shields.io/badge/Status-Completed-26734D?style=flat-square)

## 📖 Overview

I built an Active Directory lab for Gulf Coast Technologies, a fictional company, to answer a practical question: **When an employee moves from Finance to Operations, can they open the new department’s files, and does their old access end?**

I tested both outcomes from a Windows 11 workstation, then used PowerShell to manage onboarding, transfers, and offboarding. The lab grew from three pilot hires to **100 active employees across five departments**. A roster review of those 100 accounts returned **zero exceptions**.

## 🏗️ Architecture

| Component | Role in the lab |
| --- | --- |
| DC01 · Windows Server 2025 | Hosted Active Directory Domain Services, DNS, and department file shares. |
| WS01 · Windows 11 Enterprise | Let me sign in as an employee and test actual file access. |
| VirtualBox internal network | Connected the two machines in the `gct.example.test` domain. |

## 🚀 Step-by-step implementation

### Phase 1 · Build the domain

**1. Create the server**

I created DC01 in VirtualBox, assigned its virtual hardware, and installed Windows Server 2025.

DC01 virtual machine settings

![DC01 virtual machine settings](Screenshots/01-dc01-vm-summary.png)

Windows Server installed on DC01

![Windows Server installed on DC01](Screenshots/02-windows-server-installed.png)

**2. Configure networking and Active Directory**

I assigned DC01 a static IP address, configured DNS, and promoted the server to a domain controller. I verified that the new domain was available.

Static IP configuration on DC01

![Static IP configuration on DC01](Screenshots/03-dc01-static-ip.png)

Domain controller verification

![Domain controller verification](Screenshots/04-domain-controller-verified.png)

### Phase 2 · Organize users and assign permissions

**3. Organize employee accounts**

I created an organizational unit for each department: Finance, HR, IT, Marketing, and Operations. I verified Maya Brooks’s Finance account before using it to test permissions.

Department organizational units

![Department organizational units](Screenshots/05-department-ou-structure.png)

Finance test account

![Finance test account](Screenshots/06-finance-user-verified.png)

**4. Grant access through groups**

I assigned Maya to `GG-Finance`. That group belonged to `DL-Finance-Read`, which had read permission on the Finance share and its underlying folder. Changing department membership would therefore change which files Maya could open.

Finance group membership

![Finance group membership](Screenshots/07-finance-group-membership.png)

Department folder permissions

![Department folder permissions](Screenshots/08-department-folder-permissions.png)

### Phase 3 · Test the employee lifecycle on a workstation

**5. Establish Maya’s starting access**

I signed in to WS01 as Maya and tested two shares in File Explorer. Finance opened. Operations returned a permission error.

Finance opened before transfer

![Finance opened before transfer](Screenshots/09-maya-finance-access-before-transfer.png)

Operations denied access before transfer

![Operations denied access before transfer](Screenshots/10-maya-operations-denied-before-transfer.png)

**6. Transfer Maya and repeat the tests**

I changed Maya’s department membership from Finance to Operations and started a fresh sign-in session. This time, Operations opened and Finance denied access.

Updated department membership

![Updated department membership](Screenshots/11-maya-membership-after-transfer.png)

Operations opened after transfer

![Operations opened after transfer](Screenshots/12-maya-operations-access-after-transfer.png)

Finance denied access after transfer

![Finance denied access after transfer](Screenshots/13-maya-finance-denied-after-transfer.png)

**7. Offboard Maya**

I disabled her account and removed her department memberships. A fresh sign-in showed the account-disabled message. Active Directory showed only the default Domain Users membership.

Windows blocked the disabled account

![Windows blocked the disabled account](Screenshots/14-disabled-account-sign-in-denied.png)

Maya’s remaining group membership

![Maya’s remaining group membership](Screenshots/15-offboarding-groups-removed.png)

### Phase 4 · Automate onboarding, transfers, and offboarding

**8. Pilot onboarding with three hires**

I imported three employees from a CSV, staged their accounts as disabled, and checked their department groups. After setting temporary passwords, I enabled the accounts and verified that all three required a password change at next sign-in.

Three staged accounts and their groups

![Three staged accounts and their groups](Screenshots/16-bulk-onboarding-staged-accounts.png)

Enabled accounts with password changes required

![Enabled accounts with password changes required](Screenshots/17-bulk-onboarding-enabled.png)

**9. Check a repeat run**

I ran provisioning again with the same roster. The script skipped the three existing usernames, and a separate directory query confirmed the accounts were still enabled.

Repeat run skipped existing accounts

![Repeat run skipped existing accounts](Screenshots/20-onboarding-rerun-skips-existing-users.png)

**10. Expand to 100 employees**

I staged 97 additional accounts and verified their status, department placement, and group membership before activation. After activation, I counted 20 active employees in each department. Maya’s offboarded account remained disabled.

Readiness checks for 97 staged accounts

![Readiness checks for 97 staged accounts](Screenshots/21-bulk-onboarding-97-staged.png)

100 active employees across five departments

![100 active employees across five departments](Screenshots/22-verified-100-active-employees.png)

**11. Test the lifecycle scripts**

I ran the offboarding script on Jordan Reed. It disabled his account and removed his Finance membership. For a separate transfer test, I restored his Finance access and re-enabled the account. I ran the full roster review, then transferred Jordan to Operations and verified his new title, organizational unit, and department group.

Automated offboarding left zero department groups

![Automated offboarding left zero department groups](Screenshots/23-automated-offboarding-verified.png)

Roster review followed by automated transfer

![Roster review followed by automated transfer](Screenshots/24-automated-department-transfer.png)

### Phase 5 · Find and correct excess access

**12. Check whether the review detects an extra group**

In a controlled test using Jordan’s Finance roster entry, I added him to Operations. The review found both department groups and returned `MatchesRoster = False`.

Review detected the extra Operations group

![Review detected the extra Operations group](Screenshots/18-access-review-detected-extra-group.png)

**13. Remove the extra access and verify the result**

I removed only the Operations membership and queried Active Directory again. Jordan kept Finance, and the review returned `True`. This tested roster alignment; Maya’s workstation tests in Phase 3 separately verified file access.

Follow-up review confirmed the correction

![Follow-up review confirmed the correction](Screenshots/19-access-review-remediation-verified.png)

## 🛠️ Skills and project files

| Skill | Implementation |
| --- | --- |
| CSV provisioning | [New-LabEmployee.ps1](New-LabEmployee.ps1) stages users and skips existing accounts. |
| Role changes | [Move-LabEmployee.ps1](Move-LabEmployee.ps1) updates department, title, organizational unit, and groups. |
| Offboarding | [Disable-LabEmployee.ps1](Disable-LabEmployee.ps1) disables an account and removes department groups. |
| Access reviews | [Review-DepartmentAccess.ps1](Review-DepartmentAccess.ps1) compares enabled status and department groups with the roster. |
| Audit evidence | [100-employee review report](access-review-100.csv) records the expected and actual memberships for each rostered employee. |
