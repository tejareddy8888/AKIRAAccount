# TICKET-017: SpendLimitHook (Type 4)

**Phase:** 6 — Hooks & Security
**Status:** TODO
**Dependencies:** TICKET-016

## Description
Implement `SpendLimitHook.sol` — an ERC-7579 Type 4 Hook module that enforces a daily spending limit on ERC-20 token transfers. The hook tracks cumulative outgoing `transfer` and `transferFrom` calls per token per 24-hour window and reverts if the limit is exceeded.

## Acceptance Criteria
- [ ] `SpendLimitHook` implements `IHook`
- [ ] `onInstall(bytes calldata data)` configures token address and daily limit
- [ ] `preCheck` decodes calldata; if target is the tracked ERC-20 and selector is `transfer`/`approve`, adds value to daily spent
- [ ] Reverts if `dailySpent + amount > dailyLimit`
- [ ] Spending window resets every 24 hours (based on `block.timestamp`)
- [ ] `onUninstall` clears all tracking data
- [ ] Unit test: transfer within limit succeeds
- [ ] Unit test: transfer exceeding limit reverts
- [ ] Unit test: after 24h window reset, previously-blocked amount succeeds

## Files to Create/Modify
- `src/modules/SpendLimitHook.sol`
- `test/modules/SpendLimitHook.t.sol`

## Verification
```bash
forge test --match-contract SpendLimitHookTest -vvv
```
