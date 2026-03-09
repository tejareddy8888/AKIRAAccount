# TICKET-014: AkiraPaymaster (VerifyingPaymaster)

**Phase:** 5 — Gas Sponsorship
**Status:** TODO
**Dependencies:** TICKET-004

## Description
Implement `AkiraPaymaster.sol` — a VerifyingPaymaster that sponsors gas for approved UserOperations. The paymaster uses an off-chain signer model: a trusted signer signs approval data off-chain, and the paymaster verifies this signature on-chain during `validatePaymasterUserOp`.

## Acceptance Criteria
- [ ] `AkiraPaymaster` inherits from BasePaymaster (or implements IPaymaster directly)
- [ ] `validatePaymasterUserOp` verifies an EIP-712 or ECDSA signature from the paymaster signer
- [ ] Signature covers: sender, nonce, validUntil, validAfter (replay + expiry protection)
- [ ] `postOp` handles post-operation accounting (charge or refund)
- [ ] Paymaster stakes ETH with EntryPoint via `addStake` and deposits via `deposit`
- [ ] Unit test: valid signer approval → validation succeeds
- [ ] Unit test: invalid/expired signature → validation fails
- [ ] Unit test: paymaster has insufficient deposit → UserOp fails at EntryPoint level

## Files to Create/Modify
- `src/AkiraPaymaster.sol`
- `test/AkiraPaymaster.t.sol`

## Verification
```bash
forge test --match-contract AkiraPaymasterTest -vvv
```
