const { expect } = require("chai");
const { ethers } = require("hardhat");

describe("[FIXED] Force-feeding ETH attack on VulnerableBank", function () {
  it("still allows closeBank after a forced ETH transfer", async function () {
    const [owner, attacker] = await ethers.getSigners();

    const Bank = await ethers.getContractFactory("VulnerableBank");
    const bank = await Bank.deploy();
    await bank.waitForDeployment();
    const bankAddress = await bank.getAddress();

    // Force-send 1 wei via selfdestruct, bypassing totalDeposits accounting
    const ForceFeed = await ethers.getContractFactory("ForceFeedAttacker");
    const forceFeeder = await ForceFeed.connect(attacker).deploy({ value: 1 });
    await forceFeeder.waitForDeployment();
    await forceFeeder.connect(attacker).attack(bankAddress);

    console.log("Bank balance after force-feed:", (await bank.getBalance()).toString(), "wei");

    await expect(bank.connect(owner).closeBank()).to.not.be.reverted;
    console.log("closeBank() succeeded despite the forced balance mismatch");
    expect(await bank.closed()).to.equal(true);
  });
});