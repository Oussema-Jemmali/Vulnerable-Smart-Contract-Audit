const { expect } = require("chai");
const { ethers } = require("hardhat");

describe("[FIXED] Weak randomness attack on VulnerableBank", function () {
  it("rejects every call to the disabled lottery", async function () {
    const Bank = await ethers.getContractFactory("VulnerableBank");
    const bank = await Bank.deploy();
    await bank.waitForDeployment();

    await expect(
      bank.playLottery({ value: ethers.parseEther("0.1") })
    ).to.be.revertedWith("Lottery disabled: VRF required");

    console.log("playLottery() disabled - no exploitable randomness left");
  });
});