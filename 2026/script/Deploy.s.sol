// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import "../src/ManagedVault.sol";
import "forge-std/Script.sol";

contract Deploy is Script {
    function run() external {
        address actor = msg.sender;
        vm.startBroadcast(actor);
        DemoAsset coin = new DemoAsset();
        ManagedVault vault = new ManagedVault(coin);
        coin.faucet(actor, 200 ether);
        coin.approve(address(vault), type(uint256).max);
        vm.stopBroadcast();
    }
}

contract LocalDemo is Script {
    function run() external {
        address actor = msg.sender;
        vm.startBroadcast(actor);
        DemoAsset coin = new DemoAsset();
        ManagedVault vault = new ManagedVault(coin);
        coin.faucet(actor, 200 ether);
        coin.approve(address(vault), type(uint256).max);
        vault.deposit(100 ether, actor);
        vault.allocate(90 ether);
        vault.harvest(10 ether);
        vault.withdraw(50 ether, actor, actor);
        vm.stopBroadcast();
    }
}
