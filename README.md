[active_directory_identity_lifecycle_lab_readme.md](https://github.com/user-attachments/files/35562834/active_directory_identity_lifecycle_lab_readme.md)
# 🛡️ Windows Server & Active Directory: Identity Lifecycle & RBAC Lab

![Windows Server](https://img.shields.io/badge/Windows_Server-Active_Directory-0078D6?style=for-the-badge&logo=windows&logoColor=white)
![PowerShell](https://img.shields.io/badge/PowerShell-Automation-5391FE?style=for-the-badge&logo=powershell&logoColor=white)
![IAM](https://img.shields.io/badge/IAM-RBAC_%26_Access_Control-2EA44F?style=for-the-badge)
![Status](https://img.shields.io/badge/Status-Completed-success?style=for-the-badge)

## 📖 Overview

This repository documents an end-to-end **Identity and Access Management (IAM)** and **Active Directory (AD)** infrastructure lab. Starting from bare-metal virtualization, I deployed a Windows Server Domain Controller (`DC01`), architected an Organizational Unit (OU) hierarchy, enforced Role-Based Access Control (RBAC) on network shares, and transitioned from manual user administration to **scalable PowerShell automation** for the entire Joiner-Mover-Leaver (JML) lifecycle.

---

## 🏗️ Architecture & Key Objectives

* **Infrastructure Foundation:** Virtualized Windows Server environment configured with static networking and Active Directory Domain Services (AD DS).
* **Role-Based Access Control (RBAC):** Least-privilege access enforcement using Security Groups and NTFS/Share permissions.
* **Joiner-Mover-Leaver (JML) Lifecycle:** Manual and automated workflows for onboarding, department transfers, and offboarding.
* **Governance & Auditing:** Automated access reviews to detect and remediate privilege creep.

---

## 🚀 Step-by-Step Implementation

### Phase 1: Infrastructure & Domain Controller Setup
Built the core server environment and promoted it to manage domain identities.

1. **Virtual Machine Provisioning** — Configured compute, memory, and storage resources for `DC01`. *(See `01-dc01-vm-summary.png`)*
2. **OS Installation** — Installed Windows Server and completed initial system configuration. *(See `02-windows-server-installed.png`)*
3. **Static Network Configuration** — Assigned a static IPv4 address and DNS settings to ensure reliable domain resolution. *(See `03-dc01-static-ip.png`)*
4. **AD DS Promotion** — Installed the Active Directory Domain Services role and promoted `DC01` to a Domain Controller. *(See `04-domain-controller-verified.png`)*

---

### Phase 2: Organizational Structure & RBAC Enforcement
Designed a clean directory structure and locked down departmental file shares using the principle of least privilege.

5. **OU Hierarchy Design** — Created dedicated Organizational Units (OUs) by department (e.g., Finance, Operations) to separate administrative boundaries and Group Policy targets. *(See `05-department-ou-structure.png`)*
6. **User & Group Provisioning** — Created initial test users and assigned them to role-specific Security Groups. *(See `06-finance-user-verified.png` & `07-finance-group-membership.png`)*
7. **Share & NTFS Permissions** — Locked down departmental folders so only authorized security groups could read/write data. *(See `08-department-folder-permissions.png`)*

---

### Phase 3: Manual Joiner-Mover-Leaver (JML) Validation
Tested access controls manually using a test user (**Maya**) to verify security boundaries before automating.

| Lifecycle Stage | Action Taken | Verification Result | Evidence |
| :--- | :--- | :--- | :--- |
| **Initial Role (Finance)** | Assigned Maya to Finance Security Group | ✅ Granted access to Finance share; ❌ Denied access to Operations share | `09`, `10` |
| **Department Transfer (Mover)** | Moved Maya from Finance to Operations | ✅ Group membership updated; ✅ Operations granted; ❌ Finance revoked | `11`, `12`, `13` |
| **Offboarding (Leaver)** | Disabled account & stripped group memberships | ❌ Domain sign-in blocked; ✅ Zero lingering group privileges | `14`, `15` |

---

### Phase 4: PowerShell Automation & Enterprise Scaling
Replaced manual GUI administration with idempotent PowerShell scripts capable of managing 100+ employees reliably.

* **Staged Bulk Onboarding:** Automated user creation in a disabled/staged state before flipping accounts active on start dates. *(See `16-bulk-onboarding-staged-accounts.png` & `17-bulk-onboarding-enabled.png`)*
* **Idempotency Safeguards:** Built checks into the onboarding script so re-running it safely skips existing users without throwing errors or duplicating accounts. *(See `20-onboarding-rerun-skips-existing-users.png`)*
* **Enterprise Scale Rollout:** Successfully staged 97 additional users and verified a full active directory of **100 active employees**. *(See `21-bulk-onboarding-97-staged.png` & `22-verified-100-active-employees.png`)*
* **Automated Transfers & Offboarding:** Scripted instant OU/group swaps for department transfers and immediate account disablement/group removal for leavers. *(See `23-automated-offboarding-verified.png` & `24-automated-department-transfer.png`)*

---

### Phase 5: Access Governance & Remediation
Implemented compliance auditing to prevent **privilege creep** (users accumulating permissions they shouldn't have).

* **Anomaly Detection:** Ran an automated access review script that flagged a user holding unauthorized extra group memberships. *(See `18-access-review-detected-extra-group.png`)*
* **Automated Remediation:** Removed the unauthorized group assignment and re-ran verification to confirm compliance. *(See `19-access-review-remediation-verified.png`)*

---

## 📸 Visual Walkthrough Index

<details>
<summary><b>Click to expand full screenshot directory</b></summary>

* `Screenshots/01-dc01-vm-summary.png` — VM hardware allocation summary
* `Screenshots/02-windows-server-installed.png` — Fresh Windows Server OS deployment
* `Screenshots/03-dc01-static-ip.png` — Static IP & DNS configuration
* `Screenshots/04-domain-controller-verified.png` — AD DS Domain Controller verification
* `Screenshots/05-department-ou-structure.png` — Departmental OU tree
* `Screenshots/06-finance-user-verified.png` — Finance user account properties
* `Screenshots/07-finance-group-membership.png` — Finance security group validation
* `Screenshots/08-department-folder-permissions.png` — NTFS/Share permissions setup
* `Screenshots/09-maya-finance-access-before-transfer.png` — Maya accessing Finance share
* `Screenshots/10-maya-operations-denied-before-transfer.png` — Maya blocked from Operations share
* `Screenshots/11-maya-membership-after-transfer.png` — Maya's updated group membership
* `Screenshots/12-maya-operations-access-after-transfer.png` — Maya accessing Operations share
* `Screenshots/13-maya-finance-denied-after-transfer.png` — Maya blocked from Finance share
* `Screenshots/14-disabled-account-sign-in-denied.png` — Sign-in blocked for disabled user
* `Screenshots/15-offboarding-groups-removed.png` — Group memberships stripped on offboard
* `Screenshots/16-bulk-onboarding-staged-accounts.png` — Initial batch of staged users
* `Screenshots/17-bulk-onboarding-enabled.png` — Initial batch enabled for login
* `Screenshots/18-access-review-detected-extra-group.png` — Access audit flagging unauthorized group
* `Screenshots/19-access-review-remediation-verified.png` — Post-remediation audit confirmation
* `Screenshots/20-onboarding-rerun-skips-existing-users.png` — Idempotent script rerun output
* `Screenshots/21-bulk-onboarding-97-staged.png` — Scaling up to 97 staged users
* `Screenshots/22-verified-100-active-employees.png` — Full 100-employee directory verification
* `Screenshots/23-automated-offboarding-verified.png` — Scripted offboarding output
* `Screenshots/24-automated-department-transfer.png` — Scripted transfer output

</details>

---

## 🛠️ Skills & Tools Demonstrated
* **Systems Administration:** Windows Server, Active Directory Domain Services (AD DS), DNS, Organizational Units (OUs)
* **Security & IAM:** Role-Based Access Control (RBAC), NTFS/Share Permissions, Least Privilege, Access Reviews
* **Automation:** PowerShell Scripting, Bulk CSV Provisioning, Idempotent Workflows, JML Lifecycle Automation
