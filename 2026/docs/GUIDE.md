# Local walkthrough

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

## Interface notes

@notice An ERC-4626 vault keeps idle assets and a dedicated strategy balance. The manager allocates capital. Withdrawals recall any shortfall atomically. A 1% fee applies to funded harvests only.
@notice Local demonstration asset. Anyone can mint, so never use it as live collateral.
contract DemoAsset is ERC20 {
@notice Create test balances in base units.

- function faucet(address to, uint256 n) external {
contract Reserve {
@notice Return liquid assets to the creating vault.

- function recall(IERC20 token, uint256 n) external {
@notice A fully liquid custody strategy for studying ERC-4626 rounding.
contract ManagedVault is ERC4626, Ownable {
@notice Count strategy and idle assets exactly once.

- function totalAssets() public view override returns (uint256) {
@notice Move idle underlying to the dedicated reserve.

- function allocate(uint256 n) external onlyOwner {
@notice Donate realized yield. Send one percent to the manager and retain the rest for shareholders.

- function harvest(uint256 n) external {

- function _withdraw(address caller, address receiver, address holder, uint256 assets, uint256 shares)

## Reproduce measurements

Run forge snapshot to refresh .gas-snapshot. Compare numbers only with the same compiler, optimizer and test inputs. Use forge test -vvvv for per-call event and balance traces.
