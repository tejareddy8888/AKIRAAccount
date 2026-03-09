// SPDX-License-Identifier: MIT
pragma solidity >=0.8.23;

import "forge-std/Test.sol";
import "@account-abstraction/core/EntryPoint.sol";
import "../mocks/MockERC20.sol";

abstract contract ProjectTestBase is Test {
    EntryPoint internal entryPoint;

    uint256 internal ownerKey     = 0x1234567890123456789012345678901234567890123456789012345678901234;
    uint256 internal guardian1Key = 0xAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA;
    uint256 internal guardian2Key = 0xBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBB;
    uint256 internal guardian3Key = 0xCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC;

    address internal owner;
    address internal guardian1;
    address internal guardian2;
    address internal guardian3;

    MockERC20 internal token;

    address internal beneficiary;

    function setUp() public virtual {
        entryPoint = new EntryPoint();

        owner     = vm.addr(ownerKey);
        guardian1 = vm.addr(guardian1Key);
        guardian2 = vm.addr(guardian2Key);
        guardian3 = vm.addr(guardian3Key);

        token = new MockERC20("Mock Token", "MTK");

        beneficiary = makeAddr("beneficiary");
    }

    function fundAccount(address account, uint256 amount) internal {
        deal(account, amount);
        entryPoint.depositTo{value: amount}(account);
    }
}
