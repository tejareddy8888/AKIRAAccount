# TICKET-011: P256Verifier Library

**Phase:** 4 — Passkey Auth
**Status:** TODO
**Dependencies:** TICKET-001

## Description
Implement a `P256Verifier.sol` library that verifies secp256r1 (P-256) signatures. This library first attempts to use the EIP-7212 precompile at address `0x100` for gas-efficient verification on L2s that support it, then falls back to a pure Solidity implementation for chains without the precompile.

## Acceptance Criteria
- [ ] `P256Verifier.verify(bytes32 hash, uint256 r, uint256 s, uint256 x, uint256 y)` returns `bool`
- [ ] Attempts EIP-7212 precompile call first (staticcall to `0x0000000000000000000000000000000000000100`)
- [ ] Falls back to Solidity P-256 verification if precompile is unavailable or returns empty
- [ ] Unit test: valid P-256 signature returns true
- [ ] Unit test: invalid P-256 signature returns false
- [ ] Unit test: malformed inputs do not panic (edge cases: r=0, s=0, point at infinity)
- [ ] Gas snapshot for both precompile and fallback paths

## Files to Create/Modify
- `src/libraries/P256Verifier.sol`
- `test/libraries/P256Verifier.t.sol`

## Verification
```bash
forge test --match-contract P256VerifierTest -vvv
```
