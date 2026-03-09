# TICKET-016: Hook Invocation Infrastructure

**Phase:** 6 — Hooks & Security
**Status:** TODO
**Dependencies:** TICKET-009

## Description
Add hook invocation infrastructure to `AkiraAccount`. Before any execution, the account calls `preCheck` on all installed Type 4 hooks with the execution context. After execution, it calls `postCheck`. Hooks can revert to block transactions that violate security policies.

## Acceptance Criteria
- [ ] `AkiraAccount.execute` and `executeBatch` invoke `preCheck(msg.sender, value, callData)` on installed hooks before execution
- [ ] After execution, `postCheck(preCheckReturnData)` is called
- [ ] If no hooks are installed, execution proceeds normally (no overhead beyond a storage read)
- [ ] Hook context includes: caller, target, value, calldata
- [ ] Unit test: mock hook's `preCheck` is called with correct params
- [ ] Unit test: mock hook's `postCheck` is called after execution
- [ ] Unit test: hook that reverts in `preCheck` blocks execution
- [ ] All existing tests still pass

## Files to Create/Modify
- `src/AkiraAccount.sol` (modify execute/executeBatch)
- `test/HookInfra.t.sol`
- `test/mocks/MockHook.sol`

## Verification
```bash
forge test --match-contract HookInfraTest -vvv
forge test --match-contract AkiraAccountTest -vvv
```
