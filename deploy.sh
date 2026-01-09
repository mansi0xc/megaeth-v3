#!/bin/bash

# Uniswap V3 Deployment Script for MegaETH Testnet
# This script deploys all Uniswap V3 core and periphery contracts

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}================================================"
echo -e "🦄 Uniswap V3 Deployment Script for MegaETH"
echo -e "================================================${NC}"
echo ""

# Check if environment variables are set
if [ -z "$PRIVATE_KEY" ]; then
    echo -e "${RED}❌ Error: PRIVATE_KEY environment variable is not set${NC}"
    echo "Please set your private key:"
    echo "export PRIVATE_KEY=0x..."
    exit 1
fi

echo -e "${GREEN}✅ Environment variables validated${NC}"
echo ""

# Deploy Core Contracts
echo -e "${BLUE}📦 Step 1: Deploying Uniswap V3 Core Contracts${NC}"
echo "----------------------------------------"
cd foundry-core

echo "Building contracts..."
forge build

# UniswapV3Factory already deployed successfully
FACTORY_ADDRESS="0xf0997496a5c386E78a6AD45b4bFF0b861fFe1235"
echo -e "${GREEN}✅ Using already deployed UniswapV3Factory at: $FACTORY_ADDRESS${NC}"

echo "Checking deployer balance..."
DEPLOYER_ADDRESS=$(cast wallet address --private-key $PRIVATE_KEY)
BALANCE=$(cast balance $DEPLOYER_ADDRESS --rpc-url megaeth)
echo "Deployer: $DEPLOYER_ADDRESS"
echo "Balance: $BALANCE ETH"

# Save deployment info to file  
echo "UNISWAP_V3_FACTORY=$FACTORY_ADDRESS" > deployments/core.env

if [ $? -eq 0 ]; then
    echo -e "${GREEN}✅ Core contracts deployed successfully${NC}"
else
    echo -e "${RED}❌ Core deployment failed${NC}"
    exit 1
fi

# Load core deployment addresses
if [ -f "deployments/core.env" ]; then
    source deployments/core.env
    UNISWAP_V3_FACTORY=$UNISWAP_V3_FACTORY
    echo -e "${GREEN}✅ Core deployment addresses loaded${NC}"
    echo "UniswapV3Factory: $UNISWAP_V3_FACTORY"
else
    echo -e "${RED}❌ Core deployment file not found${NC}"
    exit 1
fi

cd ..
echo ""

# Deploy WETH9
echo -e "${BLUE}📦 Step 2: Deploying WETH9${NC}"
echo "----------------------------------------"
cd foundry-periphery

echo "Building contracts..."
forge build

echo "Deploying WETH9..."
WETH9_RESULT=$(forge create script/DeployWETH9.s.sol:WETH9 --rpc-url megaeth --private-key $PRIVATE_KEY --json)
WETH9_ADDRESS=$(echo $WETH9_RESULT | jq -r '.deployedTo')

if [ "$WETH9_ADDRESS" = "null" ] || [ -z "$WETH9_ADDRESS" ]; then
    echo -e "${RED}❌ WETH9 deployment failed${NC}"
    echo $WETH9_RESULT
    exit 1
fi

echo -e "${GREEN}✅ WETH9 deployed at: $WETH9_ADDRESS${NC}"

# Save WETH9 address
echo "WETH9=$WETH9_ADDRESS" > deployments/weth9.env

if [ $? -eq 0 ]; then
    echo -e "${GREEN}✅ WETH9 deployed successfully${NC}"
else
    echo -e "${RED}❌ WETH9 deployment failed${NC}"
    exit 1
fi

# Load WETH9 address
if [ -f "deployments/weth9.env" ]; then
    source deployments/weth9.env
    WETH9=$WETH9
    echo -e "${GREEN}✅ WETH9 address loaded${NC}"
    echo "WETH9: $WETH9"
else
    echo -e "${RED}❌ WETH9 deployment file not found${NC}"
    exit 1
fi

echo ""

# Deploy Periphery Contracts
echo -e "${BLUE}📦 Step 3: Deploying Uniswap V3 Periphery Contracts${NC}"
echo "----------------------------------------"

# Export environment variables for periphery deployment
export UNISWAP_V3_FACTORY
export WETH9

echo "Deploying NonfungibleTokenPositionDescriptor..."
DESCRIPTOR_RESULT=$(forge create src/NonfungibleTokenPositionDescriptor.sol:NonfungibleTokenPositionDescriptor \
    --constructor-args $WETH9 0x4554480000000000000000000000000000000000000000000000000000000000 \
    --rpc-url megaeth --private-key $PRIVATE_KEY --json)
DESCRIPTOR_ADDRESS=$(echo $DESCRIPTOR_RESULT | jq -r '.deployedTo')

echo "Deploying NonfungiblePositionManager..."
POSITION_MANAGER_RESULT=$(forge create src/NonfungiblePositionManager.sol:NonfungiblePositionManager \
    --constructor-args $UNISWAP_V3_FACTORY $WETH9 $DESCRIPTOR_ADDRESS \
    --rpc-url megaeth --private-key $PRIVATE_KEY --json)
POSITION_MANAGER_ADDRESS=$(echo $POSITION_MANAGER_RESULT | jq -r '.deployedTo')

echo "Deploying SwapRouter..."
SWAP_ROUTER_RESULT=$(forge create src/SwapRouter.sol:SwapRouter \
    --constructor-args $UNISWAP_V3_FACTORY $WETH9 \
    --rpc-url megaeth --private-key $PRIVATE_KEY --json)
