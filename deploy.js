// scripts/deploy.js
// Deploy with: npx hardhat run scripts/deploy.js --network <network>

const { ethers } = require("hardhat");

async function main() {
  const [deployer] = await ethers.getSigners();
  console.log("Deploying with account:", deployer.address);

  const balance = await deployer.provider.getBalance(deployer.address);
  console.log("Account balance:", ethers.formatEther(balance), "ETH\n");

  const electionName = "General Election 2025";

  const VotingSystem = await ethers.getContractFactory("VotingSystem");
  const voting = await VotingSystem.deploy(electionName);
  await voting.waitForDeployment();

  const address = await voting.getAddress();
  console.log(`✅ VotingSystem deployed to: ${address}`);
  console.log(`   Election: "${electionName}"`);
  console.log(`   Owner:    ${deployer.address}`);
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
