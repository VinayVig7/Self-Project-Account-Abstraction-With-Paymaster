// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Script,console2} from "forge-std/Script.sol";

contract HelperConfig is Script {
    error HelperConfig__InvalidChainId();

    struct NetworkConfig {
        address entryPoint;
        address vinayToken;
        address account;
    }

    uint256 constant ARBITRUM_SEPOLIA_CHAIN_ID = 421614;
    address constant BURNER_WALLET = 0xA17551985a9d16c7FfaC10F0D199833a78c33E58;

    mapping(uint256 chainId => NetworkConfig) public networkConfigs;

    constructor() {
        networkConfigs[ARBITRUM_SEPOLIA_CHAIN_ID] = getArbitrumSepoliaConfig();
    }

    function getConfig() public view returns (NetworkConfig memory) {
        return getConfigByChainId(block.chainid);
    }

    function getConfigByChainId(
        uint256 chainId
    ) public view returns (NetworkConfig memory) {
        if (networkConfigs[chainId].account != address(0)) {
            return networkConfigs[chainId];
        } else {
            revert HelperConfig__InvalidChainId();
        }
    }

    function getArbitrumSepoliaConfig()
        public
        pure
        returns (NetworkConfig memory)
    {
        return
            NetworkConfig({
                entryPoint: 0x5FF137D4b0FDCD49DcA30c7CF57E578a026d2789,
                vinayToken: 0x0cB363CcF15e70c224B1Fe809be4DcAe56C7f59C, // This is listed on arb seploia
                account: BURNER_WALLET
            });
    }
}
