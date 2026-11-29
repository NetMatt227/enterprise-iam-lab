# Active Directory Identity and Access Management Lab

I built a Windows domain for Gulf Coast Technologies, a fictional company, to manage employee access from the day someone joins through the day they leave. I used Active Directory and PowerShell to provision accounts, transfer employees between departments, remove access, and check permissions against an employee roster.

I started with three pilot accounts and expanded the lab to 100 active employees across five departments. The completed review of those 100 accounts returned zero exceptions.

## Step 1 — Build the Windows domain

I created a virtual machine named `DC01` in VirtualBox and installed Windows Server 2025. This server would manage the lab’s user accounts, groups, and shared folders.

**DC01 virtual machine configuration**

![DC01 virtual machine configuration in VirtualBox](lab-gallery/01.png)

**Windows Server installed on DC01**

![Windows Server running on DC01](lab-gallery/02.png)

I assigned DC01 a static IP address so the workstation could consistently reach it. I configured Active Directory Domain Services and DNS, then verified that DC01 was the domain controller for `gct.example.test`.

**Static IP configuration**

![Static IP configuration on DC01](lab-gallery/03.png)

**Domain controller verification**

![Verification of DC01 as the domain controller](lab-gallery/04.png)

## Step 2 — Organize employees and assign department access

I created five organizational units under `Employees` for Finance, HR, IT, Marketing, and Operations. This gave each department a place for its accounts in Active Directory.

![Active Directory showing the five department organizational units](lab-gallery/05.png)

I used Maya Brooks as my Finance test employee. I verified her account and checked that she belonged to the `GG-Finance` security group.

**Maya’s Finance account**

![Maya Brooks’s Finance account in Active Directory](lab-gallery/06.png)

**Maya’s department group membership**

![Maya’s Finance security group membership](lab-gallery/07.png)

I assigned folder permissions through groups. For example, `GG-Finance` belonged to `DL-Finance-Read`, and `DL-Finance-Read` had read access to the Finance share and its underlying folder. This let me change an employee’s access by updating their department group.

![Department folder permissions assigned through a security group](lab-gallery/08.png)

## Step 3 — Test access as a Finance employee

I signed in as Maya on `WS01`, a domain-joined Windows 11 workstation. I opened both department shares in File Explorer to establish what she could access before a transfer.

**Finance opened.** Maya could reach the share required for her current department.

![Maya opens the Finance share before her transfer](lab-gallery/09.png)

**Operations denied access.** Maya could not open the other department’s share.

![Windows denies Maya access to the Operations share before her transfer](lab-gallery/10.png)

## Step 4 — Transfer Maya and verify both sides of the change

I transferred Maya from Finance to Operations and updated her department group membership. I checked the account in Active Directory, then started a fresh Windows sign-in session as Maya to test the change.

![Maya’s updated group membership after the transfer](lab-gallery/11.png)

**New access granted.** Maya could open the Operations share.

![Maya opens the Operations share after her transfer](lab-gallery/12.png)

**Previous access removed.** Windows denied Maya access to the Finance share she had opened before the transfer.

![Windows denies Maya access to the Finance share after her transfer](lab-gallery/13.png)

## Step 5 — Offboard Maya and verify sign-in was blocked

I disabled Maya’s account and removed her department group memberships. I checked both results: Windows blocked a fresh sign-in, and Active Directory showed that her department groups had been removed.

**Workstation sign-in test**

![Windows reports that Maya’s account is disabled](lab-gallery/14.png)

**Directory membership check**

![Maya’s account with department groups removed](lab-gallery/15.png)

## Step 6 — Pilot employee onboarding with three accounts

I used a CSV roster and PowerShell to provision Jordan Reed, Avery Cole, and Riley Shaw. I created the accounts in a disabled state and assigned each employee to the group listed for their department.

![Three staged accounts showing department groups and disabled status](lab-gallery/16.png)

I set temporary passwords, enabled the accounts, and verified that all three employees were required to change their password at the next sign-in.

![Three enabled pilot accounts with password change required](lab-gallery/17.png)

## Step 7 — Detect and correct excess access

I tested the access review by deliberately adding Jordan Reed, a Finance employee, to `GG-Operations`. The review compared his actual groups with the roster. It found both `GG-Finance` and `GG-Operations` and returned `MatchesRoster = False`.

![Access review flags Jordan’s extra Operations membership](lab-gallery/18.png)

I removed only `GG-Operations` and queried Active Directory again. Jordan retained `GG-Finance`, and the follow-up check returned `MatchesRoster = True`.

![Follow-up review confirms Jordan retained only his expected department group](lab-gallery/19.png)

## Step 8 — Expand onboarding to 100 active employees

Before adding more users, I reran provisioning against the original three-account roster. The script recognized each existing username and skipped it. A separate query confirmed that all three accounts were still enabled.

![Provisioning rerun skips existing usernames and confirms the accounts remain enabled](lab-gallery/20.png)

I then staged 97 additional accounts. Before activation, I checked that each account was disabled, in the expected department organizational unit, and assigned to the expected department group.

![Readiness checks for the 97 additional employee accounts](lab-gallery/21.png)

After activation, I counted enabled employees by department. Finance, HR, IT, Marketing, and Operations each had 20, for a total of **100 active employees**. I also confirmed that Maya’s offboarded account remained disabled.

![Directory query showing 20 active employees per department and Maya still disabled](lab-gallery/22.png)

## Step 9 — Verify the automated offboarding and transfer scripts

I tested `Disable-LabEmployee.ps1` on Jordan’s enabled lab account. The script disabled the account and removed `GG-Finance`. Its final check showed `Enabled = False` and zero department groups remaining.

![Automated offboarding disables Jordan and removes his department membership](lab-gallery/23.png)

For a separate transfer test, I restored Jordan’s Finance membership and re-enabled his account. I ran the 100-employee access review at that point and verified that it returned **zero exceptions**. I then used `Move-LabEmployee.ps1` to transfer Jordan to Operations. The output showed his new title, organizational unit, and `GG-Operations` membership.

![PowerShell shows the completed roster review followed by Jordan’s transfer to Operations](lab-gallery/24.png)

## Project files

| File | Purpose |
| --- | --- |
| [New-LabEmployee.ps1](New-LabEmployee.ps1) | Creates staged accounts from a CSV and skips existing usernames. |
| [Move-LabEmployee.ps1](Move-LabEmployee.ps1) | Updates an employee’s department, title, organizational unit, and group membership. |
| [Disable-LabEmployee.ps1](Disable-LabEmployee.ps1) | Disables an account and removes its department groups. |
| [Review-DepartmentAccess.ps1](Review-DepartmentAccess.ps1) | Compares each rostered employee’s account status and department groups with the expected values. |
| [access-review-100.csv](access-review-100.csv) | Records the results of the 100-employee access review. |
