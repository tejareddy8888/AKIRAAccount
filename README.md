# Akira — Modular Smart Account

A production-grade smart wallet built on **ERC-4337** (Account Abstraction), **ERC-7579** (Modular Smart Accounts), and **EIP-7702** (EOA Delegation). The goal is a wallet where the user always retains ultimate sovereignty via their EOA key, while gaining modular auth (Passkey, 2FA, social login), gas sponsorship, spend-limit hooks, and social recovery.

---

## Architecture Overview

```
┌─────────────────────────────────────────────────────────┐
│                      User Device                        │
│  EOA Key  ·  Passkey (WebAuthn)  ·  2FA / Social Login  │
└────────────────────────┬────────────────────────────────┘
                         │ UserOperation / legacy tx
                         ▼
┌─────────────────────────────────────────────────────────┐
│               Off-chain Infrastructure                  │
│  Bundler (Alto / Pimlico)  ·  Paymaster Backend         │
│  WebAuthn RP  ·  OTP Service  ·  Monitoring             │
└────────────────────────┬────────────────────────────────┘
                         │ handleOps()
                         ▼
┌─────────────────────────────────────────────────────────┐
│                   On-chain (EVM)                        │
│                                                         │
│  ┌──────────────────────────────────────────────────┐   │
│  │  EntryPoint v0.7  (ERC-4337)                     │   │
│  └───────────────────────┬──────────────────────────┘   │
│                          │ validateUserOp / execute      │
│  ┌───────────────────────▼──────────────────────────┐   │
│  │  AkiraAccount  (ERC-7579 base)                   │   │
│  │  · installModule / uninstallModule               │   │
│  │  · execute / executeBatch                        │   │
│  │  · EIP-7702 delegation support                   │   │
│  └──┬─────────────┬─────────────┬────────────────┬──┘   │
│     │             │             │                │      │
│  Validators    Executors      Hooks           Fallbacks │
│  (Type 1)      (Type 2)      (Type 4)         (Type 3)  │
│                                                         │
│  ┌──────────┐  ┌──────────┐  ┌──────────┐             │
│  │ ECDSA    │  │ Batch    │  │SpendLimit│             │
│  │ Passkey  │  │ Executor │  │  Hook    │             │
│  │ WebAuthn │  │ Recovery │  │          │             │
│  │ Recovery │  │ Module   │  └──────────┘             │
│  └──────────┘  └──────────┘                           │
│                                                         │
│  ┌──────────────────────────────────────────────────┐   │
│  │  AkiraPaymaster  (VerifyingPaymaster)            │   │
│  └──────────────────────────────────────────────────┘   │
│                                                         │
│  ┌──────────────────────────────────────────────────┐   │
│  │  AkiraAccountFactory  (CREATE2)                  │   │
│  └──────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────┘
```

---

## Build Roadmap

### Phase 1 — Core Foundation ✅
Goal: baseline ERC-4337 AA with ECDSA validation.

| Ticket | Title | Status |
|--------|-------|--------|
| 001 | Initialize Foundry Project | DONE |
| 002 | Minimal AkiraAccount with ECDSA | DONE |
| 003 | AkiraAccountFactory (CREATE2) | DONE |
| 004 | E2E: UserOp → handleOps → ETH Transfer | DONE |
| 024 | UserOpHelper Test Utility | DONE |
| 025 | TestBase Abstract Contract | DONE |

### Phase 2 — User Sovereignty via EIP-7702
Goal: EOA can delegate to smart wallet logic and revert to plain EOA.

| Ticket | Title | Status |
|--------|-------|--------|
| 005 | Singleton Implementation + initialize | TODO |
| 006 | EIP-7702 Delegation + executeBatch | TODO |
| 007 | EOA Sovereignty Test | TODO |

### Phase 3 — Modular Architecture (ERC-7579)
Goal: validator/executor/hook modules, installable/uninstallable on-chain.

| Ticket | Title | Status |
|--------|-------|--------|
| 008 | ERC-7579 Interfaces + Account Skeleton | TODO |
| 009 | Module Install/Uninstall Logic | TODO |
| 010 | ECDSA Validator Module (Type 1) | TODO |
| 026 | Executor Module Infrastructure | TODO |

