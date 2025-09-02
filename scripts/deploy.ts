import { ethers, network } from "hardhat";
import { BytesLike } from "ethers";
import path from "path";
import { writeFileSync } from "fs";
import {
  getSelectors,
  deployContract,
  verifyContract,
  networkConfig,
} from "./utils";

function sleep(ms: number) {
  return new Promise((resolve) => setTimeout(resolve, ms));
}

async function main() {
  const existingSelectors: BytesLike[] = [];
  const [deployer] = await ethers.getSigners();
  console.log("Network name: " + network.name);
  console.log(`Network: ${network.name}`);
  console.log("Deploying contracts with account:", deployer.address);

  if (!(network.name in networkConfig)) {
    throw new Error(`Network ${network.name} not supported`);
  }

  const deployParams = {
    usdc_token: networkConfig[network.name].usdc_token,
    chapter_price: networkConfig[network.name].chapter_price,
  };

  console.log(deployParams);
  console.log("\nDeploying libraries...");

  // Deploy main facets
  console.log("\nDeploying main facets...");
  const { contract: bookDataFacet, contractName: bookDataFacetName } =
    await deployContract("BookDataFacet");

  await sleep(1000);
  const { contract: chapterFacet, contractName: chapterFacetName } =
    await deployContract("ChapterFacet");

  await sleep(1000);
  const { contract: completeBookFacet, contractName: completeBookFacetName } =
    await deployContract("CompleteBookFacet");

  await sleep(1000);
  const { contract: newBookFacet, contractName: newBookFacetName } =
    await deployContract("NewBookFacet");
  await sleep(1000);
  const bookDataFacetAddress = await bookDataFacet.getAddress();
  const chapterFacetAddress = await chapterFacet.getAddress();
  const completeBookFacetAddress = await completeBookFacet.getAddress();
  const newBookFacetAddress = await newBookFacet.getAddress();

  await sleep(1000);

  // Deploy main factory diamond
  // console.log("\nDeploying IndxrFactoryDiamond...");
  const BookofZora = await ethers.getContractFactory("BookofZora");
  const book_of_zora = await BookofZora.deploy(deployParams);
  await book_of_zora.waitForDeployment();

  const bookOfZoraAddress = await book_of_zora.getAddress();
  console.log("Book of Zora deployed to:", bookOfZoraAddress);
  await sleep(30000);

  const bookDataFacetSelectors = await getSelectors(
    bookDataFacet,
    bookDataFacetName,
    existingSelectors
  );
  const chapterFacetSelectors = await getSelectors(
    chapterFacet,
    chapterFacetName,
    existingSelectors
  );
  const completeBookFacetSelectors = await getSelectors(
    completeBookFacet,
    completeBookFacetName,
    existingSelectors
  );
  const newBookFacetSelectors = await getSelectors(
    newBookFacet,
    newBookFacetName,
    existingSelectors
  );
  // Prepare diamond cut for main facets
  const mainFacetCuts = [
    {
      target: bookDataFacetAddress,
      action: 0,
      selectors: bookDataFacetSelectors,
    },
    {
      target: chapterFacetAddress,
      action: 0,
      selectors: chapterFacetSelectors,
    },
    {
      target: completeBookFacetAddress,
      action: 0,
      selectors: completeBookFacetSelectors,
    },
    {
      target: newBookFacetAddress,
      action: 0,
      selectors: newBookFacetSelectors,
    },
  ];

  //Perform diamond cut for main facets
  console.log("\nPerforming diamond cut for main facets...");
  await sleep(2000);
  await verifyContract(bookDataFacetAddress);
  await sleep(2000);
  await verifyContract(chapterFacetAddress);
  await sleep(2000);
  await verifyContract(completeBookFacetAddress);
  await sleep(2000);
  await verifyContract(newBookFacetAddress);
  // Verify TalentDiamond with constructor arguments
  await sleep(2000);
  await verifyContract(bookOfZoraAddress, [deployParams]);

  await book_of_zora.diamondCut(mainFacetCuts, ethers.ZeroAddress, "0x");
  const owner = await book_of_zora.owner();
  console.log("Owner: ", owner);

  const diamondInfo = {
    bookOfZora: bookOfZoraAddress,
    facets: {
      BookDataFacet: bookDataFacetAddress,
      ChapterFacet: chapterFacetAddress,
      CompleteBookFacet: completeBookFacetAddress,
      NewBookFacet: newBookFacetAddress,
    },
  };

  const dirname = path.join(__dirname, "..", "deployedContracts");
  writeFileSync(
    path.join(dirname, `${network.name}-boz_addresses.json`),
    JSON.stringify(diamondInfo)
  );
  console.log("\nDeployment complete!");
}

main()
  .then(() => process.exit(0))
  .catch((error) => {
    console.error(error);
    process.exit(1);
  });
