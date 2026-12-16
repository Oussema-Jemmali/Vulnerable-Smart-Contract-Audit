// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract VulnerableBank {
    address public owner;
    mapping(address => uint256) public balances;
    mapping(address => uint256) public pendingPayouts;
    mapping(address => uint256) public tickets;
    address[] public depositors;
    uint256 public totalDeposits;
    uint256 public constant TICKET_PRICE = 1 ether;
    bool public closed;

    constructor() {
        owner = msg.sender;
    }

    function deposit() external payable {
        if (balances[msg.sender] == 0) {
            depositors.push(msg.sender);
        }
        balances[msg.sender] += msg.value;
        totalDeposits += msg.value;
    }

    // VULN 1: Reentrancy (ETH sent BEFORE the balance update)
    function withdraw(uint256 amount) external {
        require(balances[msg.sender] >= amount, "Insufficient balance");
        (bool ok, ) = msg.sender.call{value: amount}("");
        require(ok, "Transfer failed");
        unchecked {
            balances[msg.sender] -= amount;
            totalDeposits -= amount;
        }
    }

    // VULN 2: Missing access control (anyone can drain the bank)
    function emergencyWithdrawAll() external {
        payable(msg.sender).transfer(address(this).balance);
    }

    // VULN 3: Authentication with tx.origin (phishing attack)
    function setOwner(address newOwner) external {
        require(tx.origin == owner, "Not owner");
        owner = newOwner;
    }

    // VULN 4: DoS (unbounded loop + one failing recipient blocks everyone)
    function distributeBonus() external payable {
        require(msg.sender == owner, "Not owner");
        uint256 share = msg.value / depositors.length;
        for (uint256 i = 0; i < depositors.length; i++) {
            (bool ok, ) = depositors[i].call{value: share}("");
            require(ok, "Payment failed");
        }
    }

    // VULN 5: Gas griefing + unchecked return value
    // Anyone can relay a payout. A relayer who gives too little gas makes the
    // recipient's call fail, but the payout is already erased.
    function schedulePayout(address to) external payable {
        require(msg.sender == owner, "Not owner");
        pendingPayouts[to] += msg.value;
    }

    function relayPayout(address to) external {
        uint256 amount = pendingPayouts[to];
        require(amount > 0, "Nothing to pay");
        pendingPayouts[to] = 0;
        to.call{value: amount}(""); // return value ignored
    }

    // VULN 6: Integer overflow (unchecked multiplication)
    function buyTickets(uint256 count) external payable {
        uint256 total;
        unchecked {
            total = count * TICKET_PRICE;
        }
        require(msg.value >= total, "Not enough ETH");
        tickets[msg.sender] += count;
    }

    // VULN 7: Weak randomness (predictable block values)
    function playLottery() external payable {
        require(msg.value == 0.1 ether, "Entry is 0.1 ETH");
        uint256 rand = uint256(
            keccak256(abi.encodePacked(block.timestamp, block.prevrandao, msg.sender))
        ) % 10;
        if (rand == 0) {
            payable(msg.sender).transfer(address(this).balance / 2);
        }
    }

    // VULN 8: Strict balance check (ETH can be force-sent with selfdestruct)
    function closeBank() external {
        require(msg.sender == owner, "Not owner");
        require(address(this).balance == totalDeposits, "Unexpected funds");
        closed = true;
    }

    function getBalance() external view returns (uint256) {
        return address(this).balance;
    }
}