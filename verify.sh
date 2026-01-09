#!/bin/bash

# Uniswap V3 Contract Verification Script for MegaETH Testnet
# This script verifies all deployed contracts

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}================================================"
echo -e "🔍 Uniswap V3 Contract Verification Script"
echo -e "================================================${NC}"
echo ""

# Check if deployment file exists
if [ ! -f "deployments.env" ]; then
    echo -e "${RED}❌ Error: deployments.env not found${NC}"
    echo "Please run the deployment script first."
    exit 1
fi

# Load deployment addresses
source deployments.env

echo -e "${GREEN}✅ Deployment addresses loaded${NC}"
echo ""

# Verify Core Contracts
echo -e "${BLUE}🔍 Step 1: Verifying Core Contracts${NC}"
echo "----------------------------------------"
cd foundry-core

echo "Generating verification commands for UniswapV3Factory..."
forge script script/VerifyV3Core.s.sol:VerifyV3Core --rpc-url megaeth

echo ""
echo "Verifying UniswapV3Factory..."
forge verify-contract $UNISWAP_V3_FACTORY src/UniswapV3Factory.sol:UniswapV3Factory \
    --rpc-url megaeth \
    --verifier blockscout \
    --verifier-url https://megaeth-testnet-v2.blockscout.com/api

cd ..
echo ""

# Verify Periphery Contracts
echo -e "${BLUE}🔍 Step 2: Verifying Periphery Contracts${NC}"
echo "----------------------------------------"
cd foundry-periphery

# Export all addresses for verification script
export UNISWAP_V3_FACTORY
export WETH9
export NONFUNGIBLE_TOKEN_POSITION_DESCRIPTOR
export NONFUNGIBLE_POSITION_MANAGER
export SWAP_ROUTER
export V3_MIGRATOR
export QUOTER
export QUOTER_V2
export TICK_LENS
export UNISWAP_INTERFACE_MULTICALL

echo "Generating verification commands..."
forge script script/VerifyV3Periphery.s.sol:VerifyV3Periphery --rpc-url megaeth

echo ""
echo "Verifying contracts one by one..."

# WETH9
echo -e "${YELLOW}Verifying WETH9...${NC}"
forge verify-contract $WETH9 \
    script/DeployWETH9.s.sol:WETH9 \
    --rpc-url megaeth \
    --verifier blockscout \
    --verifier-url https://megaeth-testnet-v2.blockscout.com/api

# NonfungibleTokenPositionDescriptor
echo -e "${YELLOW}Verifying NonfungibleTokenPositionDescriptor...${NC}"
forge verify-contract $NONFUNGIBLE_TOKEN_POSITION_DESCRIPTOR \
    src/NonfungibleTokenPositionDescriptor.sol:NonfungibleTokenPositionDescriptor \
    --constructor-args $(cast abi-encode "constructor(address,bytes32)" $WETH9 0x4554480000000000000000000000000000000000000000000000000000000000) \
    --rpc-url megaeth \
    --verifier blockscout \
    --verifier-url https://megaeth-testnet-v2.blockscout.com/api

# NonfungiblePositionManager
echo -e "${YELLOW}Verifying NonfungiblePositionManager...${NC}"
forge verify-contract $NONFUNGIBLE_POSITION_MANAGER \
    src/NonfungiblePositionManager.sol:NonfungiblePositionManager \
    --constructor-args $(cast abi-encode "constructor(address,address,address)" $UNISWAP_V3_FACTORY $WETH9 $NONFUNGIBLE_TOKEN_POSITION_DESCRIPTOR) \
    --rpc-url megaeth \
    --verifier blockscout \
    --verifier-url https://megaeth-testnet-v2.blockscout.com/api

# SwapRouter
echo -e "${YELLOW}Verifying SwapRouter...${NC}"
forge verify-contract $SWAP_ROUTER \
    src/SwapRouter.sol:SwapRouter \
    --constructor-args $(cast abi-encode "constructor(address,address)" $UNISWAP_V3_FACTORY $WETH9) \
    --rpc-url megaeth \
    --verifier blockscout \
    --verifier-url https://megaeth-testnet-v2.blockscout.com/api

# V3Migrator
echo -e "${YELLOW}Verifying V3Migrator...${NC}"
forge verify-contract $V3_MIGRATOR \
    src/V3Migrator.sol:V3Migrator \
    --constructor-args $(cast abi-encode "constructor(address,address,address)" $UNISWAP_V3_FACTORY $WETH9 $NONFUNGIBLE_POSITION_MANAGER) \
    --rpc-url megaeth \
    --verifier blockscout \
    --verifier-url https://megaeth-testnet-v2.blockscout.com/api

# Quoter
echo -e "${YELLOW}Verifying Quoter...${NC}"
forge verify-contract $QUOTER \
    src/lens/Quoter.sol:Quoter \
    --constructor-args $(cast abi-encode "constructor(address,address)" $UNISWAP_V3_FACTORY $WETH9) \
    --rpc-url megaeth \
    --verifier blockscout \
    --verifier-url https://megaeth-testnet-v2.blockscout.com/api

# QuoterV2
echo -e "${YELLOW}Verifying QuoterV2...${NC}"
forge verify-contract $QUOTER_V2 \
    src/lens/QuoterV2.sol:QuoterV2 \
    --constructor-args $(cast abi-encode "constructor(address,address)" $UNISWAP_V3_FACTORY $WETH9) \
    --rpc-url megaeth \
    --verifier blockscout \
    --verifier-url https://megaeth-testnet-v2.blockscout.com/api

# TickLens
echo -e "${YELLOW}Verifying TickLens...${NC}"
forge verify-contract $TICK_LENS \
    src/lens/TickLens.sol:TickLens \
    --rpc-url megaeth \
    --verifier blockscout \
    --verifier-url https://megaeth-testnet-v2.blockscout.com/api

# UniswapInterfaceMulticall
echo -e "${YELLOW}Verifying UniswapInterfaceMulticall...${NC}"
forge verify-contract $UNISWAP_INTERFACE_MULTICALL \
    src/lens/UniswapInterfaceMulticall.sol:UniswapInterfaceMulticall \
    --rpc-url megaeth \
    --verifier blockscout \
    --verifier-url https://megaeth-testnet-v2.blockscout.com/api

cd ..
echo ""

echo -e "${BLUE}================================================"
echo -e "✅ Verification Summary"
echo -e "================================================${NC}"
echo ""
echo -e "${GREEN}All contracts have been submitted for verification!${NC}"
echo ""
echo -e "${YELLOW}📋 Explorer Links:${NC}"
echo "UniswapV3Factory: https://megaeth-testnet-v2.blockscout.com/address/$UNISWAP_V3_FACTORY"
echo "WETH9: https://megaeth-testnet-v2.blockscout.com/address/$WETH9"
echo "NonfungiblePositionManager: https://megaeth-testnet-v2.blockscout.com/address/$NONFUNGIBLE_POSITION_MANAGER"
echo "SwapRouter: https://megaeth-testnet-v2.blockscout.com/address/$SWAP_ROUTER"
echo "Quoter: https://megaeth-testnet-v2.blockscout.com/address/$QUOTER"
echo "QuoterV2: https://megaeth-testnet-v2.blockscout.com/address/$QUOTER_V2"
echo ""
echo -e "${GREEN}🎊 Verification completed!${NC}"
echo -e "${YELLOW}Note: It may take a few minutes for verification to show up on the explorer.${NC}"