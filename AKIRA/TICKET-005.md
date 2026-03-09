# TICKET-005: Refactor AkiraAccount as Singleton Implementation

**Phase:** 2 — User Sovereignty (EIP-7702)
**Status:** TODO
**Dependencies:** TICKET-004

## Description
Refactor `AkiraAccount` to work as a singleton implementation contract suitable for EIP-7702 delegation. Add an `initialize(address owner)` function (replacing constructor-based owner setting) so that when an EOA delegates to this implementation, it can initialize its own storage. Include reentrancy protection and ensure the implementation itself cannot be initialized.

## Acceptance Criteria
- [ ] `initialize(address owner)` sets the owner in the caller's storage context
- [ ] Initialization can only happen once (uses initializer guard / `initialized` flag)
- [ ] The singleton implementation contract is locked against direct initialization (constructor calls `_disableInitializers` or equivalent)
- [ ] All existing Phase 1 tests still pass after refactor
- [ ] New unit test: calling `initialize` twice reverts
- [ ] New unit test: implementation contract itself cannot be initialized

## Files to Create/Modify
- `src/AkiraAccount.sol` (modify)
- `src/AkiraAccountFactory.sol` (modify to use proxy pattern if needed)
- `test/AkiraAccount.t.sol` (update)

## Verification
```bash
forge test --match-contract AkiraAccountTest -vvv
forge test --match-test test_e2e_ethTransferViaUserOp -vvv
```
