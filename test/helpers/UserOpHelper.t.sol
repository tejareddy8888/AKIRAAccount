// SPDX-License-Identifier: MIT
pragma solidity >=0.8.23;

import {Test} from "forge-std/Test.sol";
import {ECDSA} from "@openzeppelin/contracts/utils/cryptography/ECDSA.sol";

import {EntryPoint} from "@account-abstraction/core/EntryPoint.sol";
import {IEntryPoint} from "@account-abstraction/interfaces/IEntryPoint.sol";
import {IAccount} from "@account-abstraction/interfaces/IAccount.sol";
import {PackedUserOperation} from "@account-abstraction/interfaces/PackedUserOperation.sol";

import {UserOpHelper} from "./UserOpHelper.sol";

// ---------------------------------------------------------------------------
// Mock account
// ---------------------------------------------------------------------------

/**
 * @notice Minimal ERC-4337 account that validates an ECDSA signature over the
 *         EntryPoint-supplied userOpHash.  Used exclusively in tests.
 */
contract MockAccount is IAccount {
    address public immutable owner;
    IEntryPoint public immutable entryPoint;

    uint256 internal constant SIG_VALIDATION_SUCCESS = 0;
    uint256 internal constant SIG_VALIDATION_FAILED = 1;

    constructor(address _owner, IEntryPoint _entryPoint) {
        owner = _owner;
        entryPoint = _entryPoint;
    }

    /// Allow the account to receive ETH deposits so handleOps gas prefund works.
    receive() external payable {}

    function validateUserOp(
        PackedUserOperation calldata userOp,
        bytes32 userOpHash,
        uint256 missingAccountFunds
    ) external override returns (uint256 validationData) {
        require(msg.sender == address(entryPoint), "MockAccount: caller not EP");

        // Prefund the EntryPoint if required.
        if (missingAccountFunds > 0) {
            (bool ok,) = payable(msg.sender).call{value: missingAccountFunds}("");
            (ok); // silence unused-variable warning
        }

        // Recover signer from the 65-byte ECDSA signature.
        bytes memory sig = userOp.signature;
        if (sig.length != 65) return SIG_VALIDATION_FAILED;

        address recovered = ECDSA.recover(userOpHash, sig);
        return recovered == owner ? SIG_VALIDATION_SUCCESS : SIG_VALIDATION_FAILED;
    }

    /// Minimal execute — just forwards a raw call so tests can exercise callData.
    function execute(address target, uint256 value, bytes calldata data) external {
        require(msg.sender == address(entryPoint), "MockAccount: caller not EP");
        (bool success,) = target.call{value: value}(data);
        require(success, "MockAccount: call failed");
    }
}

// ---------------------------------------------------------------------------
// Tests
// ---------------------------------------------------------------------------

