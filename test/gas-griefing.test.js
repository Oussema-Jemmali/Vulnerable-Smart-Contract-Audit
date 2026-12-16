const { expect } = require("chai");
const { ethers } = require("hardhat");

describe("[FIXED] Gas griefing attack on VulnerableBank", function () {
  it("reverts instead of silently erasing the payout", async function () {
    const [owner, attacker] = await ethers.getSigners();

    const Bank = await ethers.getContractFactory("VulnerableBank");
    const bank = await Bank.deploy();
    await bank.waitForDeployment();

    const Victim = await ethers.getContractFactory("ExpensiveReceiver");
    const victim = await Victim.deploy();
    await victim.waitForDeployment();
    const victimAddress = await victim.getAddress();

    await bank.connect(owner).schedulePayout(victimAddress, { value: ethers.parseEther("1") });
    console.log("Pending payout before attack:", ethers.formatEther(await bank.pendingPayouts(victimAddress)), "ETH");

    await expect(
      bank.connect(attacker).relayPayout(victimAddress, { gasLimit: 100000 })
    ).to.be.reverted; // "Payout failed" - not enough gas forwarded

    console.log("Pending payout after attack: ", ethers.formatEther(await bank.pendingPayouts(victimAddress)), "ETH");
    expect(await bank.pendingPayouts(victimAddress)).to.equal(ethers.parseEther("1"));
  });
});