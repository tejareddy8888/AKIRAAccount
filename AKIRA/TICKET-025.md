# TICKET-025: TestBase Abstract Contract

**Phase:** Cross-cutting
**Status:** TODO
**Dependencies:** TICKET-001

## Description
Implement `TestBase.sol` — an abstract Foundry test contract that all integration tests inherit from. It provides shared setup: deploying the EntryPoint, creating test accounts with known private keys, deploying a mock ERC-20 token, and funding accounts.

## Acceptance Criteria
- [ ] `TestBase` inherits from `forge-std/Test.sol`
- [ ] `setUp()` deploys the canonical EntryPoint (v0.7)
- [ ] Creates at least 3 test accounts with known private keys (owner, guardian1, guardian2, guardian3)
- [ ] Deploys a `MockERC20` with mint capability for testing token transfers
- [ ] Provides helper: `fundAccount(address account, uint256 amount)` for ETH + EntryPoint deposit
- [ ] Provides `beneficiary` address for `handleOps` fee collection
- [ ] Unit test: TestBase setUp runs without errors, all addresses are non-zero

## Files to Create/Modify
- `test/helpers/TestBase.sol`
- `test/mocks/MockERC20.sol`
- `test/helpers/TestBase.t.sol`

## Verification
```bash
forge test --match-contract TestBaseTest -vvv
```
