// IPFS Upload Script using Pinata
// Usage:
//   1. Sign up at https://pinata.cloud and get API Key + API Secret
//   2. npm install @pinata/sdk
//   3. PINATA_API_KEY=xxx PINATA_API_SECRET=yyy node scripts/upload-to-ipfs.js

const fs = require("fs");
const path = require("path");

const PINATA_API_KEY = process.env.PINATA_API_KEY || "";
const PINATA_API_SECRET = process.env.PINATA_API_SECRET || "";
const PINATA_JWT = process.env.PINATA_JWT || "";

async function main() {
  // ── Dynamically load pinata SDK ─────────────────────────────────
  let pinataSDK;
  try {
    pinataSDK = require("@pinata/sdk");
  } catch {
    console.log("Installing @pinata/sdk ...");
    require("child_process").execSync("npm install @pinata/sdk", { stdio: "inherit" });
    pinataSDK = require("@pinata/sdk");
  }

  let pinata;
  if (PINATA_JWT) {
    pinata = new pinataSDK({ pinataJWTKey: PINATA_JWT });
  } else if (PINATA_API_KEY && PINATA_API_SECRET) {
    pinata = new pinataSDK(PINATA_API_KEY, PINATA_API_SECRET);
  } else {
    console.error("ERROR: Set PINATA_JWT or PINATA_API_KEY + PINATA_API_SECRET");
    console.error("  Sign up at https://pinata.cloud to get credentials");
    process.exit(1);
  }

  const assetsDir = path.join(__dirname, "..", "assets");
  const imagesDir = path.join(assetsDir, "images");
  const metadataDir = path.join(assetsDir, "metadata");

  // ── Step 1: Upload images to IPFS ──────────────────────────────
  console.log("\n=== Uploading images to IPFS ===\n");
  const imageURIs = {};
  for (let i = 1; i <= 3; i++) {
    const imgPath = path.join(imagesDir, `${i}.svg`);
    const stream = fs.createReadStream(imgPath);
    const result = await pinata.pinFileToIPFS(stream, {
      pinataMetadata: { name: `MyNFT-${i}.svg` },
    });
    const uri = `ipfs://${result.IpfsHash}`;
    imageURIs[i] = uri;
    console.log(`  Image ${i}: ${uri}`);
    console.log(`  Gateway : https://gateway.pinata.cloud/ipfs/${result.IpfsHash}`);
  }

  // ── Step 2: Create and upload metadata JSON ────────────────────
  console.log("\n=== Uploading metadata to IPFS ===\n");
  const metadataURIs = {};
  for (let i = 1; i <= 3; i++) {
    const metaPath = path.join(metadataDir, `${i}.json`);
    let meta = JSON.parse(fs.readFileSync(metaPath, "utf-8"));
    meta.image = imageURIs[i];

    const result = await pinata.pinJSONToIPFS(meta, {
      pinataMetadata: { name: `MyNFT-metadata-${i}.json` },
    });
    const uri = `ipfs://${result.IpfsHash}`;
    metadataURIs[i] = uri;
    console.log(`  Metadata ${i}: ${uri}`);
    console.log(`  Gateway    : https://gateway.pinata.cloud/ipfs/${result.IpfsHash}`);
  }

  // ── Step 3: Write results ──────────────────────────────────────
  const output = {
    images: imageURIs,
    metadata: metadataURIs,
    baseURI: "",
  };
  const outputPath = path.join(assetsDir, "ipfs-uris.json");
  fs.writeFileSync(outputPath, JSON.stringify(output, null, 2));
  console.log(`\nResults saved to: ${outputPath}`);
  console.log("\n=== Ready to mint! Use these metadata URIs in your mint calls ===");
  for (let i = 1; i <= 3; i++) {
    console.log(`  NFT ${i}: ${metadataURIs[i]}`);
  }
}

main().catch(console.error);
