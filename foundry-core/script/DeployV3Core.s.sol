// SPDX-License-Identifier: MIT
pragma solidity =0.7.6;

import "../src/UniswapV3Factory.sol";

// Simple deployment script without forge-std dependencies
contract DeployV3Core {
    UniswapV3Factory public factory;
    
    constructor() {
        // Deploy UniswapV3Factory
        factory = new UniswapV3Factory();
    }
    
    function getFactoryAddress() external view returns (address) {
        return address(factory);
    }
}