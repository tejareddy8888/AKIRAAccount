# TICKET-023: Escape Hatch E2E Test

**Phase:** 8 — Escape Hatch
**Status:** TODO
**Dependencies:** TICKET-022

## Description
End-to-end integration test for the ultimate escape hatch: the user revokes EIP-7702 delegation, proving that smart account UserOps fail but legacy EOA transactions succeed. This is the final sovereignty guarantee.

## Acceptance Criteria
- [ ] Setup: EOA with active EIP-7702 delegation, working UserOp flow confirmed
- [ ] Step 1: Send a UserOp through EntryPoint → succeeds (baseline)
- [ ] Step 2: Revoke delegation (simulate removing bytecode from EOA)
- [ ] Step 3: Send same UserOp through EntryPoint → reverts (no smart account logic)
- [ ] Step 4: Send a legacy ETH transfer via `vm.prank(eoa)` → succeeds
- [ ] User has fully exited the smart account system while retaining EOA control
- [ ] `isSmartAccountActive()` reflects the correct state at each step

## Files to Create/Modify
- `test/integration/Phase8E2E.t.sol`

## Verification
```bash
forge test --match-test test_e2e_escapeHatch -vvv
```
