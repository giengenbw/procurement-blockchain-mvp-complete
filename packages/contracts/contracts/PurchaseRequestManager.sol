// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;
import {BaseModule} from "./BaseModule.sol";
import {ProcurementTypes} from "./ProcurementTypes.sol";
import {StateTransitions} from "./libraries/StateTransitions.sol";
contract PurchaseRequestManager is BaseModule {
 uint256 public nextRequestId=1; mapping(uint256=>ProcurementTypes.PurchaseRequest) private items;
 constructor(address a) BaseModule(a){}
 /// @notice Create a draft purchase request.
 function createPurchaseRequest(bytes32 material,uint256 qty,uint256 amount,bytes3 curr,bytes32 dept,uint64 required,bytes32 doc,bytes32 ext) external onlyRole(REQUESTER_ROLE) whenSystemNotPaused returns(uint256 id){
  if(qty==0) revert ProcurementTypes.ZeroQuantity(); if(amount==0) revert ProcurementTypes.ZeroAmount(); _currency(curr); _nonzero(material,"material");_nonzero(dept,"department");_nonzero(doc,"document");_nonzero(ext,"external"); if(required<=block.timestamp) revert ProcurementTypes.InvalidDate(required,uint64(block.timestamp+1));
  id=nextRequestId++; uint64 now_=uint64(block.timestamp); items[id]=ProcurementTypes.PurchaseRequest(id,msg.sender,material,qty,amount,curr,dept,required,doc,ext,now_,now_,ProcurementTypes.PurchaseRequestStatus.Draft); emit ProcurementTypes.PurchaseRequestCreated(id,msg.sender,ProcurementTypes.PurchaseRequestStatus.Draft,now_);
 }
 /// @notice Submit caller-owned draft.
 function submit(uint256 id) external whenSystemNotPaused {ProcurementTypes.PurchaseRequest storage x=_get(id);if(x.requester!=msg.sender) revert ProcurementTypes.UnauthorizedActor(msg.sender);_move(x,ProcurementTypes.PurchaseRequestStatus.Submitted);emit ProcurementTypes.PurchaseRequestSubmitted(id,msg.sender,x.status,x.updatedAt);}
 /// @notice Approve a submitted request; requester cannot approve self.
 function approve(uint256 id) external onlyRole(APPROVER_ROLE) whenSystemNotPaused {ProcurementTypes.PurchaseRequest storage x=_get(id);if(x.requester==msg.sender) revert ProcurementTypes.SelfApprovalNotAllowed(msg.sender,id);_move(x,ProcurementTypes.PurchaseRequestStatus.Approved);emit ProcurementTypes.PurchaseRequestApproved(id,msg.sender,x.status,x.updatedAt);}
 /// @notice Reject a submitted request with non-empty reason hash.
 function reject(uint256 id,bytes32 reason) external onlyRole(APPROVER_ROLE) whenSystemNotPaused { _nonzero(reason,"reason");ProcurementTypes.PurchaseRequest storage x=_get(id);if(x.requester==msg.sender) revert ProcurementTypes.SelfApprovalNotAllowed(msg.sender,id);_move(x,ProcurementTypes.PurchaseRequestStatus.Rejected);emit ProcurementTypes.PurchaseRequestRejected(id,msg.sender,reason,x.status,x.updatedAt);}
 function cancel(uint256 id,bytes32 reason) external whenSystemNotPaused {_nonzero(reason,"reason");ProcurementTypes.PurchaseRequest storage x=_get(id);if(x.requester!=msg.sender&&!access.hasRole(BUYER_ROLE,msg.sender)) revert ProcurementTypes.UnauthorizedActor(msg.sender);_move(x,ProcurementTypes.PurchaseRequestStatus.Cancelled);}
 function markConvertedToRFQ(uint256 id) external onlyModule whenSystemNotPaused {_move(_get(id),ProcurementTypes.PurchaseRequestStatus.ConvertedToRFQ);}
 function getPurchaseRequest(uint256 id) external view returns(ProcurementTypes.PurchaseRequest memory){if(items[id].requestId==0) revert ProcurementTypes.ObjectNotFound(id);return items[id];}
 function _get(uint256 id) internal view returns(ProcurementTypes.PurchaseRequest storage x){x=items[id];if(x.requestId==0) revert ProcurementTypes.ObjectNotFound(id);}
 function _move(ProcurementTypes.PurchaseRequest storage x,ProcurementTypes.PurchaseRequestStatus n) internal {StateTransitions.validatePurchaseRequestTransition(x.status,n);x.status=n;x.updatedAt=uint64(block.timestamp);}
}
