// SPDX-License-Identifier: MIT
pragma solidity 0.8.26;

import {IERC20Minimal} from "../interfaces/IERC20Minimal.sol";
import {IPoolAddressesProvider} from "../interfaces/IPoolAddressesProvider.sol";
import {IAaveV3Pool} from "../interfaces/IAaveV3Pool.sol";

/// @title SIHAFlashLoanReceiver
/// @notice Minimal, owner-operated Aave V3 flash-loan receiver foundation.
/// @dev Deliberately contains no swap strategy or arbitrary external-call facility.
contract SIHAFlashLoanReceiver {
    error Unauthorized();
    error ZeroAddress();
    error InvalidConfiguration();
    error Paused();
    error AssetNotEnabled();
    error AmountExceedsCap();
    error LoanAlreadyActive();
    error InvalidCallback();
    error PremiumExceedsLimit();
    error InsufficientRepaymentBalance();
    error TokenOperationFailed();

    struct AssetConfig {
        bool enabled;
        uint128 maxAmount;
        uint16 maxPremiumBps;
    }

    address public immutable owner;
    IPoolAddressesProvider public immutable addressesProvider;
    bool public paused;
    bool private loanActive;

    address private activeAsset;
    uint256 private activeAmount;

    mapping(address asset => AssetConfig config) public assetConfig;

    event AssetConfigUpdated(
        address indexed asset,
        bool enabled,
        uint128 maxAmount,
        uint16 maxPremiumBps
    );
    event PauseUpdated(bool paused);
    event FlashLoanRequested(address indexed asset, uint256 amount);
    event FlashLoanRepaid(address indexed asset, uint256 amount, uint256 premium);

    modifier onlyOwner() {
        if (msg.sender != owner) revert Unauthorized();
        _;
    }

    constructor(address provider) {
        if (provider == address(0)) revert ZeroAddress();
        owner = msg.sender;
        addressesProvider = IPoolAddressesProvider(provider);
    }

    function setAssetConfig(
        address asset,
        bool enabled,
        uint128 maxAmount,
        uint16 maxPremiumBps
    ) external onlyOwner {
        if (asset == address(0) || maxPremiumBps > 10_000) {
            revert InvalidConfiguration();
        }
        if (enabled && maxAmount == 0) revert InvalidConfiguration();

        assetConfig[asset] = AssetConfig(enabled, maxAmount, maxPremiumBps);
        emit AssetConfigUpdated(asset, enabled, maxAmount, maxPremiumBps);
    }

    function setPaused(bool value) external onlyOwner {
        paused = value;
        emit PauseUpdated(value);
    }

    /// @notice Starts one simple flash loan. The receiver has no strategy execution yet.
    /// @dev The receiver must already hold enough of the asset to cover the premium.
    function requestFlashLoan(address asset, uint256 amount) external onlyOwner {
        if (paused) revert Paused();
        if (loanActive) revert LoanAlreadyActive();

        AssetConfig memory config = assetConfig[asset];
        if (!config.enabled) revert AssetNotEnabled();
        if (amount == 0 || amount > config.maxAmount) revert AmountExceedsCap();

        address pool = addressesProvider.getPool();
        if (pool == address(0)) revert InvalidConfiguration();

        loanActive = true;
        activeAsset = asset;
        activeAmount = amount;

        emit FlashLoanRequested(asset, amount);
        IAaveV3Pool(pool).flashLoanSimple(address(this), asset, amount, bytes(""), 0);

        loanActive = false;
        activeAsset = address(0);
        activeAmount = 0;
    }

    /// @notice Aave V3 callback. Only the currently registered Pool can invoke it.
    function executeOperation(
        address asset,
        uint256 amount,
        uint256 premium,
        address initiator,
        bytes calldata
    ) external returns (bool) {
        if (
            !loanActive || msg.sender != addressesProvider.getPool()
                || initiator != address(this) || asset != activeAsset || amount != activeAmount
        ) {
            revert InvalidCallback();
        }

        AssetConfig memory config = assetConfig[asset];
        if (premium > (amount * config.maxPremiumBps) / 10_000) {
            revert PremiumExceedsLimit();
        }

        uint256 repayment = amount + premium;
        if (IERC20Minimal(asset).balanceOf(address(this)) < repayment) {
            revert InsufficientRepaymentBalance();
        }

        _forceApprove(asset, msg.sender, repayment);
        emit FlashLoanRepaid(asset, amount, premium);
        return true;
    }

    function _forceApprove(address token, address spender, uint256 value) private {
        (bool resetOk, bytes memory resetData) =
            token.call(abi.encodeCall(IERC20Minimal.approve, (spender, 0)));
        if (!resetOk || (resetData.length != 0 && !abi.decode(resetData, (bool)))) {
            revert TokenOperationFailed();
        }

        (bool approveOk, bytes memory approveData) =
            token.call(abi.encodeCall(IERC20Minimal.approve, (spender, value)));
        if (!approveOk || (approveData.length != 0 && !abi.decode(approveData, (bool)))) {
            revert TokenOperationFailed();
        }
    }
}
