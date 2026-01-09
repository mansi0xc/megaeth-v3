// SPDX-License-Identifier: MIT
pragma solidity =0.7.6;
pragma abicoder v2;

import "forge-std/Script.sol";
import "forge-std/console.sol";
import "../src/NonfungiblePositionManager.sol";
import "../src/SwapRouter.sol";
import "../src/NonfungibleTokenPositionDescriptor.sol";
import "../src/V3Migrator.sol";
import "../src/lens/Quoter.sol";
import "../src/lens/QuoterV2.sol";
import "../src/lens/TickLens.sol";
import "../src/lens/UniswapInterfaceMulticall.sol";

contract DeployV3Periphery is Script {
    address private constant UNISWAP_V3_FACTORY = vm.envAddress("UNISWAP_V3_FACTORY");
    address private constant WETH9 = vm.envAddress("WETH9");
    
    function run() external {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");
        address deployer = vm.addr(deployerPrivateKey);
        
        console.log("Deployer address:", deployer);
        console.log("Deployer balance:", deployer.balance);
        console.log("UniswapV3Factory:", UNISWAP_V3_FACTORY);
        console.log("WETH9:", WETH9);
        
        vm.startBroadcast(deployerPrivateKey);
        
        // Deploy NonfungibleTokenPositionDescriptor
        NonfungibleTokenPositionDescriptor positionDescriptor = new NonfungibleTokenPositionDescriptor(
            WETH9,
            // bytes32("ETH") for native currency label
            0x4554480000000000000000000000000000000000000000000000000000000000
        );
        console.log("NonfungibleTokenPositionDescriptor deployed at:", address(positionDescriptor));
        
        // Deploy NonfungiblePositionManager
        NonfungiblePositionManager positionManager = new NonfungiblePositionManager(
            UNISWAP_V3_FACTORY,
            WETH9,
            address(positionDescriptor)
        );
        console.log("NonfungiblePositionManager deployed at:", address(positionManager));
        
        // Deploy SwapRouter
        SwapRouter swapRouter = new SwapRouter(UNISWAP_V3_FACTORY, WETH9);
        console.log("SwapRouter deployed at:", address(swapRouter));
        
        // Deploy V3Migrator
        V3Migrator migrator = new V3Migrator(
            UNISWAP_V3_FACTORY,
            WETH9,
            address(positionManager)
        );
        console.log("V3Migrator deployed at:", address(migrator));
        
        // Deploy Quoter
        Quoter quoter = new Quoter(UNISWAP_V3_FACTORY, WETH9);
        console.log("Quoter deployed at:", address(quoter));
        
        // Deploy QuoterV2
        QuoterV2 quoterV2 = new QuoterV2(UNISWAP_V3_FACTORY, WETH9);
        console.log("QuoterV2 deployed at:", address(quoterV2));
        
        // Deploy TickLens
        TickLens tickLens = new TickLens();
        console.log("TickLens deployed at:", address(tickLens));
        
        // Deploy UniswapInterfaceMulticall
        UniswapInterfaceMulticall interfaceMulticall = new UniswapInterfaceMulticall();
        console.log("UniswapInterfaceMulticall deployed at:", address(interfaceMulticall));
        
        vm.stopBroadcast();
        
        // Save deployment info to file
        string memory deploymentInfo = string(
            abi.encodePacked(
                "NONFUNGIBLE_TOKEN_POSITION_DESCRIPTOR=", vm.toString(address(positionDescriptor)), "\n",
                "NONFUNGIBLE_POSITION_MANAGER=", vm.toString(address(positionManager)), "\n",
                "SWAP_ROUTER=", vm.toString(address(swapRouter)), "\n",
                "V3_MIGRATOR=", vm.toString(address(migrator)), "\n",
                "QUOTER=", vm.toString(address(quoter)), "\n",
                "QUOTER_V2=", vm.toString(address(quoterV2)), "\n",
                "TICK_LENS=", vm.toString(address(tickLens)), "\n",
                "UNISWAP_INTERFACE_MULTICALL=", vm.toString(address(interfaceMulticall)), "\n"
            )
        );
        
        vm.writeFile("deployments/periphery.env", deploymentInfo);
        console.log("Periphery deployment info saved to deployments/periphery.env");
    }
}