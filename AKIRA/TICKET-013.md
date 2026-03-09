# TICKET-013: Passkey-Signed UserOp E2E Test

**Phase:** 4 — Passkey Auth
**Status:** TODO
**Dependencies:** TICKET-012

## Description
End-to-end integration test proving that a Passkey-signed UserOperation flows through the full ERC-4337 stack: the WebAuthnValidator installed on AkiraAccount validates the passkey signature, and `EntryPoint.handleOps` executes the operation successfully.

## Acceptance Criteria
- [ ] Test deploys AkiraAccount, installs WebAuthnValidator with a test P-256 keypair
- [ ] Test constructs a UserOp (e.g., ETH transfer) and signs it with mock passkey data
- [ ] `entryPoint.handleOps` succeeds with the passkey-signed UserOp
- [ ] Recipient receives the transferred ETH
- [ ] Test also verifies that an ECDSA-signed UserOp (without ECDSA validator installed) fails
- [ ] The account now has multi-auth capability when both validators are installed

## Files to Create/Modify
- `test/integration/Phase4E2E.t.sol`

## Verification
```bash
forge test --match-test test_e2e_passkeySignedUserOp -vvv
```
