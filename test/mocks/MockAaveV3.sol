// SPDX-License-Identifier: MIT
pragma solidity 0.8.26;

import {IERC20Minimal} from "../../src/interfaces/IERC20Minimal.sol";
import {IPoolAddressesProvider} from "../../src/interfaces/IPoolAddressesProvider.sol";

interface IFlashLoanCallback {
    function executeOperation(
        address asset,
        uint256 amount,
        uint256 premium,
        address initiator,
        bytes calldata params
    ) external returns (bool);
}

contract MockPoolAddressesProvider is IPoolAddressesProvider {
    address private pool;

    function setPool(address value) external {
        pool = value;
    }

    function getPool() external view returns (address) {
        return pool;
    }
}

contract MockAaveV3Pool {
    uint256 public premium;

    function setPremium(uint256 value) external {
        premium = value;
    }

    function flashLoanSimple(
        address receiverAddress,
        address asset,
        uint256 amount,
        bytes calldata params,
        uint16
    ) external {
        require(IERC20Minimal(asset).transfer(receiverAddress, amount), "LOAN_TRANSFER");
        require(
            IFlashLoanCallback(receiverAddress).executeOperation(
                asset, amount, premium, receiverAddress, params
            ),
            "CALLBACK"
        );
        require(
            IERC20Minimal(asset).transferFrom(receiverAddress, address(this), amount + premium),
            "REPAYMENT"
        );
    }
}
