# TICKET-012: WebAuthnValidator Module (Type 1)

**Phase:** 4 — Passkey Auth
**Status:** TODO
**Dependencies:** TICKET-011, TICKET-010

## Description
Implement `WebAuthnValidator.sol` as an ERC-7579 Type 1 Validator module that verifies WebAuthn/Passkey signatures using the P256Verifier library. The module stores the user's public key (x, y coordinates) and validates UserOperations signed with a passkey.

## Acceptance Criteria
- [ ] `WebAuthnValidator` implements `IValidator`
- [ ] `onInstall(bytes calldata data)` stores the P-256 public key (x, y) for the account
- [ ] `onUninstall(bytes calldata)` clears the public key
- [ ] `validateUserOp` decodes WebAuthn assertion data (authenticatorData, clientDataJSON, r, s) from the UserOp signature
- [ ] Reconstructs the signed challenge from `userOpHash`, `authenticatorData`, and `clientDataJSON`
- [ ] Calls `P256Verifier.verify` with the reconstructed hash and signature
- [ ] Unit test: valid passkey signature validates successfully
- [ ] Unit test: invalid passkey signature returns validation failure
- [ ] Unit test: uninstalled module rejects all signatures

## Files to Create/Modify
- `src/modules/WebAuthnValidator.sol`
- `test/modules/WebAuthnValidator.t.sol`

## Verification
```bash
forge test --match-contract WebAuthnValidatorTest -vvv
```
