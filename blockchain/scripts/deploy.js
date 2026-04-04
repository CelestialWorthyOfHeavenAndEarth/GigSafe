const { ethers } = require("hardhat");

async function main() {
  const [deployer] = await ethers.getSigners();
  console.log("Deploying contracts with account:", deployer.address);
  console.log("Account balance:", (await deployer.provider.getBalance(deployer.address)).toString());

  // Deploy GigSafePayout
  const GigSafePayout = await ethers.getContractFactory("GigSafePayout");
  const payout = await GigSafePayout.deploy(deployer.address); // deployer is oracle for now
  await payout.waitForDeployment();
  const payoutAddress = await payout.getAddress();
  console.log("GigSafePayout deployed to:", payoutAddress);

  // Deploy WeatherOracle
  const WeatherOracle = await ethers.getContractFactory("WeatherOracle");
  const oracle = await WeatherOracle.deploy(payoutAddress);
  await oracle.waitForDeployment();
  const oracleAddress = await oracle.getAddress();
  console.log("WeatherOracle deployed to:", oracleAddress);

  // Set oracle address in payout contract
  await payout.setOracle(oracleAddress);
  console.log("Oracle set in GigSafePayout");

  console.log("\n--- Deployment Summary ---");
  console.log("GigSafePayout:", payoutAddress);
  console.log("WeatherOracle:", oracleAddress);
  console.log("Owner/Deployer:", deployer.address);
}

main()
  .then(() => process.exit(0))
  .catch((error) => {
    console.error(error);
    process.exit(1);
  });
