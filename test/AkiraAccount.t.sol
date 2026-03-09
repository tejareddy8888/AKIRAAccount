// SPDX-License-Identifier: MIT
pragma solidity >=0.8.23;

import {Test} from "forge-std/Test.sol";
import {EntryPoint} from "@account-abstraction/core/EntryPoint.sol";
import {PackedUserOperation} from "@account-abstraction/interfaces/PackedUserOperation.sol";
import {AkiraAccount} from "../src/AkiraAccount.sol";

contract AkiraAccountTest is Test {
    EntryPoint public entryPoint;
    AkiraAccount public account;

    // Owner key pair (deterministic for tests)
    uint256 internal constant OWNER_PK = 0xA11CE;
    address internal owner;

    // A random non-owner key pair
    uint256 internal constant OTHER_PK = 0xBAD;
    address internal other;

    function setUp() public {
        owner = vm.addr(OWNER_PK);
        other = vm.addr(OTHER_PK);

        entryPoint = new EntryPoint();
        account = new AkiraAccount(address(entryPoint), owner);

        // Fund the account so it can pay prefund
        vm.deal(address(account), 1 ether);
    }

    // -------------------------------------------------------------------------
    // Helpers
    // -------------------------------------------------------------------------

    /// Build a minimal PackedUserOperation with a given signature.
    function _buildUserOp(bytes memory sig) internal view returns (PackedUserOperation memory) {
        return PackedUserOperation({
            sender: address(account),
            nonce: 0,
            initCode: bytes(""),
            callData: bytes(""),
            accountGasLimits: bytes32(0),
            preVerificationGas: 0,
            gasFees: bytes32(0),
            paymasterAndData: bytes(""),
            signature: sig
        });
    }

    /// Compute the userOpHash the same way EntryPoint does (hash + chain + entryPoint).
    function _getUserOpHash(PackedUserOperation memory userOp) internal view returns (bytes32) {
        return entryPoint.getUserOpHash(userOp);
    }

    /// Sign a hash directly (raw ECDSA, no EIP-191 prefix).
    /// Mirrors AkiraAccount.validateUserOp which uses the raw userOpHash.
    function _sign(uint256 pk, bytes32 hash) internal pure returns (bytes memory) {
        (uint8 v, bytes32 r, bytes32 s) = vm.sign(pk, hash);
        return abi.encodePacked(r, s, v);
    }

    // -------------------------------------------------------------------------
    // Tests
    // -------------------------------------------------------------------------

    /// Valid owner signature must return SIG_VALIDATION_SUCCESS (0).
    function test_validateUserOp_validSignature() public {
        PackedUserOperation memory userOp = _buildUserOp(bytes(""));
        bytes32 userOpHash = _getUserOpHash(userOp);

        userOp.signature = _sign(OWNER_PK, userOpHash);

        vm.prank(address(entryPoint));
        uint256 result = account.validateUserOp(userOp, userOpHash, 0);
        assertEq(result, 0, "Expected SIG_VALIDATION_SUCCESS");
    }

    /// Wrong signer must return SIG_VALIDATION_FAILED (1).
    function test_validateUserOp_invalidSignature() public {
        PackedUserOperation memory userOp = _buildUserOp(bytes(""));
        bytes32 userOpHash = _getUserOpHash(userOp);

        userOp.signature = _sign(OTHER_PK, userOpHash);

        vm.prank(address(entryPoint));
        uint256 result = account.validateUserOp(userOp, userOpHash, 0);
        assertEq(result, 1, "Expected SIG_VALIDATION_FAILED");
    }

    /// execute() must revert when called by a non-EntryPoint, non-self address.
    function test_execute_revertsForNonEntryPoint() public {
        address target = address(0xDEAD);

        vm.prank(other);
        vm.expectRevert(AkiraAccount.OnlyEntryPointOrSelf.selector);
        account.execute(target, 0, bytes(""));
    }

    /// execute() must succeed when called by the EntryPoint.
    function test_execute_succeeds_fromEntryPoint() public {
        // Deploy a simple ETH receiver and verify value forwarding
        address payable receiver = payable(makeAddr("receiver"));

        vm.prank(address(entryPoint));
        account.execute(receiver, 0.1 ether, bytes(""));

        assertEq(receiver.balance, 0.1 ether, "ETH should be forwarded");
    }

    /// execute() must succeed when called by the account itself (self-call).
    function test_execute_succeeds_fromSelf() public {
        address payable receiver = payable(makeAddr("receiver2"));

        vm.prank(address(account));
        account.execute(receiver, 0.05 ether, bytes(""));

        assertEq(receiver.balance, 0.05 ether, "ETH should be forwarded from self-call");
    }
}
