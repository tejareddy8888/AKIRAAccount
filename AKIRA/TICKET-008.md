# TICKET-008: ERC-7579 Interfaces + Account Skeleton

**Phase:** 3 — Modular Architecture
**Status:** TODO
**Dependencies:** TICKET-004

## Description
Define the ERC-7579 interfaces and refactor `AkiraAccount` into a modular account skeleton. Implement `IERC7579Account` with execution modes, `supportsAccountMode`, and `supportsModule`. Define the four module type interfaces: `IValidator` (Type 1), `IExecutor` (Type 2), `IFallback` (Type 3), and `IHook` (Type 4).

## Acceptance Criteria
- [ ] `src/interfaces/IERC7579Account.sol` defines the account interface with `execute`, `executeFromExecutor`, `installModule`, `uninstallModule`, `supportsModule`
- [ ] `src/interfaces/IValidator.sol` — Type 1 module interface with `validateUserOp` and `isValidSignatureWithSender`
- [ ] `src/interfaces/IExecutor.sol` — Type 2 module interface with `onInstall`/`onUninstall`
- [ ] `src/interfaces/IHook.sol` — Type 4 module interface with `preCheck`/`postCheck`
- [ ] Module type constants defined: `TYPE_VALIDATOR = 1`, `TYPE_EXECUTOR = 2`, `TYPE_FALLBACK = 3`, `TYPE_HOOK = 4`
- [ ] `AkiraAccount` updated to inherit `IERC7579Account` with stub implementations
- [ ] `forge build` compiles cleanly

## Files to Create/Modify
- `src/interfaces/IERC7579Account.sol`
- `src/interfaces/IValidator.sol`
- `src/interfaces/IExecutor.sol`
- `src/interfaces/IHook.sol`
- `src/interfaces/IFallback.sol`
- `src/AkiraAccount.sol` (modify)

## Verification
```bash
forge build
forge test --match-contract AkiraAccountTest -vvv
```
