# TICKET-024: UserOpHelper Test Utility

**Phase:** Cross-cutting
**Status:** TODO
**Dependencies:** TICKET-001

## Description
Implement `UserOpHelper.sol` — a shared Foundry test helper library for constructing, signing, and encoding ERC-4337 UserOperations. This prevents duplication across 15+ test files and ensures consistent UserOp formatting.

## Acceptance Criteria
- [ ] `fillUserOp(address sender, uint256 nonce, bytes calldata callData)` returns a populated `PackedUserOperation` with sensible defaults for gas limits
- [ ] `signUserOp(PackedUserOperation memory userOp, uint256 privateKey, address entryPoint, uint256 chainId)` signs the UserOp and sets the signature field
- [ ] `getUserOpHash(PackedUserOperation memory userOp, address entryPoint, uint256 chainId)` computes the hash matching EntryPoint's algorithm
- [ ] Helper supports setting custom `paymasterAndData`, `initCode`, and gas overrides
- [ ] Unit test: hash computed by helper matches `entryPoint.getUserOpHash`
- [ ] Unit test: signed UserOp passes validation in a mock account

## Files to Create/Modify
- `test/helpers/UserOpHelper.sol`
- `test/helpers/UserOpHelper.t.sol`

## Verification
```bash
forge test --match-contract UserOpHelperTest -vvv
```
