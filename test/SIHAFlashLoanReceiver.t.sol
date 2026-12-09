// SPDX-License-Identifier: MIT
pragma solidity 0.8.26;

import {SIHAFlashLoanReceiver} from "../src/flashloan/SIHAFlashLoanReceiver.sol";
import {MockERC20} from "./mocks/MockERC20.sol";
import {MockPoolAddressesProvider, MockAaveV3Pool} from "./mocks/MockAaveV3.sol";

contract SIHAFlashLoanReceiverTest {
    MockERC20 private token;
    MockPoolAddressesProvider private provider;
    MockAaveV3Pool private pool;
    SIHAFlashLoanReceiver private receiver;

    function setUp() public {
        token = new MockERC20();
        provider = new MockPoolAddressesProvider();
        pool = new MockAaveV3Pool();
        provider.setPool(address(pool));
        receiver = new SIHAFlashLoanReceiver(address(provider));

        token.mint(address(pool), 1_000 ether);
        token.mint(address(receiver), 0.1 ether);
        pool.setPremium(0.1 ether);
        receiver.setAssetConfig(address(token), true, 100 ether, 100);
    }

    function testRepaysMockFlashLoan() public {
        receiver.requestFlashLoan(address(token), 10 ether);

        require(token.balanceOf(address(pool)) == 1_000.1 ether, "POOL_NOT_REPAID");
        require(token.balanceOf(address(receiver)) == 0, "RECEIVER_BALANCE");
    }

    function testRejectsAmountAboveConfiguredCap() public {
        (bool success,) = address(receiver).call(
            abi.encodeCall(receiver.requestFlashLoan, (address(token), 101 ether))
        );
        require(!success, "CAP_NOT_ENFORCED");
    }

    function testPauseBlocksRequests() public {
        receiver.setPaused(true);
        (bool success,) = address(receiver).call(
            abi.encodeCall(receiver.requestFlashLoan, (address(token), 1 ether))
        );
        require(!success, "PAUSE_NOT_ENFORCED");
    }

    function testRejectsPremiumAboveConfiguredLimit() public {
        pool.setPremium(0.2 ether);
        (bool success,) = address(receiver).call(
            abi.encodeCall(receiver.requestFlashLoan, (address(token), 10 ether))
        );
        require(!success, "PREMIUM_LIMIT_NOT_ENFORCED");
    }
}
