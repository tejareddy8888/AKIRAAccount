Phase 1: The Core Foundation (ERC-4337 + Basic Account)

Goal: Establish the baseline infrastructure to route a transaction through the EntryPoint using a minimal smart account.

Action: * Spin up a Foundry project.

Import the official ERC-4337 EntryPoint contract (v0.7).

Write a minimal Smart Account that implements validateUserOp using a standard ECDSA signature (your EOA key).

Workable Check: * Test: Write a test that crafts a standard UserOperation (e.g., sending 0.01 ETH to a dummy address).

Verify: Send this UserOp to the EntryPoint.handleOps(). The test should pass, and the ETH balance of the dummy address should increase. You now have a working AA setup.

Tooling: Use a local bundler (like Pimlico's Alto or standard Hardhat/Foundry scripts) to simulate the bundler logic.

Phase 2: User Sovereignty via EIP-7702

Goal: Prove that an EOA can temporarily become a smart wallet without permanently losing its EOA nature.

Action: * Take the minimal smart account from Phase 1 and deploy it as a singleton implementation.

Create an EIP-7702 authorization tuple (signing the implementation address with your EOA private key).

Workable Check: * Test 1 (Smart Mode): Broadcast the 7702 delegation. Through the EntryPoint, send a UserOp that batch-transfers tokens to two different addresses in one transaction. Verify: Both transfers succeed.

Test 2 (EOA Mode): Bypass the EntryPoint entirely. Use the same EOA private key to sign a standard legacy Ethereum transaction (Type 0 or Type 2) and send it directly to the network. Verify: The transaction succeeds. You have now proven ultimate user sovereignty.

Phase 3: Modular Architecture (ERC-7579)

Goal: Transition the monolithic smart account into a modular one, separating validation logic from execution logic.

Action: * Refactor the account to implement the ERC-7579 interfaces (installModule, executeFromExecutor, etc.).

Extract your ECDSA validation from Phase 1 into a standalone Type 1 (Validator) Module.

Workable Check: * Test: Deploy the base account. Call installModule to attach the ECDSA Validator. Craft a UserOp and send it through the EntryPoint.

Verify: Ensure validateUserOp correctly routes to the Type 1 module and succeeds. Uninstall the module, send the same UserOp, and Verify it reverts.

Phase 4: Passkey & Advanced Auth (Type 1 Modules)

Goal: Implement WebAuthn/Passkey login without breaking existing EOA access.

Action: * Build a WebAuthn Validator Module (Type 1). Leverage the EIP-7212 precompile (secp256r1) if testing on an L2 that supports it, or use a Solidity verifier fallback.

Workable Check: * Test: Generate a mock Passkey signature locally using a webauthn-testing library.

Verify: Send a UserOp signed by the Passkey (routing through the Passkey Validator). The transaction should succeed. You now have a multi-auth account (EOA key + Passkey).

Phase 5: Gas Sponsorship (Paymasters)

Goal: Abstract gas fees away from the user.

Action: * Deploy an ERC-4337 VerifyingPaymaster.

Set up a mock off-chain backend service that signs the paymasterAndData field for approved users.

Workable Check: * Test: Create a test environment where your Smart Account has 0 ETH.

Verify: Craft a UserOp. Have your mock backend sign the paymasterAndData. Submit it to the EntryPoint. The transaction should succeed, with the Paymaster's staked ETH covering the gas.

Phase 6: Hooks and Security Policies (Type 4 Modules)

Goal: Add protective guardrails (e.g., daily spend limits) to the wallet.

Action: * Write an ERC-7579 Type 4 (Hook) Module that tracks outgoing token transfers and reverts if they exceed 100 USDC in a 24-hour period.

Install this hook on the account.

Workable Check: * Test 1: Send a UserOp transferring 50 USDC. Verify: Succeeds.

Test 2: Send another UserOp transferring 60 USDC. Verify: Reverts at the hook level.

Test 3: Use Foundry's vm.warp to advance time by 25 hours. Send a 60 USDC transfer. Verify: Succeeds.

Phase 7: Social Recovery (Type 2 / Type 1 Combination)

Goal: Allow guardians to restore access if a Passkey or EOA key is lost.

Action: * Build a Recovery Module. In ERC-7579, this is typically an Executor (Type 2) that has the root authority to force-uninstall a lost Validator and install a new one, governed by a multi-sig or time-lock.

Workable Check: * Test: "Lose" the active Passkey.

Verify: Have 2 out of 3 assigned guardians sign a transaction to the Recovery Executor. Have the Executor force-install a new Passkey Validator. Attempt a transaction with the old Passkey (should revert) and the new Passkey (should succeed).

Phase 8: The Ultimate "Escape Hatch" (EIP-7702 Revocation)

Goal: Guarantee the user can strip away the smart account logic entirely if the provider goes offline or gets compromised.

Action: * Write a script/function that updates the EIP-7702 delegation pointer to 0x0000000000000000000000000000000000000000 (or self-destructs the delegated proxy).

Workable Check: * Test: Trigger the escape hatch using the user's root EOA key.

Verify: Attempt to send a UserOp through the EntryPoint (should revert, as the smart account logic no longer exists on that address). Send a standard legacy transaction directly from the EOA (should succeed). The user has successfully exited the system.


1. Core Account Abstraction (ERC-4337)

This is the bedrock of your EntryPoint and standard UserOperation flow.

The Official Specification: ERC-4337: Account Abstraction Using Alt Mempool. Read this to understand the strict validation rules, the role of bundlers, and the paymasterAndData structure.

Eth Infinitism Repository: eth-infinitism/account-abstraction. This is the reference implementation for the EntryPoint contract. You will need to clone or import this for Phase 1.

Alchemy's AA Guide: Alchemy provides excellent, developer-friendly breakdowns of the UserOperation lifecycle and gas estimation quirks under 4337.

2. Modular Smart Account Standards (ERC-6900 & ERC-7579)

These standards dictate how you separate your core account from your plugins (validators, executors, hooks).

ERC-7579 (Minimal Modular Smart Accounts): ERC-7579 Specification. Focus heavily on this for your base architecture. It defines the minimal interfaces for Type 1 (Validators), Type 2 (Executors), Type 3 (Fallbacks), and Type 4 (Hooks).

ERC-6900 (Modular Smart Contract Accounts and Plugins): ERC-6900 Specification. While 7579 is the minimal approach, 6900 offers a more highly structured, opinionated plugin architecture. Reviewing both helps you understand the trade-offs in module isolation.

ModuleKit / Rhinestone: Rhinestone's ModuleKit. An essential developer tool and testing framework specifically designed for building and testing ERC-7579 modules in Foundry.

3. EOA Delegation and User Sovereignty (EIP-7702)

This is the newest and most critical piece for allowing users to seamlessly upgrade an EOA to a smart contract and revert back.

The Official Specification: EIP-7702: Set EOA account code for one transaction. Authored by Vitalik Buterin and others, this explains the authorization tuple format and how the temporary delegation works at the protocol level.

Odyssey Testnet (Ithaca): To actually test EIP-7702 right now, look into Reth-based testnets or the Odyssey testnet (built by the Ithaca team), which was spun up specifically to allow developers to experiment with EIP-7702 features before full mainnet adoption.

4. Advanced Authentication & Passkeys (WebAuthn)

For Phase 4, you will need to implement WebAuthn verification on-chain.

EIP-7212 (secp256r1 Curve Support): RIP-7212 / EIP-7212. Passkeys use the secp256r1 elliptic curve, which is expensive to verify on standard Ethereum. Read this to understand the precompile that L2s (like Polygon, Optimism, Base) are adopting to make Passkeys cheap.

WebAuthn.io: A great resource for understanding the off-chain WebAuthn ceremony (challenges, authenticators, relying parties) before you try to verify the outputs on-chain.

5. Practical Tooling & SDKs

Don't reinvent the wheel for the off-chain infrastructure.

Pimlico (Alto Bundler & Paymasters): Pimlico Documentation. Excellent reference for how a production bundler interacts with your smart contracts, and how to set up ERC-20 or sponsored paymasters.

Foundry Book: book.getfoundry.sh. Since you will be writing heavily specialized tests for vm.prank and signature manipulation, a deep understanding of Foundry's cheatcodes is mandatory.