# TICKET-026: Executor Module Infrastructure (Type 2)

**Phase:** 3 — Modular Architecture
**Status:** TODO
**Dependencies:** TICKET-009

## Description
Add `executeFromExecutor` support to `AkiraAccount`, allowing installed Type 2 Executor modules to trigger calls on behalf of the account. This is critical for the RecoveryModule (Phase 7) which needs to force-swap validators without the owner's current key.

## Acceptance Criteria
- [ ] `AkiraAccount.executeFromExecutor(address dest, uint256 value, bytes calldata data)` callable only by installed executors
- [ ] Returns the call's return data
- [ ] Reverts if caller is not an installed Type 2 module
- [ ] Supports single call execution (batch can be added later if needed)
- [ ] Hooks (if installed) are invoked around executor-triggered calls
- [ ] Unit test: installed executor can call `executeFromExecutor` successfully
- [ ] Unit test: non-installed address calling `executeFromExecutor` reverts
- [ ] Unit test: executor can trigger `installModule`/`uninstallModule` on the account (self-call pattern)

## Files to Create/Modify
- `src/AkiraAccount.sol` (add `executeFromExecutor`)
- `test/ExecutorInfra.t.sol`
- `test/mocks/MockExecutor.sol`

## Verification
```bash
forge test --match-contract ExecutorInfraTest -vvv
```
