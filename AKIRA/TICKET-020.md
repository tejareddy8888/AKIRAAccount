# TICKET-020: RecoveryModule (Executor Type 2)

**Phase:** 7 — Social Recovery
**Status:** TODO
**Dependencies:** TICKET-019, TICKET-026, TICKET-010

## Description
Implement `RecoveryModule.sol` as an ERC-7579 Type 2 Executor module. Guardians submit EIP-712 signed approvals to initiate recovery. Once the threshold is met and the timelock expires, the module uses `executeFromExecutor` to force-uninstall the compromised validator and install a new one.

## Acceptance Criteria
- [ ] `RecoveryModule` implements `IExecutor` and `IRecoveryModule`
- [ ] `onInstall` configures guardians, threshold (e.g., 2-of-3), and timelock duration
- [ ] `initiateRecovery(address account, address newValidator, bytes newValidatorData, bytes[] guardianSignatures)` validates guardian sigs
- [ ] Recovery enters timelock period after threshold is met
- [ ] `executeRecovery(address account)` callable after timelock expires — calls `executeFromExecutor` on the account to swap validators
- [ ] `cancelRecovery` callable by the account itself (owner still has access)
- [ ] Unit test: 2/3 guardian signatures initiate recovery
- [ ] Unit test: 1/3 signatures insufficient — reverts
- [ ] Unit test: execution before timelock expires — reverts
- [ ] Unit test: after timelock, recovery swaps the validator

## Files to Create/Modify
- `src/modules/RecoveryModule.sol`
- `test/modules/RecoveryModule.t.sol`

## Verification
```bash
forge test --match-contract RecoveryModuleTest -vvv
```
