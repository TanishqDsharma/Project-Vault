// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import "../src/ManagedVault.sol";
import "forge-std/Test.sol";

contract Suite is Test {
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

    function testWorkflow() public {
        vm.startPrank(actor);
        vault.deposit(100 ether, actor);
        vault.allocate(90 ether);
        vault.harvest(10 ether);
        vault.withdraw(50 ether, actor, actor);
        assertEq(vault.totalAssets(), 59.9 ether);
        assertGt(vault.convertToAssets(1 ether), 1 ether);
        vm.expectRevert();
        vault.withdraw(100 ether, actor, actor);
        vm.stopPrank();
    }

    function testFuzzRoundtrip(uint64 n) public {
        vm.startPrank(actor);
        uint256 amount = uint256(n) + 1;
        uint256 shares = vault.deposit(amount, actor);
        vault.allocate(amount);
        assertEq(vault.redeem(shares, actor, actor), amount);
    }

    function invariantAccounting() public view {
        assertTrue(vault.convertToAssets(vault.totalSupply()) <= vault.totalAssets());
    }
}
