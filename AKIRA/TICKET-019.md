# TICKET-019: Recovery Interfaces & Data Structures

**Phase:** 7 — Social Recovery
**Status:** TODO
**Dependencies:** TICKET-009

## Description
Define the interfaces, EIP-712 typed data structures, and shared data types for the social recovery system. This includes the guardian management interface, recovery request structures, and the EIP-712 domain separator and type hashes for guardian signatures.

## Acceptance Criteria
- [ ] `IRecoveryModule.sol` interface: `initiateRecovery`, `executeRecovery`, `cancelRecovery`, `addGuardian`, `removeGuardian`, `getGuardians`
- [ ] `RecoveryRequest` struct: `newValidator`, `newValidatorData`, `executeAfter`, `guardiansApproved`, `approvalCount`
- [ ] EIP-712 type hash for `RecoveryApproval(address account, address newValidator, bytes newValidatorData, uint256 nonce)`
- [ ] Guardian config struct: `threshold`, `guardians[]`, `guardianCount`
- [ ] `forge build` compiles cleanly
- [ ] Structs and interfaces documented with NatSpec

## Files to Create/Modify
- `src/interfaces/IRecoveryModule.sol`
- `src/libraries/RecoveryTypes.sol`

## Verification
```bash
forge build
```
