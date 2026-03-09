# TICKET-003: AkiraAccountFactory with CREATE2

**Phase:** 1 — Core Foundation
**Status:** TODO
**Dependencies:** TICKET-002

## Description
Implement `AkiraAccountFactory.sol` that deploys `AkiraAccount` instances using CREATE2 for deterministic addresses. The factory should allow anyone to predict an account's address before deployment and deploy it on demand via `createAccount`.

## Acceptance Criteria
- [ ] `createAccount(address owner, uint256 salt)` deploys a new AkiraAccount via CREATE2
- [ ] `getAddress(address owner, uint256 salt)` returns the deterministic address without deploying
- [ ] If account already exists at the predicted address, `createAccount` returns the existing address (no revert)
- [ ] Factory uses minimal proxy (ERC-1167 clone) or direct CREATE2 deployment
- [ ] Unit test: `getAddress` matches actual deployed address
- [ ] Unit test: double-deploy returns same address without reverting
- [ ] Unit test: deployed account has correct owner

## Files to Create/Modify
- `src/AkiraAccountFactory.sol`
- `test/AkiraAccountFactory.t.sol`

## Verification
```bash
forge test --match-contract AkiraAccountFactoryTest -vvv
```
