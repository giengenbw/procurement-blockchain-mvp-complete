// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;
import {ProcurementTypes} from "../ProcurementTypes.sol";
interface IPurchaseRequestManager {
 function getPurchaseRequest(uint256 id) external view returns (ProcurementTypes.PurchaseRequest memory);
 function markConvertedToRFQ(uint256 id) external;
}
