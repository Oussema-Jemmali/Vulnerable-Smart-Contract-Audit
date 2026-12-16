const { expect } = require("chai");
const { ethers, network } = require("hardhat");

describe("Weak randomness attack on VulnerableBank", function () {
  it("lets the attacker only play on blocks it knows it will win", async function () {
    const [owner, alice] = await ethers.getSigners();

    const Bank = await ethers.getContractFactory("VulnerableBank");
    const bank = await Bank.deploy();
    await bank.waitForDeployment();
    const bankAddress = await bank.getAddress();

    // Fund the pot so there is something worth winning
    await bank.connect(alice).playLottery({ value: ethers.parseEther("0.1") });

    const Attacker = await ethers.getContractFactory("LotteryAttacker");
    const attacker = await Attacker.deploy(bankAddress);
    await attacker.waitForDeployment();
    const attackerAddress = await attacker.getAddress();

    let won = false;
    for (let i = 0; i < 30 && !won; i++) {
      const balanceBefore = await ethers.provider.getBalance(attackerAddress);
      try {
        await attacker.attack({ value: ethers.parseEther("0.1") });
        const balanceAfter = await ethers.provider.getBalance(attackerAddress);
        if (balanceAfter > balanceBefore) {
          won = true;
          console.log(`Won on attempt ${i + 1}`);
          console.log("Attacker contract balance:", ethers.formatEther(balanceAfter), "ETH");
        }
      } catch (e) {
        // Reverted because this block was not a winning block - costs nothing but gas
      }
      await network.provider.send("evm_mine");
    }

    expect(won).to.equal(true);
  });
});