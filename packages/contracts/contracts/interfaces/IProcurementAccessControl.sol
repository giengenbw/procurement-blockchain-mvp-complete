// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;
interface IProcurementAccessControl {
    function hasRole(bytes32 role, address account) external view returns (bool);
    function paused() external view returns (bool);
    function authorizedModules(address module) external view returns (bool);
}
