const { expect } = require("chai");
const { ethers } = require("hardhat");

describe("[FIXED] DoS attack on VulnerableBank", function () {
  it("lets every other depositor still claim their bonus despite a hostile depositor", async function () {
    const [owner, alice, bob] = await ethers.getSigners();

    const Bank = await ethers.getContractFactory("VulnerableBank");
    const bank = await Bank.deploy();
    await bank.waitForDeployment();
    const bankAddress = await bank.getAddress();

    await bank.connect(alice).deposit({ value: ethers.parseEther("1") });
    await bank.connect(bob).deposit({ value: ethers.parseEther("1") });

    const Attacker = await ethers.getContractFactory("DosAttacker");
    const dos = await Attacker.deploy(bankAddress);
    await dos.waitForDeployment();
    await dos.joinAsDepositor({ value: ethers.parseEther("1") });

    // Owner starts the distribution (no external calls here)
    await bank.connect(owner).distributeBonus({ value: ethers.parseEther("0.3") });

    // Process all depositors in batches (still no external calls)
    await bank.processBonusDistribution(100);

    // Alice and Bob can claim even though the attacker is one of the depositors
    await expect(bank.connect(alice).claimBonus()).to.not.be.reverted;
    await expect(bank.connect(bob).claimBonus()).to.not.be.reverted;

    console.log("Alice and Bob successfully claimed their bonus despite the hostile depositor");

    // The attacker's own claim may fail (no receive()), but that only
    // affects the attacker - not anyone else
  });
});