### Phase 4 — Passkey & WebAuthn (Type 1 Modules)
Goal: on-chain secp256r1 / WebAuthn signature verification.

| Ticket | Title | Status |
|--------|-------|--------|
| 011 | P256Verifier Library | TODO |
| 012 | WebAuthnValidator Module (Type 1) | TODO |
| 013 | Passkey-Signed UserOp E2E | TODO |

### Phase 5 — Gas Sponsorship (Paymaster)
Goal: gasless UX via a VerifyingPaymaster.

| Ticket | Title | Status |
|--------|-------|--------|
| 014 | AkiraPaymaster (VerifyingPaymaster) | TODO |
| 015 | Paymaster E2E: Zero-Balance Account | TODO |

### Phase 6 — Hooks & Spend Limits (Type 4 Modules)
Goal: pre/post execution guardrails.

| Ticket | Title | Status |
|--------|-------|--------|
| 016 | Hook Invocation Infrastructure | TODO |
| 017 | SpendLimitHook (Type 4) | TODO |
| 018 | Spend Limit E2E Test | TODO |

### Phase 7 — Social Recovery (Executor + Validator Combo)
Goal: guardian-based key rotation without losing account access.

| Ticket | Title | Status |
|--------|-------|--------|
| 019 | Recovery Interfaces & Data Structures | TODO |
| 020 | RecoveryModule (Executor Type 2) | TODO |
| 021 | Social Recovery E2E Test | TODO |

### Phase 8 — Escape Hatch (EIP-7702 Revocation)
Goal: user can strip smart-wallet logic entirely via their raw EOA key.

| Ticket | Title | Status |
|--------|-------|--------|
| 022 | EIP-7702 Revocation Function | TODO |
| 023 | Escape Hatch E2E Test | TODO |

### Cross-cutting
| Ticket | Title | Status |
|--------|-------|--------|
| 027 | Gas Benchmarks | TODO |

---

## Dependency Graph

```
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

---

## Repo Structure

```
.
├── src/
│   ├── AkiraAccount.sol          # ERC-4337 / ERC-7579 base account
│   ├── AkiraAccountFactory.sol   # CREATE2 factory
│   ├── interfaces/               # ERC-7579 & ERC-4337 interfaces (Phase 3+)
│   └── modules/                  # Validator / Executor / Hook modules (Phase 3+)
├── test/
│   ├── AkiraAccount.t.sol
│   ├── AkiraAccountFactory.t.sol
│   ├── helpers/
│   │   ├── TestBase.sol          # Abstract base for all tests
│   │   └── UserOpHelper.sol      # UserOperation builder utilities
│   ├── integration/
│   │   └── Phase1E2E.t.sol
│   └── mocks/
│       └── MockERC20.sol
├── AKIRA/                        # Implementation tickets (TICKET-000 → TICKET-027)
├── lib/                          # Forge dependencies (gitignored)
├── foundry.toml
└── remappings.txt
```

---

## Getting Started

```shell
# Install dependencies
forge install

# Build
forge build

# Run all tests
forge test

# Run with verbosity
forge test -vvv

# Gas snapshot
forge snapshot
```

### Key dependencies

- [eth-infinitism/account-abstraction](https://github.com/eth-infinitism/account-abstraction) — EntryPoint v0.7
- [forge-std](https://github.com/foundry-rs/forge-std) — Foundry test utilities
- OpenZeppelin Contracts — ECDSA, Create2

---

## Standards

| Standard | Role |
|----------|------|
| [ERC-4337](https://eips.ethereum.org/EIPS/eip-4337) | Account Abstraction — EntryPoint, UserOperation, Bundler, Paymaster |
| [ERC-7579](https://eips.ethereum.org/EIPS/eip-7579) | Minimal Modular Smart Accounts — Validator / Executor / Hook / Fallback modules |
| [ERC-6900](https://eips.ethereum.org/EIPS/eip-6900) | Structured plugin architecture (reference / comparison) |
| [EIP-7702](https://eips.ethereum.org/EIPS/eip-7702) | EOA temporary delegation to contract code |
| [EIP-7212](https://eips.ethereum.org/EIPS/eip-7212) | secp256r1 precompile for cheap Passkey verification on L2s |
