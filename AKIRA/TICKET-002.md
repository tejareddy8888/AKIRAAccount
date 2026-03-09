# TICKET-002: Minimal AkiraAccount with ECDSA validateUserOp

**Phase:** 1 — Core Foundation
**Status:** TODO
**Dependencies:** TICKET-001

## Description
Implement the minimal `AkiraAccount.sol` smart contract that satisfies the ERC-4337 `IAccount` interface. The account must validate UserOperations using ECDSA signature verification (owner's EOA key) and expose a basic `execute` function for single calls.

## Acceptance Criteria
- [ ] `AkiraAccount` implements `IAccount.validateUserOp(PackedUserOperation, bytes32, uint256)`
- [ ] Signature validation uses `ECDSA.recover` from OpenZeppelin against `userOpHash`
- [ ] Returns `SIG_VALIDATION_SUCCESS` (0) for valid owner signature, `SIG_VALIDATION_FAILED` (1) otherwise
- [ ] `execute(address dest, uint256 value, bytes calldata data)` callable only from EntryPoint or self
- [ ] Owner is set in constructor and stored as immutable/storage variable
- [ ] Contract can receive ETH (has `receive()`)
- [ ] Unit tests: valid signature passes, invalid signature returns failure, non-EntryPoint caller reverts on execute

## Files to Create/Modify
- `src/AkiraAccount.sol`
- `test/AkiraAccount.t.sol`

## Verification
```bash
forge test --match-contract AkiraAccountTest -vvv
```
