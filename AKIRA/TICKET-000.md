# TICKET-000: Project Index & Roadmap

**Phase:** Index
**Status:** TODO
**Dependencies:** None

## Description
Master index tracking all tickets, their status, dependencies, and the overall build order. This file is the single source of truth for project progress.

## Status Table

| Ticket | Title | Phase | Status | Dependencies |
|--------|-------|-------|--------|--------------|
| TICKET-001 | Initialize Foundry Project | 1 | DONE | — |
| TICKET-002 | Minimal AkiraAccount with ECDSA | 1 | DONE | 001 |
| TICKET-003 | AkiraAccountFactory (CREATE2) | 1 | DONE | 002 |
| TICKET-004 | E2E: UserOp → handleOps → ETH Transfer | 1 | DONE | 003, 024, 025 |
| TICKET-005 | Singleton Implementation + initialize | 2 | TODO | 004 |
| TICKET-006 | EIP-7702 Delegation + executeBatch | 2 | TODO | 005 |
| TICKET-007 | EOA Sovereignty Test | 2 | TODO | 006 |
| TICKET-008 | ERC-7579 Interfaces + Account Skeleton | 3 | TODO | 004 |
| TICKET-009 | Module Install/Uninstall Logic | 3 | TODO | 008 |
| TICKET-010 | ECDSA Validator Module (Type 1) | 3 | TODO | 009 |
| TICKET-011 | P256Verifier Library | 4 | TODO | 001 |
| TICKET-012 | WebAuthnValidator Module (Type 1) | 4 | TODO | 011, 010 |
| TICKET-013 | Passkey-Signed UserOp E2E | 4 | TODO | 012 |
| TICKET-014 | AkiraPaymaster (VerifyingPaymaster) | 5 | TODO | 004 |
| TICKET-015 | Paymaster E2E: Zero-Balance Account | 5 | TODO | 014 |
| TICKET-016 | Hook Invocation Infrastructure | 6 | TODO | 009 |
| TICKET-017 | SpendLimitHook (Type 4) | 6 | TODO | 016 |
| TICKET-018 | Spend Limit E2E Test | 6 | TODO | 017, 010 |
| TICKET-019 | Recovery Interfaces & Data Structures | 7 | TODO | 009 |
| TICKET-020 | RecoveryModule (Executor Type 2) | 7 | TODO | 019, 026, 010 |
| TICKET-021 | Social Recovery E2E Test | 7 | TODO | 020, 012 |
| TICKET-022 | EIP-7702 Revocation Function | 8 | TODO | 007 |
| TICKET-023 | Escape Hatch E2E Test | 8 | TODO | 022 |
| TICKET-024 | UserOpHelper Test Utility | Cross | DONE | 001 |
| TICKET-025 | TestBase Abstract Contract | Cross | DONE | 001 |
| TICKET-026 | Executor Module Infrastructure | 3 | TODO | 009 |
| TICKET-027 | Gas Benchmarks | Cross | TODO | 018 |

## Dependency Graph

```
000 (Index)

001 (Foundry Setup)
 ├── 024 (UserOp Helper)
 ├── 025 (Test Base)
 ├── 011 (P256 Verifier)
 │    └── 012 (WebAuthn Validator) ──→ 013 (Passkey E2E)
 │                                 └──→ 021 (Recovery E2E)
 └── 002 (AkiraAccount)
      └── 003 (Factory)
           └── 004 (E2E Integration)
                ├── 014 (Paymaster) → 015 (Paymaster E2E)
                ├── 005 (Singleton) → 006 (7702 Batch) → 007 (EOA Sovereignty)
                │                                         └── 022 (Revocation) → 023 (Escape Hatch E2E)
                └── 008 (7579 Interfaces)
                     └── 009 (Module Install/Uninstall)
                          ├── 010 (ECDSA Validator) → 012, 018, 020
                          ├── 016 (Hook Infra) → 017 (Spend Limit) → 018 (Spend Limit E2E) → 027 (Gas)
                          ├── 026 (Executor Infra)
                          └── 019 (Recovery Interfaces) → 020 (Recovery Module) → 021 (Recovery E2E)
```

## Build Order

```
001 → 025, 024 (parallel)
    → 002 → 003 → 004 (Phase 1 done)
        → 005 → 006 → 007 (Phase 2 done)
        → 008 → 009 → 010, 026 (Phase 3 done)
            → 016 → 017 → 018 (Phase 6 done)
            → 019 → 020 → 021 (Phase 7 done)
    → 011 → 012 → 013 (Phase 4 done, parallel with Phase 3)
    → 014 → 015 (Phase 5 done, parallel after 004)
007 → 022 → 023 (Phase 8 done)
018 → 027 (Gas benchmarks last)
```

## Acceptance Criteria
- [ ] All 28 ticket files exist in `AKIRA/`
- [ ] Each ticket has clear acceptance criteria and verification steps
- [ ] Dependencies are consistent and acyclic

## Verification
Review all ticket files and confirm dependency consistency.
