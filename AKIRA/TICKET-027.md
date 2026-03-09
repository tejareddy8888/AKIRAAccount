# TICKET-027: Gas Benchmarks

**Phase:** Cross-cutting
**Status:** TODO
**Dependencies:** TICKET-018

## Description
Create a comprehensive gas benchmarking test suite that measures gas consumption for all critical operations. This provides a baseline for optimization and regression detection. Use Foundry's gas snapshots (`forge snapshot`) for reproducible measurements.

## Acceptance Criteria
- [ ] Benchmark: account deployment via factory (CREATE2)
- [ ] Benchmark: simple ETH transfer via UserOp (ECDSA validator)
- [ ] Benchmark: batch transfer (2 recipients) via UserOp
- [ ] Benchmark: UserOp with passkey (WebAuthn) signature validation
- [ ] Benchmark: UserOp with paymaster sponsorship
- [ ] Benchmark: UserOp with SpendLimitHook active (preCheck + postCheck overhead)
- [ ] Benchmark: module install and uninstall operations
- [ ] Benchmark: recovery initiation (2/3 guardian signatures)
- [ ] All benchmarks documented with gas values in test output
- [ ] `.gas-snapshot` file generated via `forge snapshot`

## Files to Create/Modify
- `test/benchmarks/GasBenchmarks.t.sol`
- `.gas-snapshot` (generated)

## Verification
```bash
forge test --match-contract GasBenchmarksTest -vvv --gas-report
forge snapshot --match-contract GasBenchmarksTest
```
