// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Script, console} from "forge-std/Script.sol";
import {MyToken} from "../src/MyToken.sol";
import {MyNFT} from "../src/MyNFT.sol";

contract MintNFTs is Script {
    function run() external {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");

        address nftAddr = vm.envAddress("NFT_ADDRESS");

        // IPFS metadata URIs from upload script output
        string[3] memory uris = [
            vm.envString("METADATA_URI_1"),
            vm.envString("METADATA_URI_2"),
            vm.envString("METADATA_URI_3")
        ];

        MyNFT nft = MyNFT(nftAddr);

        vm.startBroadcast(deployerPrivateKey);

        for (uint256 i = 0; i < 3; i++) {
            uint256 tokenId = nft.mint(vm.addr(deployerPrivateKey), uris[i]);
            console.log("Minted token", tokenId, "->", uris[i]);
        }

        vm.stopBroadcast();

        console.log("\n=== Minting Complete ===");
        console.log("Total supply:", nft.totalSupply());
        console.log("OpenSea: https://testnets.opensea.io/assets/sepolia/", nftAddr);
    }
}
