# TICKET-001: Initialize Foundry Project

**Phase:** 1 — Core Foundation
**Status:** TODO
**Dependencies:** None

## Description
Bootstrap the Foundry project structure, install all required dependencies (account-abstraction v0.7, OpenZeppelin), and configure remappings. This is the root of the entire dependency tree — every other ticket depends on this being done correctly.

## Acceptance Criteria
- [ ] `foundry.toml` exists with correct Solidity version (>=0.8.23), optimizer settings, and EVM version (cancun or later for EIP-7702 compatibility)
- [ ] `lib/` contains `account-abstraction` (eth-infinitism v0.7) and `openzeppelin-contracts`
- [ ] `remappings.txt` maps `@account-abstraction/=lib/account-abstraction/contracts/` and `@openzeppelin/=lib/openzeppelin-contracts/`
- [ ] `forge build` compiles with zero errors
- [ ] Directory structure: `src/`, `src/modules/`, `src/interfaces/`, `test/`, `test/helpers/`, `script/`

## Files to Create/Modify
- `foundry.toml`
- `remappings.txt`
- `src/.gitkeep`
- `src/modules/.gitkeep`
- `src/interfaces/.gitkeep`
- `test/.gitkeep`
- `test/helpers/.gitkeep`
- `script/.gitkeep`

## Verification
```bash
forge build
# Should compile with 0 errors, 0 warnings (or only dependency warnings)
```
