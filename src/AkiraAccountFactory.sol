// SPDX-License-Identifier: MIT
pragma solidity >=0.8.23;

import {AkiraAccount} from "./AkiraAccount.sol";
import {IEntryPoint} from "@account-abstraction/interfaces/IEntryPoint.sol";

/**
 * @title AkiraAccountFactory
 * @notice Deploys AkiraAccount instances at deterministic addresses using CREATE2.
 *         Anyone can predict an account address before deployment via `getAddress`,
 *         and deploy on demand via `createAccount`.
 */
contract AkiraAccountFactory {
    IEntryPoint public immutable entryPoint;

    constructor(IEntryPoint _entryPoint) {
        entryPoint = _entryPoint;
    }

    /**
     * @notice Deploy a new AkiraAccount for `owner` with the given `salt`.
     *         If the account already exists at the predicted address, returns it without reverting.
     * @param owner  The owner EOA address.
     * @param salt   Arbitrary value for CREATE2 uniqueness.
     * @return account The deployed (or existing) AkiraAccount.
     */
    function createAccount(address owner, uint256 salt) external returns (AkiraAccount account) {
        address predicted = getAddress(owner, salt);

        // If already deployed, return it.
        uint256 codeSize;
        assembly {
            codeSize := extcodesize(predicted)
        }
        if (codeSize > 0) {
            return AkiraAccount(payable(predicted));
        }

        // Deploy via CREATE2 using the same bytecode + constructor args as getAddress.
        bytes32 create2Salt = _salt(owner, salt);
        account = new AkiraAccount{salt: create2Salt}(address(entryPoint), owner);
    }

    /**
     * @notice Compute the deterministic address for an AkiraAccount without deploying it.
     * @param owner  The owner EOA address.
     * @param salt   Arbitrary value for CREATE2 uniqueness.
     * @return The predicted address.
     */
    function getAddress(address owner, uint256 salt) public view returns (address) {
        bytes32 create2Salt = _salt(owner, salt);
        bytes32 initCodeHash = keccak256(
            abi.encodePacked(
                type(AkiraAccount).creationCode,
                abi.encode(address(entryPoint), owner)
            )
        );
        return address(
            uint160(
                uint256(
                    keccak256(
                        abi.encodePacked(
                            bytes1(0xff),
                            address(this),
                            create2Salt,
                            initCodeHash
                        )
                    )
                )
            )
        );
    }

    /// @dev Combine owner and salt into a single bytes32 for CREATE2.
    function _salt(address owner, uint256 salt) internal pure returns (bytes32) {
        return keccak256(abi.encodePacked(owner, salt));
    }
}
