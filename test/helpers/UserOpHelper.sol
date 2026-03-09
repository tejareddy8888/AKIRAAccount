// SPDX-License-Identifier: MIT
pragma solidity >=0.8.23;

import {PackedUserOperation} from "@account-abstraction/interfaces/PackedUserOperation.sol";
import {Vm} from "forge-std/Vm.sol";

/**
 * @title UserOpHelper
 * @notice Library for constructing and signing ERC-4337 v0.7 PackedUserOperations in tests.
 *
 * PackedUserOperation v0.7 gas field layout:
 *   accountGasLimits : bytes32 = (verificationGasLimit << 128) | callGasLimit
 *   gasFees          : bytes32 = (maxPriorityFeePerGas << 128) | maxFeePerGas
 *
 * Hash computation mirrors EntryPoint.getUserOpHash:
 *   keccak256(abi.encode(userOp.hash(), entryPoint, chainId))
 * where userOp.hash() = keccak256(encode(userOp)) per UserOperationLib.
 */
library UserOpHelper {
    // Forge cheatcode VM address — same across all chains/tests.
    address internal constant VM_ADDRESS = address(uint160(uint256(keccak256("hevm cheat code"))));

    // -----------------------------------------------------------------------
    // Packing helpers
    // -----------------------------------------------------------------------

    /// @notice Pack two uint128 values into a bytes32 (high128 || low128).
    function packUints(uint128 high, uint128 low) internal pure returns (bytes32) {
        return bytes32((uint256(high) << 128) | uint256(low));
    }

    // -----------------------------------------------------------------------
    // Core API
    // -----------------------------------------------------------------------

    /**
     * @notice Fill a PackedUserOperation with sensible gas defaults.
     * @param sender   The smart account that will execute the operation.
     * @param nonce    The account nonce (as returned by EntryPoint.getNonce).
     * @param callData The encoded call the account should execute.
     * @return userOp  A fully-populated PackedUserOperation ready to be signed.
     */
    function fillUserOp(
        address sender,
        uint256 nonce,
        bytes memory callData
    ) internal pure returns (PackedUserOperation memory userOp) {
        userOp.sender = sender;
        userOp.nonce = nonce;
        userOp.initCode = "";
        userOp.callData = callData;
        // verificationGasLimit = 200_000, callGasLimit = 200_000
        userOp.accountGasLimits = packUints(200_000, 200_000);
        userOp.preVerificationGas = 50_000;
        // maxPriorityFeePerGas = 1 gwei, maxFeePerGas = 2 gwei
        userOp.gasFees = packUints(1e9, 2e9);
        userOp.paymasterAndData = "";
        userOp.signature = "";
    }

    /**
     * @notice Fill a PackedUserOperation with initCode (for account deployment).
     * @param sender      The counterfactual sender address.
     * @param nonce       Typically 0 for first-time deployment.
     * @param callData    Call data executed after deployment.
     * @param initCode    Factory address + encoded factory call.
     * @return userOp     Populated PackedUserOperation.
     */
    function fillUserOpWithInitCode(
        address sender,
        uint256 nonce,
        bytes memory callData,
        bytes memory initCode
    ) internal pure returns (PackedUserOperation memory userOp) {
        userOp = fillUserOp(sender, nonce, callData);
        userOp.initCode = initCode;
    }

    /**
     * @notice Fill a PackedUserOperation with paymasterAndData.
     * @param sender           The smart account.
     * @param nonce            The account nonce.
     * @param callData         Encoded call.
     * @param paymasterAndData Packed paymaster address + gas limits + extra data.
     * @return userOp          Populated PackedUserOperation.
     */
    function fillUserOpWithPaymaster(
        address sender,
        uint256 nonce,
        bytes memory callData,
        bytes memory paymasterAndData
    ) internal pure returns (PackedUserOperation memory userOp) {
        userOp = fillUserOp(sender, nonce, callData);
        userOp.paymasterAndData = paymasterAndData;
    }

    /**
     * @notice Compute the ERC-4337 v0.7 UserOperation hash.
     *
     * Replicates:
     *   keccak256(abi.encode(keccak256(encode(userOp)), entryPoint, chainId))
     *
     * where encode(userOp) mirrors UserOperationLib.encode — it hashes dynamic
     * fields (initCode, callData, paymasterAndData) before ABI-encoding.
     *
     * @param userOp      The user operation (signature field is ignored).
     * @param entryPoint  The EntryPoint contract address.
     * @param chainId     The chain ID (pass block.chainid in tests).
     * @return            The 32-byte hash that the account must sign.
     */
    function getUserOpHash(
        PackedUserOperation memory userOp,
        address entryPoint,
        uint256 chainId
    ) internal pure returns (bytes32) {
        bytes32 innerHash = keccak256(
            abi.encode(
                userOp.sender,
                userOp.nonce,
                keccak256(userOp.initCode),
                keccak256(userOp.callData),
                userOp.accountGasLimits,
                userOp.preVerificationGas,
                userOp.gasFees,
                keccak256(userOp.paymasterAndData)
            )
        );
        return keccak256(abi.encode(innerHash, entryPoint, chainId));
    }

    /**
     * @notice Sign a PackedUserOperation and embed the signature.
     * @param userOp      The user operation to sign (signature field overwritten).
     * @param privateKey  The signer's private key (use a test key, never a real one).
     * @param entryPoint  The EntryPoint contract address.
     * @param chainId     The chain ID.
     * @return            The same userOp with the signature field set.
     */
    function signUserOp(
        PackedUserOperation memory userOp,
        uint256 privateKey,
        address entryPoint,
        uint256 chainId
    ) internal pure returns (PackedUserOperation memory) {
        bytes32 opHash = getUserOpHash(userOp, entryPoint, chainId);
        Vm vm = Vm(VM_ADDRESS);
        (uint8 v, bytes32 r, bytes32 s) = vm.sign(privateKey, opHash);
        userOp.signature = abi.encodePacked(r, s, v);
        return userOp;
    }
}
