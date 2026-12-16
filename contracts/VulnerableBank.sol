
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/utils/ReentrancyGuard.sol";

contract VulnerableBank is ReentrancyGuard {
    address public owner;

    mapping(address => uint256) public balances;
    mapping(address => uint256) public pendingPayouts;
    mapping(address => uint256) public pendingBonuses;
    mapping(address => uint256) public tickets;
    mapping(address => bool) public isDepositor;

    address[] public depositors;

    uint256 public totalDeposits;
    uint256 public totalPendingPayouts;
    uint256 public totalBonusLiabilities;

    uint256 public constant TICKET_PRICE = 1 ether;

    bool public closed;

    // Bonus distribution state
    bool public distributionInProgress;
    uint256 public distributionShare;
    uint256 public distributionCursor;
    uint256 public distributionLength;

    event Deposited(address indexed user, uint256 amount);
    event Withdrawn(address indexed user, uint256 amount);
    event OwnershipTransferred(address indexed oldOwner, address indexed newOwner);
    event BonusDistributionStarted(uint256 totalShare, uint256 recipients);
    event BonusClaimed(address indexed user, uint256 amount);
    event PayoutScheduled(address indexed recipient, uint256 amount);
    event PayoutRelayed(address indexed recipient, uint256 amount);
    event BankClosed();
    event SurplusWithdrawn(uint256 amount);

    modifier onlyOwner() {
        require(msg.sender == owner, "Not owner");
        _;
    }

    modifier whenNotClosed() {
        require(!closed, "Bank is closed");
        _;
    }

    constructor() {
        owner = msg.sender;
    }

    // FIX 1: Checks-Effects-Interactions + ReentrancyGuard
    function withdraw(uint256 amount) external nonReentrant {
        require(amount > 0, "Invalid amount");
        require(balances[msg.sender] >= amount, "Insufficient balance");

        balances[msg.sender] -= amount;
        totalDeposits -= amount;

        (bool ok, ) = payable(msg.sender).call{value: amount}("");
        require(ok, "Transfer failed");

        emit Withdrawn(msg.sender, amount);
    }

    function deposit() external payable whenNotClosed {
        require(msg.value > 0, "Zero deposit");

        if (!isDepositor[msg.sender]) {
            isDepositor[msg.sender] = true;
            depositors.push(msg.sender);
        }

        balances[msg.sender] += msg.value;
        totalDeposits += msg.value;

        emit Deposited(msg.sender, msg.value);
    }

    // FIX 2: emergencyWithdrawAll() removed.
    // No unrestricted function can drain the bank.

    // FIX 3: Use msg.sender, not tx.origin.
    function setOwner(address newOwner) external onlyOwner {
        require(newOwner != address(0), "Invalid owner");

        address oldOwner = owner;
        owner = newOwner;

        emit OwnershipTransferred(oldOwner, newOwner);
    }

    // FIX 4: Start a bonus distribution without external calls or
    // an unbounded loop in a single transaction.
    function distributeBonus()
        external
        payable
        onlyOwner
        whenNotClosed
    {
        require(!distributionInProgress, "Distribution in progress");
        require(msg.value > 0, "Zero bonus");

        uint256 length = depositors.length;
        require(length > 0, "No depositors");

        uint256 share = msg.value / length;
        require(share > 0, "Bonus too small");

        distributionShare = share;
        distributionCursor = 0;
        distributionLength = length;
        distributionInProgress = true;

        totalBonusLiabilities += share * length;

        emit BonusDistributionStarted(share, length);
    }

    // Process a limited number of recipients per transaction.
    function processBonusDistribution(uint256 batchSize)
        external
    {
        require(distributionInProgress, "No active distribution");
        require(batchSize > 0 && batchSize <= 100, "Invalid batch size");

        uint256 end = distributionCursor + batchSize;

        if (end > distributionLength) {
            end = distributionLength;
        }

        for (uint256 i = distributionCursor; i < end; i++) {
            pendingBonuses[depositors[i]] += distributionShare;
        }

        distributionCursor = end;

        if (distributionCursor == distributionLength) {
            distributionInProgress = false;
        }
    }

    // Each user claims their bonus independently.
    function claimBonus() external nonReentrant {
        require(!distributionInProgress, "Distribution not finished");

        uint256 amount = pendingBonuses[msg.sender];
        require(amount > 0, "No bonus available");

        pendingBonuses[msg.sender] = 0;
        totalBonusLiabilities -= amount;

        (bool ok, ) = payable(msg.sender).call{value: amount}("");
        require(ok, "Bonus transfer failed");

        emit BonusClaimed(msg.sender, amount);
    }

    // Schedule a payout for a recipient.
    function schedulePayout(address to)
        external
        payable
        onlyOwner
        whenNotClosed
    {
        require(to != address(0), "Invalid recipient");
        require(msg.value > 0, "Zero payout");

        pendingPayouts[to] += msg.value;
        totalPendingPayouts += msg.value;

        emit PayoutScheduled(to, msg.value);
    }

    // FIX 5: Check the call result. A failed transfer reverts,
    // restoring the pending payout automatically.
    function relayPayout(address to) external nonReentrant {
        uint256 amount = pendingPayouts[to];
        require(amount > 0, "Nothing to pay");

        pendingPayouts[to] = 0;
        totalPendingPayouts -= amount;

        (bool ok, ) = payable(to).call{value: amount}("");
        require(ok, "Payout failed");

        emit PayoutRelayed(to, amount);
    }

    // FIX 6: Checked arithmetic and exact payment.
    function buyTickets(uint256 count)
        external
        payable
        whenNotClosed
    {
        require(count > 0, "Invalid ticket count");

        uint256 total = count * TICKET_PRICE;
        require(msg.value == total, "Incorrect payment");

        tickets[msg.sender] += count;
    }

    // FIX 7: Lottery disabled until a secure randomness
    // solution such as Chainlink VRF is integrated.
    function playLottery() external payable {
        revert("Lottery disabled: VRF required");
    }

    // FIX 8: Forced ETH no longer prevents closing the bank.
    function closeBank() external onlyOwner {
        require(!closed, "Already closed");

        closed = true;

        emit BankClosed();
    }

    // The owner can withdraw only funds exceeding tracked liabilities,
    // and only after the bank is closed.
    function withdrawSurplus() external onlyOwner nonReentrant {
        require(closed, "Bank must be closed");
        require(!distributionInProgress, "Distribution in progress");

        uint256 liabilities =
            totalDeposits +
            totalPendingPayouts +
            totalBonusLiabilities;

        uint256 currentBalance = address(this).balance;

        require(currentBalance > liabilities, "No surplus");

        uint256 surplus = currentBalance - liabilities;

        (bool ok, ) = payable(owner).call{value: surplus}("");
        require(ok, "Surplus transfer failed");

        emit SurplusWithdrawn(surplus);
    }

    function getBalance() external view returns (uint256) {
        return address(this).balance;
    }

    function getDepositorsCount() external view returns (uint256) {
        return depositors.length;
    }
}
