# TICKET-009: Module Install/Uninstall Logic

**Phase:** 3 — Modular Architecture
**Status:** TODO
**Dependencies:** TICKET-008

## Description
Implement the full module lifecycle in `AkiraAccount`: installing and uninstalling modules of all four types, with proper `onInstall`/`onUninstall` callbacks. The account must maintain a registry of installed modules per type and enforce access control (only the account itself or EntryPoint can manage modules).

## Acceptance Criteria
- [ ] `installModule(uint256 moduleType, address module, bytes calldata initData)` registers the module and calls `onInstall(initData)`
- [ ] `uninstallModule(uint256 moduleType, address module, bytes calldata deInitData)` deregisters the module and calls `onUninstall(deInitData)`
- [ ] Account tracks installed validators (mapping or linked list), executors, hooks, and fallback handlers
- [ ] `isModuleInstalled(uint256 moduleType, address module, bytes calldata)` returns correct status
- [ ] Access control: only callable via EntryPoint execution or account self-call
- [ ] Unit test: install a mock validator → `isModuleInstalled` returns true
- [ ] Unit test: uninstall → `isModuleInstalled` returns false, `onUninstall` was called
- [ ] Unit test: unauthorized caller reverts

## Files to Create/Modify
- `src/AkiraAccount.sol` (modify)
- `test/ModuleManagement.t.sol`
- `test/mocks/MockValidator.sol`

## Verification
```bash
forge test --match-contract ModuleManagementTest -vvv
```
