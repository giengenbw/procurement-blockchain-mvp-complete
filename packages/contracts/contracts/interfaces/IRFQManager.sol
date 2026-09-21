// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;
import {ProcurementTypes} from "../ProcurementTypes.sol";
interface IRFQManager {
 function getRFQ(uint256 id) external view returns (ProcurementTypes.RFQ memory);
 function invitedSuppliers(uint256 rfqId,address supplier) external view returns(bool);
 function markAwarded(uint256 rfqId,uint256 quotationId,address supplier) external;
}
