// SPDX-License-Identifier: MIT
pragma solidity >=0.8.23;

import "./TestBase.sol";

contract TestBaseTest is ProjectTestBase {
    function test_setUp_noErrors() public pure {
        // Simply calling this verifies setUp() completed without reverting
        assertTrue(true);
    }

    function test_entryPoint_nonZero() public view {
        assertTrue(address(entryPoint) != address(0), "entryPoint should be non-zero");
    }

    function test_owner_nonZero() public view {
        assertTrue(owner != address(0), "owner should be non-zero");
    }

    function test_guardian1_nonZero() public view {
        assertTrue(guardian1 != address(0), "guardian1 should be non-zero");
    }

    function test_guardian2_nonZero() public view {
        assertTrue(guardian2 != address(0), "guardian2 should be non-zero");
    }

    function test_guardian3_nonZero() public view {
        assertTrue(guardian3 != address(0), "guardian3 should be non-zero");
    }

    function test_token_nonZero() public view {
        assertTrue(address(token) != address(0), "token should be non-zero");
    }

    function test_beneficiary_isSet() public view {
        assertTrue(beneficiary != address(0), "beneficiary should be set");
    }

    function test_allAddresses_nonZero() public view {
        assertNotEq(address(entryPoint), address(0), "entryPoint");
        assertNotEq(owner,     address(0), "owner");
        assertNotEq(guardian1, address(0), "guardian1");
        assertNotEq(guardian2, address(0), "guardian2");
        assertNotEq(guardian3, address(0), "guardian3");
        assertNotEq(address(token), address(0), "token");
        assertNotEq(beneficiary, address(0), "beneficiary");
    }
}
