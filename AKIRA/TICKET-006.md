# TICKET-006: EIP-7702 Delegation Simulation + executeBatch

**Phase:** 2 — User Sovereignty (EIP-7702)
**Status:** TODO
**Dependencies:** TICKET-005

## Description
Simulate EIP-7702 delegation in Foundry (since native Type 4 tx support is limited) using `vm.etch` to set the AkiraAccount bytecode on an EOA address. Add `executeBatch` to AkiraAccount for batched calls. Test that a delegated EOA can execute batch transfers through the EntryPoint.

**Production note:** In production, EIP-7702 Type 4 transactions replace the `vm.etch` simulation. Document this in test comments.

## Acceptance Criteria
- [ ] `executeBatch(address[] calldata dests, uint256[] calldata values, bytes[] calldata data)` added to AkiraAccount
- [ ] `executeBatch` callable only from EntryPoint or self
- [ ] EIP-7702 simulation: `vm.etch(eoaAddress, accountBytecode)` + `vm.store` to set owner storage
- [ ] Test: delegated EOA executes a batch UserOp transferring ETH to 2 different recipients
- [ ] Both recipients receive correct amounts
- [ ] Test comments document production EIP-7702 alternative

## Files to Create/Modify
- `src/AkiraAccount.sol` (add `executeBatch`)
- `test/integration/Phase2E2E.t.sol`

## Verification
```bash
forge test --match-test test_7702_batchTransfer -vvv
```
