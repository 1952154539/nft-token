// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

interface IERC20Receiver {
    function tokensReceived(address from, uint256 amount, bytes calldata data) external;
}
