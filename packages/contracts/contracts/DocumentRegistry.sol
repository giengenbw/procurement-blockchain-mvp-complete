// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;
import {BaseModule} from "./BaseModule.sol";import {ProcurementTypes} from "./ProcurementTypes.sol";
contract DocumentRegistry is BaseModule {mapping(ProcurementTypes.DocumentObjectType=>mapping(uint256=>bytes32)) private hashes;
 constructor(address a) BaseModule(a){}
 function setDocumentHash(ProcurementTypes.DocumentObjectType kind,uint256 id,bytes32 value) external whenSystemNotPaused {if(id==0) revert ProcurementTypes.ObjectNotFound(id);_nonzero(value,"document");if(!access.authorizedModules(msg.sender)&&!access.hasRole(BUYER_ROLE,msg.sender)&&!access.hasRole(FINANCE_ROLE,msg.sender)&&!access.hasRole(QUALITY_ROLE,msg.sender)) revert ProcurementTypes.UnauthorizedActor(msg.sender);bytes32 old=hashes[kind][id];hashes[kind][id]=value;emit ProcurementTypes.DocumentHashUpdated(kind,id,msg.sender,old,value,uint64(block.timestamp));}
 function verifyDocument(ProcurementTypes.DocumentObjectType kind,uint256 id,bytes32 value) external view returns(bool){return value!=bytes32(0)&&hashes[kind][id]==value;}
 function documentHash(ProcurementTypes.DocumentObjectType kind,uint256 id) external view returns(bytes32){return hashes[kind][id];}
}
