const { expect } = require("chai");
const { ethers } = require("hardhat");

describe("[FIXED] Reentrancy attack on VulnerableBank", function () {
  it("blocks the reentrant withdraw via nonReentrant", async function () {
    const [owner, alice, attacker] = await ethers.getSigners();

    const Bank = await ethers.getContractFactory("VulnerableBank");
    const bank = await Bank.deploy();
    await bank.waitForDeployment();
    const bankAddress = await bank.getAddress();

    await bank.connect(alice).deposit({ value: ethers.parseEther("5") });
    console.log("Bank balance before attack:", ethers.formatEther(await bank.getBalance()), "ETH");

    const Attacker = await ethers.getContractFactory("ReentrancyAttacker");
    const attackerContract = await Attacker.connect(attacker).deploy(bankAddress);
    await attackerContract.waitForDeployment();

    await expect(
      attackerContract.connect(attacker).attack({ value: ethers.parseEther("1") })
    ).to.be.reverted; // reverts inside the reentrant call

    console.log("Bank balance after attack: ", ethers.formatEther(await bank.getBalance()), "ETH");
    // Bank still holds Alice's funds; attacker never drained it
    expect(await bank.getBalance()).to.equal(ethers.parseEther("5"));
  });
});