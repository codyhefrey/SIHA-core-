// SPDX-License-Identifier: MIT
pragma solidity 0.8.26;

interface IPoolAddressesProvider {
    function getPool() external view returns (address);
}
