# TICKET-010: ECDSA Validator Module (Type 1)

**Phase:** 3 — Modular Architecture
**Status:** TODO
**Dependencies:** TICKET-009

## Description
Extract the ECDSA signature validation from the monolithic `AkiraAccount` into a standalone ERC-7579 Type 1 Validator module. The account's `validateUserOp` should now delegate to the installed validator. This proves the modular architecture works end-to-end.

## Acceptance Criteria
- [ ] `src/modules/ECDSAValidator.sol` implements `IValidator`
- [ ] `onInstall(bytes calldata data)` stores the owner address (decoded from `data`)
- [ ] `onUninstall(bytes calldata)` clears the owner
- [ ] `validateUserOp(PackedUserOperation, bytes32 userOpHash)` recovers signer via ECDSA and compares to stored owner
- [ ] `isValidSignatureWithSender(address, bytes32, bytes calldata)` implements ERC-1271 style validation
- [ ] `AkiraAccount.validateUserOp` routes to the installed validator module
- [ ] Integration test: install ECDSA validator → send UserOp → succeeds
- [ ] Integration test: uninstall ECDSA validator → send same UserOp → reverts

## Files to Create/Modify
- `src/modules/ECDSAValidator.sol`
- `src/AkiraAccount.sol` (modify `validateUserOp` to delegate)
- `test/modules/ECDSAValidator.t.sol`

## Verification
```bash
forge test --match-contract ECDSAValidatorTest -vvv
```
