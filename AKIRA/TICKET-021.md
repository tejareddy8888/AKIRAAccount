# TICKET-021: Social Recovery E2E Test

**Phase:** 7 — Social Recovery
**Status:** TODO
**Dependencies:** TICKET-020, TICKET-012

## Description
Full integration test for the social recovery flow: simulate losing a key, have 2/3 guardians approve recovery, wait through the timelock, execute recovery to swap the validator, then verify the old key fails and the new key works.

## Acceptance Criteria
- [ ] Setup: AkiraAccount with ECDSAValidator (or WebAuthnValidator) as primary, RecoveryModule installed with 3 guardians (threshold 2)
- [ ] "Lose" the key: demonstrate the original key still works (baseline)
- [ ] 2 of 3 guardians sign EIP-712 recovery approvals for a new validator/key
- [ ] `initiateRecovery` succeeds with 2 valid guardian signatures
- [ ] `executeRecovery` before timelock expires → reverts
- [ ] `vm.warp` past timelock → `executeRecovery` succeeds
- [ ] UserOp signed with OLD key → reverts (old validator uninstalled)
- [ ] UserOp signed with NEW key → succeeds (new validator installed)
- [ ] Account state is consistent: new validator is installed, old is not

## Files to Create/Modify
- `test/integration/Phase7E2E.t.sol`

## Verification
```bash
forge test --match-test test_e2e_socialRecovery -vvv
```
