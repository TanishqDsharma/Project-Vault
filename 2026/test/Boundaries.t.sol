// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import "../src/ManagedVault.sol";
import "forge-std/Test.sol";

contract Boundaries is Test {
    address actor = address(0xA11CE);
    DemoAsset coin;
    ManagedVault vault;

    function setUp() public {
        vm.deal(actor, 100 ether);
        vm.startPrank(actor);
        coin = new DemoAsset();
        vault = new ManagedVault(coin);
        coin.faucet(actor, 200 ether);
        coin.approve(address(vault), type(uint256).max);
        vm.stopPrank();
    }

    function testDonationAndExit() public {
        vm.startPrank(actor);
        vm.expectRevert();
        vault.harvest(1);
        vault.deposit(10 ether, actor);
        vault.harvest(1 ether);
        uint256 n = vault.balanceOf(actor);
        uint256 payout = vault.redeem(n, actor, actor);
        assertGt(payout, 10 ether);
    }
}