contract UserOpHelperTest is Test {
    receive() external payable {}

    using UserOpHelper for PackedUserOperation;

    EntryPoint internal entryPoint;

    uint256 internal ownerKey;
    address internal owner;

    MockAccount internal account;

    function setUp() public {
        entryPoint = new EntryPoint();

        // Derive a deterministic test key/address pair.
        ownerKey = 0xA11CE;
        owner = vm.addr(ownerKey);

        account = new MockAccount(owner, IEntryPoint(address(entryPoint)));

        // Fund the account so it can pay for gas.
        vm.deal(address(account), 10 ether);
    }

    // -----------------------------------------------------------------------
    // Hash tests
    // -----------------------------------------------------------------------

    /// @notice getUserOpHash must match EntryPoint.getUserOpHash exactly.
    function test_getUserOpHash_matchesEntryPoint() public view {
        PackedUserOperation memory userOp =
            UserOpHelper.fillUserOp(address(account), 0, "");

        bytes32 helperHash =
            UserOpHelper.getUserOpHash(userOp, address(entryPoint), block.chainid);

        bytes32 entryPointHash = entryPoint.getUserOpHash(userOp);

        assertEq(helperHash, entryPointHash, "hash mismatch");
    }

    /// @notice Hash must change when chainId changes (replay-protection).
    function test_getUserOpHash_differentChains() public view {
        PackedUserOperation memory userOp =
            UserOpHelper.fillUserOp(address(account), 0, "");

        bytes32 hash1 =
            UserOpHelper.getUserOpHash(userOp, address(entryPoint), 1);
        bytes32 hash2 =
            UserOpHelper.getUserOpHash(userOp, address(entryPoint), 137);

        assertTrue(hash1 != hash2, "hashes must differ across chains");
    }

    /// @notice Hash must change when the entryPoint address changes.
    function test_getUserOpHash_differentEntryPoints() public view {
        PackedUserOperation memory userOp =
            UserOpHelper.fillUserOp(address(account), 0, "");

        bytes32 hash1 =
            UserOpHelper.getUserOpHash(userOp, address(entryPoint), block.chainid);
        bytes32 hash2 =
            UserOpHelper.getUserOpHash(userOp, address(0xdead), block.chainid);

        assertTrue(hash1 != hash2, "hashes must differ across entry points");
    }

    // -----------------------------------------------------------------------
    // Signing tests
    // -----------------------------------------------------------------------

    /// @notice signUserOp must produce a signature that MockAccount accepts.
    function test_signUserOp_validSignatureAccepted() public view {
        PackedUserOperation memory userOp =
            UserOpHelper.fillUserOp(address(account), 0, "");

        userOp = UserOpHelper.signUserOp(
            userOp,
            ownerKey,
            address(entryPoint),
            block.chainid
        );

        // The signature must be a standard 65-byte ECDSA sig.
        assertEq(userOp.signature.length, 65, "signature length must be 65");

        // Cross-check: recover signer manually.
        bytes32 opHash = UserOpHelper.getUserOpHash(
            userOp,
            address(entryPoint),
            block.chainid
        );
        address recovered = recoverSigner(opHash, userOp.signature);
        assertEq(recovered, owner, "recovered signer mismatch");
    }

    /// @notice A wrong key must produce a signature that MockAccount rejects.
    function test_signUserOp_wrongKeyRejected() public view {
        uint256 wrongKey = 0xBAD_BAD_BAD;
        PackedUserOperation memory userOp =
            UserOpHelper.fillUserOp(address(account), 0, "");

        userOp = UserOpHelper.signUserOp(
            userOp,
            wrongKey,
            address(entryPoint),
            block.chainid
        );

        bytes32 opHash = UserOpHelper.getUserOpHash(
            userOp,
            address(entryPoint),
            block.chainid
        );
        address recovered = recoverSigner(opHash, userOp.signature);
        assertTrue(recovered != owner, "wrong key must not recover to owner");
    }

    // -----------------------------------------------------------------------
    // End-to-end: signed UserOp passes EntryPoint validation
    // -----------------------------------------------------------------------

    /**
     * @notice A properly signed UserOp must be accepted by EntryPoint.handleOps
     *         without reverting.
     */
    function test_signedUserOp_passesEntryPointHandleOps() public {
        PackedUserOperation memory userOp =
            UserOpHelper.fillUserOp(address(account), 0, "");

        userOp = UserOpHelper.signUserOp(
            userOp,
            ownerKey,
            address(entryPoint),
            block.chainid
        );

        // Deposit gas prefund into the EntryPoint on behalf of the account.
        entryPoint.depositTo{value: 1 ether}(address(account));

        PackedUserOperation[] memory ops = new PackedUserOperation[](1);
        ops[0] = userOp;

        // handleOps must not revert for a valid signature.
        entryPoint.handleOps(ops, payable(address(this)));
    }

    /**
     * @notice fillUserOp with non-empty callData must be hashed and accepted
     *         the same way.
     */
    function test_fillUserOp_withCallData() public view {
        // Encode a call to a no-op target.
        bytes memory callData = abi.encodeWithSignature("execute(address,uint256,bytes)",
            address(0), 0, bytes(""));

        PackedUserOperation memory userOp =
            UserOpHelper.fillUserOp(address(account), 0, callData);

        assertEq(userOp.callData, callData, "callData mismatch");

        bytes32 helperHash =
            UserOpHelper.getUserOpHash(userOp, address(entryPoint), block.chainid);
        bytes32 entryPointHash = entryPoint.getUserOpHash(userOp);

        assertEq(helperHash, entryPointHash, "hash mismatch with callData");
    }

    /**
     * @notice fillUserOpWithPaymaster must embed paymasterAndData and still
     *         hash correctly.
     */
    function test_fillUserOp_withPaymasterAndData() public view {
        bytes memory paymasterAndData = abi.encodePacked(
            address(0xBEEF),                // paymaster address (20 bytes)
            uint128(100_000),               // validationGasLimit (16 bytes)
            uint128(50_000)                 // postOpGasLimit (16 bytes)
        );

        PackedUserOperation memory userOp =
            UserOpHelper.fillUserOpWithPaymaster(address(account), 0, "", paymasterAndData);

        assertEq(userOp.paymasterAndData, paymasterAndData, "paymasterAndData mismatch");

        bytes32 helperHash =
            UserOpHelper.getUserOpHash(userOp, address(entryPoint), block.chainid);
        bytes32 entryPointHash = entryPoint.getUserOpHash(userOp);

        assertEq(helperHash, entryPointHash, "hash mismatch with paymasterAndData");
    }

    /**
     * @notice fillUserOpWithInitCode must embed initCode and still hash correctly.
     */
    function test_fillUserOp_withInitCode() public view {
        bytes memory initCode = abi.encodePacked(address(0xFACE), abi.encode(uint256(42)));

        PackedUserOperation memory userOp =
            UserOpHelper.fillUserOpWithInitCode(address(account), 0, "", initCode);

        assertEq(userOp.initCode, initCode, "initCode mismatch");

        bytes32 helperHash =
            UserOpHelper.getUserOpHash(userOp, address(entryPoint), block.chainid);
        bytes32 entryPointHash = entryPoint.getUserOpHash(userOp);

        assertEq(helperHash, entryPointHash, "hash mismatch with initCode");
    }

    // -----------------------------------------------------------------------
    // Internal helpers
    // -----------------------------------------------------------------------

    function recoverSigner(bytes32 hash, bytes memory sig)
        internal
        pure
        returns (address)
    {
        require(sig.length == 65, "bad sig length");
        bytes32 r;
        bytes32 s;
        uint8 v;
        assembly {
            r := mload(add(sig, 32))
            s := mload(add(sig, 64))
            v := byte(0, mload(add(sig, 96)))
        }
        return ecrecover(hash, v, r, s);
    }
}
