# Share pricing

ERC-4626 conversion relies on the inherited virtual asset and share terms. Use previewDeposit and previewWithdraw for rounding-aware estimates. An allocation shifts liquidity into the strategy without increasing totalAssets.

Only funded harvests charge the one-percent manager fee. Direct transfers change the exchange rate without invoking harvest. When a withdrawal exceeds idle liquidity the strategy returns only the shortfall. This model has no external yield source or strategy losses.

## Local walkthrough

Deploy.run initializes the contracts. LocalDemo.run also performs the interactions below. The broadcast sender owns the initial balances and roles. Amounts use base units unless scaled by ether.

~~~solidity

        DemoAsset coin = new DemoAsset();
        ManagedVault vault = new ManagedVault(coin);
        coin.faucet(actor, 200 ether);
        coin.approve(address(vault), type(uint256).max);
        vault.deposit(100 ether, actor);
        vault.allocate(90 ether);
        vault.harvest(10 ether);
        vault.withdraw(50 ether, actor, actor);

~~~

## Contract reference

### `faucet`

Create test balances in base units.

~~~solidity
function faucet(address to, uint256 n) external
~~~

### `recall`

Return liquid assets to the creating vault.

~~~solidity
function recall(IERC20 token, uint256 n) external
~~~

### `totalAssets`

Count strategy and idle assets exactly once.

~~~solidity
function totalAssets() public view override returns (uint256)
~~~

### `allocate`

Move idle underlying to the dedicated reserve.

~~~solidity
function allocate(uint256 n) external onlyOwner
~~~

### `harvest`

Donate realized yield. Send one percent to the manager and retain the rest for shareholders.

~~~solidity
function harvest(uint256 n) external
~~~

## Reproduce verification

Use `forge test --match-contract Boundaries -vvvv` for edge cases and `forge test --match-contract Suite` for the complete workflow, fuzz cases and invariants. Run `forge coverage` and inspect the row for `src/ManagedVault.sol`. The combined total also includes dependency code. A passing invariant only checks the property written in the test over the generated calls.

Local verification used Forge 1.3.5 and Solidity 0.8.30 with the Cancun EVM and 200 optimizer runs. The configuration targets Solidity 0.8.39. Regenerate gas measurements with `forge snapshot` when changing the compiler.

## Continuous integration configuration

The following workflow is provided for review. It is inactive until installed at `.github/workflows/portfolio.yml` in the repository root.

~~~yaml
name: Portfolio checks
on: [push, pull_request]
permissions:
  contents: read
jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
        with:
          submodules: false
      - uses: foundry-rs/foundry-toolchain@v1
        with:
          version: v1.11.0
      - run: |
          if [ -d 2026 ]; then cd 2026; fi
          make deps check demo
          forge test --gas-report
          forge coverage
~~~
