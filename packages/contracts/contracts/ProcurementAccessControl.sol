// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;
import {AccessControl} from "@openzeppelin/contracts/access/AccessControl.sol";
import {Pausable} from "@openzeppelin/contracts/utils/Pausable.sol";
import {ProcurementTypes} from "./ProcurementTypes.sol";
/// @title ProcurementAccessControl
/// @notice Central role, pause, module and invoice-policy authority.
contract ProcurementAccessControl is AccessControl, Pausable {
 bytes32 public constant REQUESTER_ROLE=keccak256("REQUESTER_ROLE");
 bytes32 public constant BUYER_ROLE=keccak256("BUYER_ROLE");
 bytes32 public constant APPROVER_ROLE=keccak256("APPROVER_ROLE");
 bytes32 public constant SUPPLIER_ROLE=keccak256("SUPPLIER_ROLE");
 bytes32 public constant QUALITY_ROLE=keccak256("QUALITY_ROLE");
 bytes32 public constant FINANCE_ROLE=keccak256("FINANCE_ROLE");
 bytes32 public constant AUDITOR_ROLE=keccak256("AUDITOR_ROLE");
 mapping(address=>bool) public authorizedModules;
 bool public allowInvoiceApprovalBeforeInspection;
 constructor(address admin){if(admin==address(0)) revert ProcurementTypes.ZeroAddress(); _grantRole(DEFAULT_ADMIN_ROLE,admin);}
 /// @notice Pause all module writes.
 function pause() external onlyRole(DEFAULT_ADMIN_ROLE){_pause();}
 /// @notice Resume module writes.
 function unpause() external onlyRole(DEFAULT_ADMIN_ROLE){_unpause();}
 /// @notice Authorize or revoke a manager contract.
 function setModule(address module,bool allowed) external onlyRole(DEFAULT_ADMIN_ROLE){if(module==address(0)) revert ProcurementTypes.ZeroAddress();authorizedModules[module]=allowed;emit ProcurementTypes.ModuleAuthorizationChanged(module,allowed,msg.sender,uint64(block.timestamp));}
 /// @notice Configure exceptional invoice approval before inspection.
 function setInvoiceApprovalPolicy(bool allowed) external onlyRole(DEFAULT_ADMIN_ROLE){allowInvoiceApprovalBeforeInspection=allowed;emit ProcurementTypes.InvoiceApprovalPolicyUpdated(allowed,msg.sender,uint64(block.timestamp));}
}
