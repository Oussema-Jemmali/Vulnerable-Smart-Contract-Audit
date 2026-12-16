// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract ExpensiveReceiver {
    uint256[] public data;

    // Burns a lot of gas on every ETH receipt, far more than a
    // griefer will bother forwarding.
    receive() external payable {
        for (uint256 i = 0; i < 50; i++) {
            data.push(i);
        }
    }
}