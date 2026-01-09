// SPDX-License-Identifier: MIT
pragma solidity =0.7.6;

contract SimpleTest {
    address public deployer;
    
    constructor() {
        deployer = msg.sender;
    }
    
    function test() external pure returns (string memory) {
        return "Hello MegaETH";
    }
}