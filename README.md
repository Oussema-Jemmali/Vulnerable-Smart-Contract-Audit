# VulnerableBank — Smart Contract Security Project

This project demonstrates 8 classic smart contract vulnerabilities, exploits
each one with a dedicated attack, audits the contract with Slither, then
fixes every vulnerability and re-runs the same attacks to prove the fixes
work.

The project has two branches:

- **`master`** — the vulnerable version of `VulnerableBank.sol`, with attack
  contracts and tests that successfully exploit it.
- **`secure-version`** — the fixed version of `VulnerableBank.sol`
  (OpenZeppelin `ReentrancyGuard`, access control, checked arithmetic, pull-
  payment patterns, etc.), with the same attacks re-run to show they now
  fail or are blocked.

## Prerequisites

- **Node.js** (the project currently runs on Node 20.18.1; Hardhat will warn
  that v22+ is recommended, but v20 works)
- **npm**
- **Python 3.12** with a virtual environment for Slither (see below)
- **Git**

## 1. Clone the repository

```powershell
git clone <repo-url>
cd vuln-bank
```

## 2. Test the vulnerable contract (`master` branch)

```powershell
git checkout master
npm install
npx hardhat compile
npx hardhat test
```

Expected result: **8 passing** — every attack test successfully exploits the
vulnerable contract (drains funds, steals ownership, overflows, etc.).

## 3. Run the Slither audit on the vulnerable contract

Slither runs in a Python virtual environment. If the venv doesn't exist yet,
create it once:

```powershell
python -m venv .venv-slither
.\.venv-slither\Scripts\Activate.ps1
pip install slither-analyzer
```

If the venv already exists (e.g. you pulled it or recreated it), just
activate it:

```powershell
.\.venv-slither\Scripts\Activate.ps1
```

Then run the audit:

```powershell
slither .
```

To save the results to a file:

```powershell
slither . --json audit-vulnerable.json
```

The existing `audit-vulnerable.json` in this branch is the audit output
referenced in the project report.

Deactivate the venv when done (optional):

```powershell
deactivate
```

## 4. Switch to the secure branch and test the fixed contract

```powershell
git checkout secure-version
npm install
npx hardhat compile
npx hardhat test
```

Expected result: **8 passing** — the same attacks now fail or are blocked
(reentrancy reverts, access control rejects unauthorized callers, overflow
reverts, the lottery is disabled, etc.).

## 5. Run the Slither audit on the secure contract

Same venv as before — just activate it again if you opened a new terminal:

```powershell
.\.venv-slither\Scripts\Activate.ps1
slither .
```

Save the results:

```powershell
slither . --json audit-secure.json
```

The existing `audit-secure.json` in this branch is the audit output
referenced in the project report.

## Project structure

```
contracts/
  VulnerableBank.sol        - the bank contract (vulnerable or fixed,
                               depending on branch)
  ReentrancyAttacker.sol    - exploits Vulnerability 1 (reentrancy)
  TxOriginAttacker.sol      - exploits Vulnerability 3 (tx.origin auth)
  DosAttacker.sol           - exploits Vulnerability 4 (DoS via loop)
  ExpensiveReceiver.sol     - victim contract for Vulnerability 5
                               (gas griefing)
  LotteryAttacker.sol       - exploits Vulnerability 7 (weak randomness)
  ForceFeedAttacker.sol     - exploits Vulnerability 8 (force-fed ETH)

test/
  *.test.js                 - one test file per vulnerability, matching
                               the branch's contract behavior

audit-vulnerable.json       - Slither output (master branch only)
audit-secure.json           - Slither output (secure-version branch only)
```

## Summary of vulnerabilities

| # | Vulnerability | Fix |
|---|---|---|
| 1 | Reentrancy in `withdraw` | Checks-Effects-Interactions + `nonReentrant` |
| 2 | Missing access control on `emergencyWithdrawAll` | Function removed |
| 3 | `tx.origin` used for authentication | `onlyOwner` modifier (`msg.sender`) |
| 4 | DoS via unbounded loop in `distributeBonus` | Batched, pull-based bonus claims |
| 5 | Gas griefing / unchecked return value in `relayPayout` | Checked `call` return value |
| 6 | Integer overflow in `buyTickets` | Removed `unchecked`, exact payment check |
| 7 | Weak randomness in `playLottery` | Disabled pending a VRF-based solution |
| 8 | Strict balance equality in `closeBank` | Liabilities-based accounting |