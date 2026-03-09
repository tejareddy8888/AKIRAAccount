// SPDX-License-Identifier: MIT
pragma solidity >=0.8.23;

import {IAccount} from "@account-abstraction/interfaces/IAccount.sol";
import {IEntryPoint} from "@account-abstraction/interfaces/IEntryPoint.sol";
import {PackedUserOperation} from "@account-abstraction/interfaces/PackedUserOperation.sol";
import {ECDSA} from "@openzeppelin/contracts/utils/cryptography/ECDSA.sol";

/**
 * @title AkiraAccount
 * @notice Minimal ERC-4337 smart account with ECDSA owner validation (v0.7 PackedUserOperation).
 */
contract AkiraAccount is IAccount {
    using ECDSA for bytes32;

    uint256 private constant SIG_VALIDATION_SUCCESS = 0;
    uint256 private constant SIG_VALIDATION_FAILED = 1;

    address public immutable entryPoint;
    address public immutable owner;

    error OnlyEntryPointOrSelf();

    constructor(address _entryPoint, address _owner) {
        entryPoint = _entryPoint;
        owner = _owner;
    }

    receive() external payable {}

    modifier onlyEntryPointOrSelf() {
        if (msg.sender != entryPoint && msg.sender != address(this)) {
            revert OnlyEntryPointOrSelf();
        }
        _;
    }

    /**
     * @inheritdoc IAccount
     * @dev Validates the signature over userOpHash using ECDSA recovery.
     *      Returns SIG_VALIDATION_SUCCESS (0) if the recovered signer matches owner,
     *      SIG_VALIDATION_FAILED (1) otherwise.
     */
    function validateUserOp(
        PackedUserOperation calldata userOp,
        bytes32 userOpHash,
        uint256 missingAccountFunds
    ) external override returns (uint256 validationData) {
        // Pay prefund to EntryPoint if required
        if (missingAccountFunds > 0) {
            (bool success,) = payable(msg.sender).call{value: missingAccountFunds}("");
            (success); // silence unused-var warning; EntryPoint ignores failures here
        }

        // Recover signer from the raw userOpHash (no EIP-191 prefix).
        // ERC-4337 accounts sign the raw EntryPoint-supplied hash.
        address recovered = ECDSA.recover(userOpHash, userOp.signature);

        if (recovered == owner) {
            return SIG_VALIDATION_SUCCESS;
        }
        return SIG_VALIDATION_FAILED;
    }

    /**
     * @notice Execute an arbitrary call. Callable only by the EntryPoint or this contract.
     * @param dest    Target address.
     * @param value   ETH value to forward.
     * @param data    Call data.
     */
    function execute(
        address dest,
        uint256 value,
        bytes calldata data
    ) external onlyEntryPointOrSelf {
        (bool success, bytes memory result) = dest.call{value: value}(data);
        if (!success) {
            assembly {
                revert(add(result, 32), mload(result))
            }
        }
    }
}
