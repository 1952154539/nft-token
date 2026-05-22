// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Script, console} from "forge-std/Script.sol";
import {MyToken} from "../src/MyToken.sol";
import {MyNFT} from "../src/MyNFT.sol";
import {NFTMarket} from "../src/NFTMarket.sol";

contract DeployMarket is Script {
    function run() external {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");
        address deployer = vm.addr(deployerPrivateKey);

        address tokenAddr = vm.envAddress("TOKEN_ADDRESS");

        console.log("Deployer:", deployer);
        console.log("Payment Token:", tokenAddr);

        vm.startBroadcast(deployerPrivateKey);

        NFTMarket market = new NFTMarket(tokenAddr);
        console.log("NFTMarket deployed at:", address(market));

        vm.stopBroadcast();

        console.log("\n=== Market Deployment Complete ===");
        console.log("Market:", address(market));
    }
}
