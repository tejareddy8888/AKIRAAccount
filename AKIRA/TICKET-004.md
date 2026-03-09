# TICKET-004: E2E Integration Test — UserOp → handleOps → ETH Transfer

**Phase:** 1 — Core Foundation
**Status:** TODO
**Dependencies:** TICKET-003, TICKET-024, TICKET-025

## Description
Write a full end-to-end integration test that exercises the complete ERC-4337 flow: construct a UserOperation that transfers ETH to a recipient, sign it with the owner's key, submit it to `EntryPoint.handleOps()`, and verify the recipient's balance increased. This validates the entire Phase 1 stack.

## Acceptance Criteria
- [ ] Test uses `TestBase` (TICKET-025) for shared setup and `UserOpHelper` (TICKET-024) for UserOp construction
- [ ] Account is deployed via factory with prefunded ETH (via `deal` or EntryPoint deposit)
- [ ] UserOp calls `execute(recipient, 0.01 ether, "")` on the account
- [ ] UserOp is signed with the owner's private key using `UserOpHelper.signUserOp`
- [ ] `entryPoint.handleOps([userOp], beneficiary)` succeeds
- [ ] Recipient's ETH balance increases by exactly 0.01 ether
- [ ] Test validates no unexpected reverts in the execution trace

## Files to Create/Modify
- `test/integration/Phase1E2E.t.sol`

## Verification
```bash
forge test --match-test test_e2e_ethTransferViaUserOp -vvv
```
