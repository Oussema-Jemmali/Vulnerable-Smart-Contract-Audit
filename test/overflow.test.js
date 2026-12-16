const { expect } = require("chai");
const { ethers } = require("hardhat");

describe("[FIXED] Integer overflow attack on VulnerableBank", function () {
  it("reverts on overflow instead of wrapping", async function () {
    const [owner, attacker] = await ethers.getSigners();

    const Bank = await ethers.getContractFactory("VulnerableBank");
    const bank = await Bank.deploy();
    await bank.waitForDeployment();

    const TICKET_PRICE = ethers.parseEther("1");
    const TWO_256 = 2n ** 256n;
    const count = (TWO_256 + TICKET_PRICE - 1n) / TICKET_PRICE;
    const wrappedTotal = (count * TICKET_PRICE) % TWO_256;

    await expect(
      bank.connect(attacker).buyTickets(count, { value: wrappedTotal })
    ).to.be.reverted; // Solidity's built-in overflow panic

    console.log("buyTickets reverted on overflow - no free tickets");
    expect(await bank.tickets(attacker.address)).to.equal(0n);
  });
});