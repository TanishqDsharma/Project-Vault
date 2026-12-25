// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import "@openzeppelin/contracts/token/ERC20/extensions/ERC4626.sol";
import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";
/// @notice An ERC-4626 vault keeps idle assets and a dedicated strategy balance. The manager allocates capital. Withdrawals recall any shortfall atomically. A 1% fee applies to funded harvests only.
/// @notice Local demonstration asset. Anyone can mint, so never use it as live collateral.

contract DemoAsset is ERC20 {
    constructor() ERC20("Demo", "DEMO") {}
    /// @notice Create test balances in base units.

    function faucet(address to, uint256 n) external {
        _mint(to, n);
    }
}

contract Reserve {
    using SafeERC20 for IERC20;

    address immutable vault = msg.sender;
    /// @notice Return liquid assets to the creating vault.

    function recall(IERC20 token, uint256 n) external {
        require(msg.sender == vault);
        token.safeTransfer(vault, n);
    }
}
/// @notice A fully liquid custody strategy for studying ERC-4626 rounding.

contract ManagedVault is ERC4626, Ownable {
    using SafeERC20 for IERC20;

    Reserve public immutable strategy = new Reserve();

    event Harvest(uint256 gross, uint256 fee);

    constructor(IERC20 underlying) ERC20("Managed", "mUSD") ERC4626(underlying) Ownable(msg.sender) {}
    /// @notice Count strategy and idle assets exactly once.

    function totalAssets() public view override returns (uint256) {
        return IERC20(asset()).balanceOf(address(this)) + IERC20(asset()).balanceOf(address(strategy));
    }
    /// @notice Move idle underlying to the dedicated reserve.

    function allocate(uint256 n) external onlyOwner {
        IERC20(asset()).safeTransfer(address(strategy), n);
    }
    /// @notice Donate realized yield. Send one percent to the manager and retain the rest for shareholders.

    function harvest(uint256 n) external {
        require(totalSupply() != 0 && owner() != address(0));
        IERC20 t = IERC20(asset());
        t.safeTransferFrom(msg.sender, address(this), n);
        t.safeTransfer(owner(), n / 100);
        emit Harvest(n, n / 100);
    }

    function _withdraw(address caller, address receiver, address holder, uint256 assets, uint256 shares)
        internal
        override
    {
        IERC20 t = IERC20(asset());
        uint256 idle = t.balanceOf(address(this));
        if (assets > idle) strategy.recall(t, assets - idle);
        super._withdraw(caller, receiver, holder, assets, shares);
    }
}
