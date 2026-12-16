const { expect } = require("chai");
const { ethers } = require("hardhat");

describe("[FIXED] Access control attack on VulnerableBank", function () {
  it("has no emergencyWithdrawAll function to exploit", async function () {
    const Bank = await ethers.getContractFactory("VulnerableBank");
    const bank = await Bank.deploy();
    await bank.waitForDeployment();

    // The function no longer exists on the ABI at all
    expect(bank.interface.hasFunction("emergencyWithdrawAll")).to.equal(false);
    console.log("emergencyWithdrawAll() removed from the contract - attack surface eliminated");
  });
});