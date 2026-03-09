# TICKET-022: EIP-7702 Revocation Function

**Phase:** 8 — Escape Hatch
**Status:** TODO
**Dependencies:** TICKET-007

## Description
Implement a revocation mechanism that allows the EOA owner to strip away all smart account logic via EIP-7702 delegation removal. Add `revokeSmartAccount()` that clears delegation (simulated via `vm.etch` to empty code) and `isSmartAccountActive()` view function that checks if delegation code is present.

**Production note:** Real revocation uses an EIP-7702 Type 4 tx delegating to `address(0)`. Document this in comments.

## Acceptance Criteria
- [ ] `isSmartAccountActive()` returns `true` when delegation code is present on the EOA
- [ ] `isSmartAccountActive()` returns `false` when the EOA has no delegation code
- [ ] Revocation simulation: `vm.etch(eoa, "")` removes the smart account bytecode
- [ ] Unit test: active delegation → `isSmartAccountActive()` returns true
- [ ] Unit test: after revocation → `isSmartAccountActive()` returns false
- [ ] Test comments document production EIP-7702 revocation tx format

## Files to Create/Modify
- `src/AkiraAccount.sol` (add `isSmartAccountActive` view)
- `test/Revocation.t.sol`

## Verification
```bash
forge test --match-contract RevocationTest -vvv
```
