// SPDX-License-Identifier: MIT
pragma solidity >=0.8.23;

import {PackedUserOperation} from "@account-abstraction/interfaces/PackedUserOperation.sol";
import {IEntryPoint} from "@account-abstraction/interfaces/IEntryPoint.sol";

import {AkiraAccount} from "../../src/AkiraAccount.sol";
import {AkiraAccountFactory} from "../../src/AkiraAccountFactory.sol";
import {UserOpHelper} from "../helpers/UserOpHelper.sol";
import {ProjectTestBase} from "../helpers/TestBase.sol";

/**
 * @title Phase1E2E
 * @notice End-to-end integration test for the ERC-4337 flow:
 *         UserOp → EntryPoint.handleOps → ETH transfer.
 *
 * Flow:
 *   1. Deploy factory + predict account address
 *   2. Prefund the account via EntryPoint deposit
 *   3. Build a UserOp that calls account.execute(recipient, 0.01 ether, "")
 *   4. Sign with owner's private key using UserOpHelper
 *   5. Submit via entryPoint.handleOps
 *   6. Assert recipient balance increased by exactly 0.01 ether
 */
contract Phase1E2ETest is ProjectTestBase {
    AkiraAccountFactory internal factory;
    AkiraAccount internal account;
    address payable internal recipient;

    uint256 internal constant SALT = 0;
    uint256 internal constant TRANSFER_AMOUNT = 0.01 ether;
    uint256 internal constant GAS_BUDGET = 2 ether;

    function setUp() public override {
        super.setUp();

        // Deploy factory
        factory = new AkiraAccountFactory(IEntryPoint(address(entryPoint)));

        // Pre-deploy account (or use counterfactual address)
        account = factory.createAccount(owner, SALT);

        // Fund the account with ETH for the transfer + gas
        vm.deal(address(account), GAS_BUDGET);

        // Deposit into EntryPoint so it can pay for gas
        entryPoint.depositTo{value: GAS_BUDGET}(address(account));

        recipient = payable(makeAddr("recipient"));
    }

    /**
     * @notice Full ERC-4337 flow: sign a UserOp that transfers ETH and verify receipt.
     */
    function test_e2e_ethTransferViaUserOp() public {
        // Recipient starts with 0 balance
        assertEq(recipient.balance, 0, "recipient should start with 0 balance");

        // Build call data: account.execute(recipient, 0.01 ether, "")
        bytes memory callData = abi.encodeCall(
            AkiraAccount.execute,
            (recipient, TRANSFER_AMOUNT, "")
        );

        // Get current nonce from EntryPoint
        uint256 nonce = entryPoint.getNonce(address(account), 0);

        // Construct the UserOp
        PackedUserOperation memory userOp = UserOpHelper.fillUserOp(
            address(account),
            nonce,
            callData
        );

        // Sign with owner's private key
        userOp = UserOpHelper.signUserOp(
            userOp,
            ownerKey,
            address(entryPoint),
            block.chainid
        );

        // Submit to EntryPoint
        PackedUserOperation[] memory ops = new PackedUserOperation[](1);
        ops[0] = userOp;

        entryPoint.handleOps(ops, payable(beneficiary));

        // Verify recipient received exactly the transfer amount
        assertEq(
            recipient.balance,
            TRANSFER_AMOUNT,
            "recipient should have received 0.01 ether"
        );
    }

    /**
     * @notice Verify no double-spending: replaying the same nonce reverts.
     */
    function test_e2e_replayPrevention() public {
        bytes memory callData = abi.encodeCall(
            AkiraAccount.execute,
            (recipient, TRANSFER_AMOUNT, "")
        );

        uint256 nonce = entryPoint.getNonce(address(account), 0);

        PackedUserOperation memory userOp = UserOpHelper.fillUserOp(
            address(account),
            nonce,
            callData
        );
        userOp = UserOpHelper.signUserOp(userOp, ownerKey, address(entryPoint), block.chainid);

        PackedUserOperation[] memory ops = new PackedUserOperation[](1);
        ops[0] = userOp;

        // First submission succeeds
        entryPoint.handleOps(ops, payable(beneficiary));
        assertEq(recipient.balance, TRANSFER_AMOUNT);

        // Second submission with same nonce reverts
        vm.expectRevert();
        entryPoint.handleOps(ops, payable(beneficiary));
    }
}