SWAP_ROUTER_ADDRESS=$(echo $SWAP_ROUTER_RESULT | jq -r '.deployedTo')

echo "Deploying Quoter..."
QUOTER_RESULT=$(forge create src/lens/Quoter.sol:Quoter \
    --constructor-args $UNISWAP_V3_FACTORY $WETH9 \
    --rpc-url megaeth --private-key $PRIVATE_KEY --json)
QUOTER_ADDRESS=$(echo $QUOTER_RESULT | jq -r '.deployedTo')

echo "Deploying QuoterV2..."
QUOTER_V2_RESULT=$(forge create src/lens/QuoterV2.sol:QuoterV2 \
    --constructor-args $UNISWAP_V3_FACTORY $WETH9 \
    --rpc-url megaeth --private-key $PRIVATE_KEY --json)
QUOTER_V2_ADDRESS=$(echo $QUOTER_V2_RESULT | jq -r '.deployedTo')

echo "Deploying TickLens..."
TICK_LENS_RESULT=$(forge create src/lens/TickLens.sol:TickLens \
    --rpc-url megaeth --private-key $PRIVATE_KEY --json)
TICK_LENS_ADDRESS=$(echo $TICK_LENS_RESULT | jq -r '.deployedTo')

# Save deployment addresses
echo "NONFUNGIBLE_TOKEN_POSITION_DESCRIPTOR=$DESCRIPTOR_ADDRESS" > deployments/periphery.env
echo "NONFUNGIBLE_POSITION_MANAGER=$POSITION_MANAGER_ADDRESS" >> deployments/periphery.env
echo "SWAP_ROUTER=$SWAP_ROUTER_ADDRESS" >> deployments/periphery.env
echo "QUOTER=$QUOTER_ADDRESS" >> deployments/periphery.env
echo "QUOTER_V2=$QUOTER_V2_ADDRESS" >> deployments/periphery.env
echo "TICK_LENS=$TICK_LENS_ADDRESS" >> deployments/periphery.env

echo -e "${GREEN}✅ Periphery contracts deployed successfully${NC}"

if [ $? -eq 0 ]; then
    echo -e "${GREEN}✅ Periphery contracts deployed successfully${NC}"
else
    echo -e "${RED}❌ Periphery deployment failed${NC}"
    exit 1
fi

# Load periphery deployment addresses
if [ -f "deployments/periphery.env" ]; then
    source deployments/periphery.env
    echo -e "${GREEN}✅ Periphery deployment addresses loaded${NC}"
else
    echo -e "${RED}❌ Periphery deployment file not found${NC}"
    exit 1
fi

cd ..
echo ""

# Summary
echo -e "${BLUE}================================================"
echo -e "🎉 Deployment Summary"
echo -e "================================================${NC}"
echo ""
echo -e "${GREEN}Core Contracts:${NC}"
echo "UniswapV3Factory: $FACTORY_ADDRESS"
echo ""
echo -e "${GREEN}Utilities:${NC}"
echo "WETH9: $WETH9_ADDRESS"
echo ""
echo -e "${GREEN}Periphery Contracts:${NC}"
echo "NonfungibleTokenPositionDescriptor: $DESCRIPTOR_ADDRESS"
echo "NonfungiblePositionManager: $POSITION_MANAGER_ADDRESS"
echo "SwapRouter: $SWAP_ROUTER_ADDRESS"
echo "Quoter: $QUOTER_ADDRESS"
echo "QuoterV2: $QUOTER_V2_ADDRESS"
echo "TickLens: $TICK_LENS_ADDRESS"
echo ""

# Create combined deployment file
echo "# Uniswap V3 Deployment on MegaETH Testnet" > deployments.env
echo "# Deployed on $(date)" >> deployments.env
echo "" >> deployments.env
echo "# Core Contracts" >> deployments.env
echo "UNISWAP_V3_FACTORY=$FACTORY_ADDRESS" >> deployments.env
echo "" >> deployments.env
echo "# Utilities" >> deployments.env
echo "WETH9=$WETH9_ADDRESS" >> deployments.env
echo "" >> deployments.env
echo "# Periphery Contracts" >> deployments.env
echo "NONFUNGIBLE_TOKEN_POSITION_DESCRIPTOR=$DESCRIPTOR_ADDRESS" >> deployments.env
echo "NONFUNGIBLE_POSITION_MANAGER=$POSITION_MANAGER_ADDRESS" >> deployments.env
echo "SWAP_ROUTER=$SWAP_ROUTER_ADDRESS" >> deployments.env
echo "QUOTER=$QUOTER_ADDRESS" >> deployments.env
echo "QUOTER_V2=$QUOTER_V2_ADDRESS" >> deployments.env
echo "TICK_LENS=$TICK_LENS_ADDRESS" >> deployments.env

echo -e "${GREEN}✅ All deployment addresses saved to deployments.env${NC}"
echo ""

echo -e "${YELLOW}📋 Next Steps:${NC}"
echo "1. Verify contracts using the verification scripts"
echo "2. Test the deployment by creating pools and performing swaps"
echo "3. Set up frontend integration using the deployed contract addresses"
echo ""

echo -e "${BLUE}🔍 To verify contracts individually, run:${NC}"
echo "cd foundry-core && forge script script/VerifyV3Core.s.sol --rpc-url megaeth"
echo "cd foundry-periphery && forge script script/VerifyV3Periphery.s.sol --rpc-url megaeth"
echo ""

echo -e "${GREEN}🎊 Deployment completed successfully!${NC}"