# TICKET-018: Spend Limit E2E Test

**Phase:** 6 — Hooks & Security
**Status:** TODO
**Dependencies:** TICKET-017, TICKET-010

## Description
Full integration test for the SpendLimitHook through the ERC-4337 stack. Tests the exact scenario from the Phases doc: 50 USDC transfer succeeds, 60 USDC transfer reverts (total would exceed limit), then after warping 25 hours the 60 USDC transfer succeeds.

## Acceptance Criteria
- [ ] Setup: AkiraAccount with ECDSAValidator + SpendLimitHook (100 USDC daily limit) installed
- [ ] Account holds 200 mock USDC tokens
- [ ] UserOp 1: transfer 50 USDC → succeeds, recipient has 50 USDC
- [ ] UserOp 2: transfer 60 USDC → reverts at hook level (50 + 60 = 110 > 100)
- [ ] `vm.warp(block.timestamp + 25 hours)` — advance past the 24h window
- [ ] UserOp 3: transfer 60 USDC → succeeds (new window, 60 < 100)
- [ ] Recipient ends with 110 USDC total

## Files to Create/Modify
- `test/integration/Phase6E2E.t.sol`

## Verification
```bash
forge test --match-test test_e2e_spendLimit -vvv
```
