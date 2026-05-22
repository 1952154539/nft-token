# MyNFT - ERC721 NFT with ERC20 Token Purchase

## Architecture

```
┌─────────────┐     purchase(MNK)      ┌──────────────┐
│   MyToken   │ ◄────────────────────── │    MyNFT     │
│   (ERC20)   │ ──────────────────────► │   (ERC721)   │
│             │   transferFrom buyer    │              │
│  1,000,000  │   -> owner              │  mint/       │
│  initial    │                         │  purchase    │
└─────────────┘                         └──────┬───────┘
                                               │
                                          ┌────▼────┐
                                          │  IPFS   │
                                          │ metadata│
                                          │ + images│
                                          └─────────┘
```

- **MyToken.sol** - ERC20 payment token (OpenZeppelin v5.6.1), initial supply 1,000,000 MTK
- **MyNFT.sol** - ERC721 with ERC721Enumerable + ERC721URIStorage + Ownable
  - `mint(to, uri)` - Owner free mint
  - `purchase(uri)` - Public purchase with ERC20 tokens (100 MTK)
  - `setMintPrice(price)` - Owner adjusts price

## Quick Start

### 1. Setup

```bash
cd MyToken
cp env .env
source .env
```

### 2. Upload assets to IPFS

Sign up at https://pinata.cloud (free tier), get your JWT token:

```bash
export PINATA_JWT="your-pinata-jwt-token"
node scripts/upload-to-ipfs.js
```

The script outputs IPFS URIs and saves them to `assets/ipfs-uris.json`.

### 3. Deploy contracts (Sepolia testnet)

```bash
# Load env
source .env

# Deploy
forge script script/DeployNFT.s.sol \
  --rpc-url sepolia \
  --broadcast \
  --verify \
  -vvvv
```

Note the deployed addresses:
- **MyToken address**: `0x...`
- **MyNFT address**: `0x...`

### 4. Mint NFTs

Set the metadata URIs from step 2 and the NFT address:

```bash
export NFT_ADDRESS="0x..."
export METADATA_URI_1="ipfs://..."
export METADATA_URI_2="ipfs://..."
export METADATA_URI_3="ipfs://..."

forge script script/MintNFTs.s.sol \
  --rpc-url sepolia \
  --broadcast \
  -vvvv
```

### 5. View on OpenSea

```
https://testnets.opensea.io/assets/sepolia/<NFT_CONTRACT_ADDRESS>
```

## Purchase Flow

1. User acquires MTK tokens (from owner or DEX)
2. User calls `approve(nftAddress, mintPrice)` on MyToken
3. User calls `purchase(ipfsUri)` on MyNFT
4. Contract transfers MTK from buyer to owner, mints NFT to buyer

```solidity
// User perspective:
myToken.approve(nftAddress, 100 * 10**18);
myNFT.purchase("ipfs://Qm...");
```

## Contracts

| Contract | Description |
|----------|-------------|
| `src/MyToken.sol` | ERC20 payment token (MTK) |
| `src/MyNFT.sol` | ERC721 NFT with ERC20 purchase |
| `script/DeployNFT.s.sol` | Deploy script |
| `script/MintNFTs.s.sol` | Mint script |

## NFT Collection

| ID | Name | Rarity |
|----|------|--------|
| 1 | Cosmic Genesis | Legendary |
| 2 | Cyber Codex | Epic |
| 3 | Infinity Stone | Mythic |

## Sepolia Faucets

- https://www.alchemy.com/faucets/ethereum-sepolia
- https://cloud.google.com/application/web3/faucet/ethereum/sepolia
