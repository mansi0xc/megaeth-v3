# Uniswap V3 Deployment on MegaETH Testnet

This repository contains all the necessary scripts and configurations to deploy Uniswap V3 core and periphery contracts on the MegaETH testnet using Foundry.

## 📁 Repository Structure

```
megaeth-v3/
├── foundry-core/          # Core contracts (Factory, Pool, etc.)
├── foundry-periphery/     # Periphery contracts (Router, Position Manager, etc.)
├── v3-core/              # Original Uniswap V3 core repository
├── v3-periphery/         # Original Uniswap V3 periphery repository
├── deploy.sh             # Master deployment script
├── verify.sh             # Contract verification script
└── README.md             # This file
```

## 🚀 Quick Start

### Prerequisites

1. **Install Foundry**
   ```bash
   curl -L https://foundry.paradigm.xyz | bash
   foundryup
   ```

2. **Set Environment Variables**
   ```bash
   export PRIVATE_KEY=0x...  # Your private key
   export MEGAETH_API_KEY=... # Optional: For contract verification
   ```

3. **Get MegaETH Testnet ETH**
   - Visit the MegaETH testnet faucet
   - Ensure your wallet has sufficient ETH for deployment

### One-Click Deployment

Run the master deployment script:

```bash
chmod +x deploy.sh verify.sh
./deploy.sh
```

This will:
1. Deploy all core contracts (UniswapV3Factory)
2. Deploy WETH9 contract
3. Deploy all periphery contracts
4. Save all deployment addresses to `deployments.env`

### Contract Verification

After deployment, verify all contracts:

```bash
./verify.sh
```

## 📋 Manual Deployment Steps

If you prefer to deploy step by step:

### Step 1: Deploy Core Contracts

```bash
cd foundry-core
forge build
forge script script/DeployV3Core.s.sol:DeployV3Core --rpc-url megaeth --broadcast --verify
```

### Step 2: Deploy WETH9

```bash
cd foundry-periphery
forge build
forge script script/DeployWETH9.s.sol:DeployWETH9 --rpc-url megaeth --broadcast --verify
```

### Step 3: Deploy Periphery Contracts

```bash
# Set environment variables from previous deployments
export UNISWAP_V3_FACTORY=0x...
export WETH9=0x...

forge script script/DeployV3Periphery.s.sol:DeployV3Periphery --rpc-url megaeth --broadcast --verify
```

## 📝 Deployed Contracts

After successful deployment, you'll have:

### Core Contracts
- **UniswapV3Factory**: The main factory contract for creating pools

### Utility Contracts
- **WETH9**: Wrapped Ether contract

### Periphery Contracts
- **NonfungiblePositionManager**: Manages liquidity positions as NFTs
- **SwapRouter**: Handles token swaps
- **NonfungibleTokenPositionDescriptor**: Generates NFT metadata
- **V3Migrator**: Migrates liquidity from V2 to V3
- **Quoter**: Provides swap quotes
- **QuoterV2**: Enhanced quoter with additional features
- **TickLens**: Reads tick information
- **UniswapInterfaceMulticall**: Multicall functionality

## 🔧 Configuration

### Network Configuration

The foundry.toml files are configured for MegaETH testnet:
- **Chain ID**: 570909
- **RPC URL**: https://megatestnet-rpc.alt.technology
- **Explorer**: https://explorer-testnet.megaeth.systems

### Compiler Settings

- **Solidity Version**: 0.7.6
- **Optimizer**: Enabled
- **Optimizer Runs**: 
  - Core: 1,000,000 (for gas efficiency)
  - Periphery: 800 (balancing size and gas)

## 🧪 Testing

Test your deployment:

```bash
# Test core contracts
cd foundry-core
forge test

# Test periphery contracts
cd foundry-periphery
forge test
```

## 🔍 Contract Verification

Individual verification commands are available in the verification scripts:

```bash
# Core verification
cd foundry-core
forge script script/VerifyV3Core.s.sol --rpc-url megaeth

# Periphery verification  
cd foundry-periphery
forge script script/VerifyV3Periphery.s.sol --rpc-url megaeth
```

## 📊 Gas Optimization

The contracts are compiled with optimizations:
- Core contracts: 1M runs (prioritizing runtime gas efficiency)
- Periphery contracts: 800 runs (balancing deployment and runtime costs)

## 🔗 Useful Links

- **MegaETH Testnet Explorer**: https://explorer-testnet.megaeth.systems
- **MegaETH Documentation**: https://docs.megaeth.systems
- **Uniswap V3 Documentation**: https://docs.uniswap.org/protocol/introduction

## 🆘 Troubleshooting

### Common Issues

1. **Insufficient Funds**
   ```
   Error: Insufficient funds
   ```
   Solution: Get more ETH from the MegaETH testnet faucet

2. **Private Key Issues**
   ```
   Error: PRIVATE_KEY environment variable not set
   ```
   Solution: Export your private key as shown in prerequisites

3. **Compilation Errors**
   ```
   Error: Compiler error
   ```
   Solution: Ensure you're using the correct Solidity version (0.7.6)

4. **Verification Failures**
   - Check if the contract is already verified
   - Ensure constructor arguments are correctly encoded
   - Wait a few minutes and try again

### Getting Help

If you encounter issues:
1. Check the deployment logs for error messages
2. Verify your environment variables are set correctly
3. Ensure you have sufficient testnet ETH
4. Check the MegaETH testnet status

## 🤝 Contributing

To contribute to this deployment setup:
1. Fork the repository
2. Create a feature branch
3. Submit a pull request

## 📄 License

This project inherits the licenses from the original Uniswap V3 repositories:
- Core: BUSL-1.1
- Periphery: GPL-2.0-or-later

---

**Happy Deploying! 🦄**