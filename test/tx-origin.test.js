const { expect } = require("chai");
const { ethers } = require("hardhat");

describe("[FIXED] tx.origin phishing attack on VulnerableBank", function () {
  it("rejects ownership transfer attempted via a malicious contract", async function () {
    const [owner, attacker] = await ethers.getSigners();

    const Bank = await ethers.getContractFactory("VulnerableBank");
    const bank = await Bank.deploy();
    await bank.waitForDeployment();
    const bankAddress = await bank.getAddress();

    const Attacker = await ethers.getContractFactory("TxOriginAttacker");
    const phishing = await Attacker.deploy(bankAddress, attacker.address);
    await phishing.waitForDeployment();

    console.log("Owner before attack:", await bank.owner());

    await expect(
      phishing.connect(owner).claimReward()
    ).to.be.revertedWith("Not owner"); // msg.sender is the phishing contract, not the owner

    console.log("Owner after attack: ", await bank.owner());
    expect(await bank.owner()).to.equal(owner.address);
  });
});