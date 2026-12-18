# VulnerableBank — Smart Contract Security Assessment

![Solidity](https://img.shields.io/badge/Solidity-Smart%20Contracts-blue)
![Hardhat](https://img.shields.io/badge/Framework-Hardhat-yellow)
![Security](https://img.shields.io/badge/Focus-Smart%20Contract%20Security-red)
![Analysis](https://img.shields.io/badge/Static%20Analysis-Slither-purple)

## Project Overview

VulnerableBank is an educational smart contract security project designed to demonstrate common vulnerabilities in Solidity-based applications and explore how to identify, exploit, and mitigate them.

The project follows a practical security assessment methodology:

1. Develop a vulnerable banking smart contract.
2. Identify and analyze security weaknesses.
3. Implement attack scenarios to demonstrate their impact.
4. Develop a secured version of the contract.
5. Execute regression tests to verify the implemented protections.
6. Perform static analysis using Slither.

## Repository Structure

This project uses two main branches:

| Branch | Description |
|---|---|
| `master` | Original vulnerable smart contract and attack demonstrations. |
| `secure-version` | Improved contract with security fixes and regression tests. |

## Vulnerabilities and Mitigations

The project covers eight smart contract security issues:

| # | Vulnerability | Mitigation |
|---|---|---|
| 1 | Reentrancy | Checks-Effects-Interactions pattern and `ReentrancyGuard`. |
| 2 | Missing Access Control | Restrict sensitive operations to authorized users. |
| 3 | `tx.origin` Authentication | Use `msg.sender` and ownership-based access control. |
| 4 | Denial of Service (Unbounded Loop) | Replace unbounded processing with batched and pull-based operations. |
| 5 | Gas Griefing / Unchecked Call | Check low-level call return values. |
| 6 | Integer Overflow | Use Solidity checked arithmetic and validate payments. |
| 7 | Weak Randomness | Disable insecure lottery logic pending a secure randomness solution such as Chainlink VRF. |
| 8 | Strict Balance Equality | Use liability-based accounting instead of strict balance equality. |

## Technologies

- Solidity
- Hardhat
- JavaScript
- Node.js
- OpenZeppelin Contracts
- Slither
- Python

## Prerequisites

Install the following tools before running the project:

- Node.js and npm
- Python 3
- Git
- Slither (for static analysis)

## Installation

Clone the repository:

```bash
git clone https://github.com/Oussema-Jemmali/Vulnerable-Smart-Contract-Audit.git
cd vuln-bank
npm install
```

Compile the smart contracts:

```bash
npx hardhat compile
```

## Testing

### 1. Vulnerable Version

Switch to the vulnerable branch:

```bash
git switch master
```

Run the tests:

```bash
npx hardhat test
```

These tests demonstrate the attack scenarios against the original vulnerable contract.

### 2. Secured Version

Switch to the secured branch:

```bash
git switch secure-version
```

Run the tests:

```bash
npx hardhat test
```

These tests verify that the identified vulnerabilities have been addressed and that the expected security protections are enforced.

## Static Security Analysis with Slither

Install Slither:

```bash
python -m venv .venv-slither
```

Activate the virtual environment on Windows PowerShell:

```powershell
.\.venv-slither\Scripts\Activate.ps1
```

Install the analyzer:

```bash
pip install slither-analyzer
```

Run the analysis:

```bash
slither .
```

Export the results:

```bash
slither . --json audit-results.json
```

Run the analysis separately on each branch to compare the findings.

## Security Assessment Methodology

The assessment follows these stages:

- **Identification:** Review the smart contract source code to identify potential weaknesses.
- **Exploitation:** Develop test scenarios to demonstrate the vulnerabilities.
- **Remediation:** Implement security controls and improve the contract logic.
- **Validation:** Execute regression tests against the secured implementation.
- **Static Analysis:** Use Slither to identify additional security concerns.

## Project Team

- **Oussema Jemmali**
- **Fatma Mzoughi**

## Disclaimer

This project is developed for educational and security research purposes. The vulnerable smart contract is intentionally insecure and must never be deployed in a production environment or used to manage real funds.
