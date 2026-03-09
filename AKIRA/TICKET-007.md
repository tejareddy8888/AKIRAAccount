# TICKET-007: EOA Sovereignty Test

**Phase:** 2 — User Sovereignty (EIP-7702)
**Status:** TODO
**Dependencies:** TICKET-006

## Description
Prove that an EOA retains full sovereignty while EIP-7702 delegation is active. The EOA must be able to send a standard legacy transaction (bypassing the EntryPoint and smart account logic entirely) even while its code is delegated. This is the core guarantee of user sovereignty in the AKIRA architecture.

## Acceptance Criteria
- [ ] Test sets up EIP-7702 delegation on an EOA (via `vm.etch` simulation)
- [ ] Test sends a UserOp through EntryPoint using the delegated account — succeeds
- [ ] Test sends a legacy `vm.prank(eoa)` direct ETH transfer — succeeds
- [ ] Both the smart wallet path and the legacy EOA path work simultaneously
- [ ] Test verifies recipient balances for both paths

## Files to Create/Modify
- `test/integration/Phase2E2E.t.sol` (add test)

## Verification
```bash
forge test --match-test test_eoaSovereignty_legacyTxWhileDelegated -vvv
```
