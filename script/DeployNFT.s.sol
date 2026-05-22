// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Script, console} from "forge-std/Script.sol";
import {MyToken} from "../src/MyToken.sol";
import {MyNFT} from "../src/MyNFT.sol";

contract DeployNFT is Script {
    function run() external {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");
        address deployer = vm.addr(deployerPrivateKey);

        console.log("Deployer:", deployer);

        vm.startBroadcast(deployerPrivateKey);

        // 1. Deploy payment token (ERC20) with 1,000,000 initial supply
        MyToken token = new MyToken(1_000_000);
        console.log("MyToken deployed at:", address(token));

        // 2. Deploy NFT contract with mint price = 100 MTK (100 * 10^18)
        uint256 mintPrice = 100 * 10 ** 18;
        MyNFT nft = new MyNFT(address(token), mintPrice);
        console.log("MyNFT deployed at:", address(nft));
        console.log("Mint price:", mintPrice / 10 ** 18, "MTK");

        vm.stopBroadcast();

        console.log("\n=== Deployment Complete ===");
        console.log("Token:", address(token));
        console.log("NFT  :", address(nft));
        console.log("\nOpenSea testnet link:");
        console.log("https://testnets.opensea.io/assets/sepolia/", address(nft));
    }
}
