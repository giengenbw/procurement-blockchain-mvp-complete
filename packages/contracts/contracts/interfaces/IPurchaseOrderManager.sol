// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;
import {ProcurementTypes} from "../ProcurementTypes.sol";
interface IPurchaseOrderManager {
 function getPurchaseOrder(uint256 id) external view returns (ProcurementTypes.PurchaseOrder memory);
 function recordDeliveryProgress(uint256 id,uint256 cumulative) external;
 function markInspected(uint256 id) external;
 function markInvoiceApproved(uint256 id) external;
 function markPaid(uint256 id) external;
}
