// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {ERC721} from "../lib/openzeppelin-contracts/contracts/token/ERC721/ERC721.sol";
import {ERC721Enumerable} from "../lib/openzeppelin-contracts/contracts/token/ERC721/extensions/ERC721Enumerable.sol";
import {ERC721URIStorage} from "../lib/openzeppelin-contracts/contracts/token/ERC721/extensions/ERC721URIStorage.sol";
import {Ownable} from "../lib/openzeppelin-contracts/contracts/access/Ownable.sol";

interface IERC20 {
    function transferFrom(address sender, address recipient, uint256 amount) external returns (bool);
    function transfer(address recipient, uint256 amount) external returns (bool);
    function balanceOf(address account) external view returns (uint256);
}

contract MyNFT is ERC721, ERC721Enumerable, ERC721URIStorage, Ownable {
    uint256 private _nextTokenId;
    IERC20 public paymentToken;
    uint256 public mintPrice;

    event MintPriceUpdated(uint256 newPrice);
    event NFTMinted(address indexed to, uint256 indexed tokenId, string uri);
    event NFTPurchased(address indexed buyer, uint256 indexed tokenId, string uri);

    constructor(
        address _paymentToken,
        uint256 _mintPrice
    ) ERC721("MyNFT", "MNFT") Ownable(msg.sender) {
        paymentToken = IERC20(_paymentToken);
        mintPrice = _mintPrice;
    }

    function setMintPrice(uint256 _newPrice) external onlyOwner {
        mintPrice = _newPrice;
        emit MintPriceUpdated(_newPrice);
    }

    event TokenURIUpdated(uint256 indexed tokenId, string newUri);

    /// @notice Owner can update tokenURI after minting
    function setTokenURI(uint256 tokenId, string memory uri) external onlyOwner {
        _requireOwned(tokenId);
        _setTokenURI(tokenId, uri);
        emit TokenURIUpdated(tokenId, uri);
    }

    /// @notice Owner mints NFT for free
    function mint(address to, string memory uri) external onlyOwner returns (uint256) {
        uint256 tokenId = ++_nextTokenId;
        _safeMint(to, tokenId);
        _setTokenURI(tokenId, uri);
        emit NFTMinted(to, tokenId, uri);
        return tokenId;
    }

    /// @notice Public purchase with ERC20 tokens
    function purchase(string memory uri) external returns (uint256) {
        require(mintPrice > 0, "Minting is not available");
        require(
            paymentToken.balanceOf(msg.sender) >= mintPrice,
            "Insufficient token balance"
        );

        require(
            paymentToken.transferFrom(msg.sender, owner(), mintPrice),
            "Token transfer failed"
        );

        uint256 tokenId = ++_nextTokenId;
        _safeMint(msg.sender, tokenId);
        _setTokenURI(tokenId, uri);
        emit NFTPurchased(msg.sender, tokenId, uri);
        return tokenId;
    }

    // The following functions are overrides required by Solidity.

    function _update(address to, uint256 tokenId, address auth)
        internal
        override(ERC721, ERC721Enumerable)
        returns (address)
    {
        return super._update(to, tokenId, auth);
    }

    function _increaseBalance(address account, uint128 value)
        internal
        override(ERC721, ERC721Enumerable)
    {
        super._increaseBalance(account, value);
    }

    function tokenURI(uint256 tokenId)
        public
        view
        override(ERC721, ERC721URIStorage)
        returns (string memory)
    {
        return super.tokenURI(tokenId);
    }

    function supportsInterface(bytes4 interfaceId)
        public
        view
        override(ERC721, ERC721Enumerable, ERC721URIStorage)
        returns (bool)
    {
        return super.supportsInterface(interfaceId);
    }
}
