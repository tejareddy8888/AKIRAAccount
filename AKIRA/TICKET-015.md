# TICKET-015: Paymaster E2E — Zero-Balance Account

**Phase:** 5 — Gas Sponsorship
**Status:** TODO
**Dependencies:** TICKET-014

## Description
Integration test proving that an account with zero ETH balance can successfully execute a UserOperation when the AkiraPaymaster sponsors the gas. This validates the complete gas abstraction flow.

## Acceptance Criteria
- [ ] Test account has exactly 0 ETH (no deposit in EntryPoint, no native balance)
- [ ] Paymaster is staked and deposited with EntryPoint
- [ ] UserOp includes valid `paymasterAndData` with signer approval
- [ ] `entryPoint.handleOps` succeeds — the operation executes
- [ ] Paymaster's EntryPoint deposit decreases by the gas cost
- [ ] Account's balance remains 0 (or only changes by the operation's value transfer)
- [ ] Test without paymasterAndData on same zero-balance account reverts

## Files to Create/Modify
- `test/integration/Phase5E2E.t.sol`

## Verification
```bash
forge test --match-test test_e2e_zeroBalanceWithPaymaster -vvv
```
