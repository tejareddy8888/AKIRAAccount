// SPDX-License-Identifier: MIT
pragma solidity >=0.8.23;

import {Test} from "forge-std/Test.sol";
import {EntryPoint} from "@account-abstraction/core/EntryPoint.sol";
import {IEntryPoint} from "@account-abstraction/interfaces/IEntryPoint.sol";
import {AkiraAccount} from "../src/AkiraAccount.sol";
import {AkiraAccountFactory} from "../src/AkiraAccountFactory.sol";

contract AkiraAccountFactoryTest is Test {
    EntryPoint internal entryPoint;
    AkiraAccountFactory internal factory;

    address internal owner = makeAddr("owner");
    uint256 internal constant SALT = 0;

    function setUp() public {
        entryPoint = new EntryPoint();
        factory = new AkiraAccountFactory(IEntryPoint(address(entryPoint)));
    }

    /// @notice getAddress should match the actual deployed address.
    function test_getAddress_matchesDeployedAddress() public {
        address predicted = factory.getAddress(owner, SALT);
        AkiraAccount deployed = factory.createAccount(owner, SALT);
        assertEq(predicted, address(deployed), "predicted address mismatch");
    }

    /// @notice Deploying twice returns the same address without reverting.
    function test_createAccount_idempotent() public {
        AkiraAccount first = factory.createAccount(owner, SALT);
        AkiraAccount second = factory.createAccount(owner, SALT);
        assertEq(address(first), address(second), "double-deploy should return same address");
    }

    /// @notice Deployed account has the correct owner.
    function test_createAccount_setsOwner() public {
        AkiraAccount account = factory.createAccount(owner, SALT);
        assertEq(account.owner(), owner, "owner mismatch");
    }

    /// @notice Different owners produce different addresses.
    function test_getAddress_differentOwnersGiveDifferentAddresses() public {
        address owner2 = makeAddr("owner2");
        address addr1 = factory.getAddress(owner, SALT);
        address addr2 = factory.getAddress(owner2, SALT);
        assertNotEq(addr1, addr2, "different owners should have different addresses");
    }

    /// @notice Different salts produce different addresses for the same owner.
    function test_getAddress_differentSaltsGiveDifferentAddresses() public view {
        address addr1 = factory.getAddress(owner, 0);
        address addr2 = factory.getAddress(owner, 1);
        assertNotEq(addr1, addr2, "different salts should have different addresses");
    }

    /// @notice Deployed account has correct entryPoint.
    function test_createAccount_setsEntryPoint() public {
        AkiraAccount account = factory.createAccount(owner, SALT);
        assertEq(account.entryPoint(), address(entryPoint), "entryPoint mismatch");
    }
}
