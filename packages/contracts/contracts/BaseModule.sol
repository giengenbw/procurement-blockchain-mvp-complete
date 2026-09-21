// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;
import {IProcurementAccessControl} from "./interfaces/IProcurementAccessControl.sol";
import {ProcurementTypes} from "./ProcurementTypes.sol";
abstract contract BaseModule {
 IProcurementAccessControl public immutable access;
 bytes32 internal constant REQUESTER_ROLE=keccak256("REQUESTER_ROLE");
 bytes32 internal constant BUYER_ROLE=keccak256("BUYER_ROLE");
 bytes32 internal constant APPROVER_ROLE=keccak256("APPROVER_ROLE");
 bytes32 internal constant SUPPLIER_ROLE=keccak256("SUPPLIER_ROLE");
 bytes32 internal constant QUALITY_ROLE=keccak256("QUALITY_ROLE");
 bytes32 internal constant FINANCE_ROLE=keccak256("FINANCE_ROLE");
 constructor(address accessAddress){if(accessAddress==address(0)) revert ProcurementTypes.ZeroAddress(); access=IProcurementAccessControl(accessAddress);}
 modifier onlyRole(bytes32 role){if(!access.hasRole(role,msg.sender)) revert ProcurementTypes.UnauthorizedActor(msg.sender);_;}
 modifier whenSystemNotPaused(){if(access.paused()) revert ProcurementTypes.UnauthorizedActor(msg.sender);_;}
 modifier onlyModule(){if(!access.authorizedModules(msg.sender)) revert ProcurementTypes.UnauthorizedActor(msg.sender);_;}
 function _nonzero(bytes32 value,bytes32 field) internal pure {if(value==bytes32(0)) revert ProcurementTypes.EmptyHash(field);}
 function _currency(bytes3 c) internal pure {for(uint256 i;i<3;i++){bytes1 x=c[i];if(x<0x41||x>0x5a) revert ProcurementTypes.InvalidCurrency(c);}}
}
