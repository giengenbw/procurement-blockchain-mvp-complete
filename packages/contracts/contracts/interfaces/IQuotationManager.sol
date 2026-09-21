// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;
import {ProcurementTypes} from "../ProcurementTypes.sol";
interface IQuotationManager {
 function getQuotation(uint256 id) external view returns (ProcurementTypes.SupplierQuotation memory);
 function markAwarded(uint256 id) external;
}
