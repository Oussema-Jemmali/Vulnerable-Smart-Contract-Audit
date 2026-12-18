# 🔐 VulnerableBank — Smart Contract Security Assessment

<p align="center">
  <img src="https://img.shields.io/badge/Solidity-Smart_Contracts-black?logo=solidity" />
  <img src="https://img.shields.io/badge/Framework-Hardhat-yellow?logo=hardhat" />
  <img src="https://img.shields.io/badge/Security-Slither-red" />
  <img src="https://img.shields.io/badge/Testing-Attack_Simulation-blue" />
  <img src="https://img.shields.io/badge/Status-Completed-success" />
</p>

<p align="center">
  A practical smart contract security project demonstrating eight common Solidity vulnerabilities, exploiting them through dedicated attack contracts, auditing with Slither, and implementing security fixes validated through repeated attack testing.
</p>

---

## 📌 Project Overview

VulnerableBank is a smart contract security assessment project designed to demonstrate how common vulnerabilities can affect decentralized applications and how they can be identified, exploited, and mitigated.

The project follows a practical security testing methodology:

1. Develop a deliberately vulnerable banking smart contract.
2. Identify eight security vulnerabilities.
3. Develop dedicated attack contracts and test cases to demonstrate their exploitation.
4. Perform static security analysis using Slither.
5. Implement security improvements in a separate branch.
6. Re-execute the same attack scenarios against the secured implementation to validate the fixes.

The repository maintains two separate branches to compare the vulnerable and secured implementations.

## 🌿 Project Branches

| Branch | Description |
|---|---|
| `master` | Original vulnerable smart contract, attack contracts, exploitation tests, and Slither audit results. |
| `secure-version` | Remediated smart contract with security improvements, repeated attack tests, and Slither audit results. |

### 🔴 Vulnerable Implementation — `master`

Contains the original `VulnerableBank.sol` with eight deliberately introduced vulnerabilities.

The dedicated attack contracts and test cases demonstrate how attackers can exploit these weaknesses.

### 🟢 Secured Implementation — `secure-version`

Contains the improved version of `VulnerableBank.sol`, implementing security mechanisms such as:

- OpenZeppelin ReentrancyGuard.
- Proper access control.
- Checks-Effects-Interactions pattern.
- Pull-based payment mechanisms.
- Checked arithmetic.
- Improved balance and liability accounting.

The original attack scenarios are re-tested to verify that the corresponding vulnerabilities are mitigated or blocked.

## 🎯 Vulnerabilities Demonstrated

| # | Vulnerability | Security Fix |
|---|---|---|
| 1 | Reentrancy in `withdraw` | Checks-Effects-Interactions and `nonReentrant` |
| 2 | Missing access control on `emergencyWithdrawAll` | Vulnerable function removed |
| 3 | `tx.origin` authentication | `onlyOwner` using `msg.sender` |
| 4 | Denial of Service through unbounded loops | Batched, pull-based bonus claims |
| 5 | Gas griefing and unchecked return value | Checked low-level call result |
| 6 | Integer overflow in `buyTickets` | Checked arithmetic and exact payment validation |
| 7 | Weak randomness in `playLottery` | Lottery disabled pending a VRF-based solution |
| 8 | Strict balance equality in `closeBank` | Liabilities-based accounting |

## 🛠️ Technologies Used

| Technology | Purpose |
|---|---|
| Solidity | Smart contract development |
| Hardhat | Compilation and testing environment |
| JavaScript | Attack simulation and automated tests |
| Ethereum Virtual Machine | Smart contract execution environment |
| OpenZeppelin | Security components and access control |
| Slither | Static smart contract security analysis |
| Python | Slither virtual environment |

## ⚙️ Prerequisites

- Node.js (20.x used during development).
- npm.
- Python 3.12.
- Git.
- A Windows, Linux, or macOS development environment.

**Note:** The project was developed and tested using Node.js 20.18.1. Hardhat may display a compatibility warning depending on the installed version. Use a Node.js version supported by your installed Hardhat release.

---

## 🚀 Installation

### 1. Clone the repository

```bash
git clone <repo-url>
cd vuln-bank
```

### 2. Install project dependencies

```bash
npm install
```

---

## 🔴 Testing the Vulnerable Contract

Switch to the vulnerable branch:

```bash
git switch master
```

Compile the contracts:

```bash
npx hardhat compile
```

Execute the attack tests:

```bash
npx hardhat test
```

**Expected result:** The attack test suite demonstrates the exploitation of the eight vulnerabilities in the original contract.

### Run the Slither security audit

Create a dedicated Python virtual environment:

**Windows PowerShell:**

```powershell
python -m venv .venv-slither
```

Activate it:

```powershell
.\.venv-slither\Scripts\Activate.ps1
```

Install Slither:

```powershell
pip install slither-analyzer
```

Run the audit:

```powershell
slither .
```

Export the audit results:

```powershell
slither . --json audit-vulnerable.json
```

The `audit-vulnerable.json` file contains the static analysis results associated with the vulnerable implementation.

---

## 🟢 Testing the Secured Contract

Switch to the secured branch:

```bash
git switch secure-version
```

Install dependencies if necessary:

```bash
npm install
```

Compile the secured contract:

```bash
npx hardhat compile
```

Execute the same attack test scenarios:

```bash
npx hardhat test
```

**Expected result:** The test suite verifies that the previously demonstrated attacks are now blocked, rejected, or mitigated according to the implemented security fixes.

### Run Slither on the secured contract

Activate the existing Python environment if it is not already active:

```powershell
.\.venv-slither\Scripts\Activate.ps1
```

Run the security audit:

```powershell
slither .
```

Export the results:

```powershell
slither . --json audit-secure.json
```

The `audit-secure.json` file contains the static analysis results associated with the secured implementation.

---

## 📁 Project Structure

```text
vuln-bank/
│
├── contracts/
│   ├── VulnerableBank.sol
│   ├── ReentrancyAttacker.sol
│   ├── TxOriginAttacker.sol
│   ├── DosAttacker.sol
│   ├── ExpensiveReceiver.sol
│   ├── LotteryAttacker.sol
│   └── ForceFeedAttacker.sol
│
├── test/
│   └── *.test.js
│
├── audit-vulnerable.json
├── audit-secure.json
├── hardhat.config.js
├── package.json
└── README.md
```

**Note:** The contents of the repository depend on the selected branch. Audit reports are maintained in their corresponding branches.

## 🔬 Security Assessment Methodology

The project follows a comparative security testing approach:

| Stage | Vulnerable Branch | Secured Branch |
|---|---|---|
| Contract implementation | Deliberately vulnerable | Security improvements applied |
| Attack simulation | Exploitation demonstrated | Attacks re-tested |
| Automated testing | Original attack tests | Same attack scenarios |
| Static analysis | Slither audit | Slither audit |
| Security objective | Identify and demonstrate weaknesses | Validate remediation |

This approach helps demonstrate the importance of secure smart contract development, security auditing, and regression testing.

## 👥 Team

- **Jemmali Oussema**
- **Mzoughi Fatma**

## ⚠️ Disclaimer

This project is developed strictly for educational purposes and authorized smart contract security research.

The vulnerable implementation is intentionally insecure. Never deploy it or use it to manage real funds.

---

<p align="center">
  <b>Identify. Exploit. Audit. Secure.</b>
</p>