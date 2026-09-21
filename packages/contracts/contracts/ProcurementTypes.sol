// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

/// @title ProcurementTypes
/// @notice Shared domain types, errors, and events for the procurement MVP.
library ProcurementTypes {
    uint256 internal constant MAX_SUPPLIERS_PER_BATCH = 50;

    enum PurchaseRequestStatus {
        Draft,
        Submitted,
        Approved,
        Rejected,
        ConvertedToRFQ,
        Cancelled
    }

    enum RFQStatus {
        Draft,
        Published,
        Closed,
        Awarded,
        Cancelled
    }

    enum QuotationStatus {
        Submitted,
        Updated,
        Awarded,
        Rejected,
        Withdrawn
    }

    enum PurchaseOrderStatus {
        Draft,
        PendingApproval,
        Approved,
        SentToSupplier,
        ConfirmedBySupplier,
        PartiallyDelivered,
        Delivered,
        Inspected,
        InvoiceApproved,
        Completed,
        Cancelled,
        Disputed
    }

    enum InspectionResult {
        Pending,
        Accepted,
        PartiallyAccepted,
        Rejected
    }

    enum InvoiceStatus {
        Received,
        UnderReview,
        Approved,
        Rejected,
        Paid
    }

    enum DocumentObjectType {
        PurchaseRequest,
        RFQ,
        Quotation,
        PurchaseOrder,
        Delivery,
        Inspection,
        Invoice
    }

    struct PurchaseRequest {
        uint256 requestId;
        address requester;
        bytes32 materialReferenceHash;
        uint256 quantity;
        uint256 estimatedAmount;
        bytes3 currency;
        bytes32 departmentHash;
        uint64 requiredDeliveryDate;
        bytes32 documentHash;
        bytes32 externalReferenceHash;
        uint64 createdAt;
        uint64 updatedAt;
        PurchaseRequestStatus status;
    }

    struct RFQ {
        uint256 rfqId;
        uint256 purchaseRequestId;
        address buyer;
        uint64 quotationDeadline;
        uint32 supplierCount;
        bytes32 documentHash;
        bytes32 externalReferenceHash;
        uint64 createdAt;
        RFQStatus status;
    }

    struct SupplierQuotation {
        uint256 quotationId;
        uint256 rfqId;
        address supplier;
        uint256 unitPrice;
        uint256 quantity;
        uint256 totalAmount;
        bytes3 currency;
        uint64 promisedDeliveryDate;
        bytes32 quotationDocumentHash;
        bytes32 externalReferenceHash;
        uint64 submittedAt;
        uint64 updatedAt;
        QuotationStatus status;
    }

    struct PurchaseOrder {
        uint256 orderId;
        uint256 rfqId;
        uint256 purchaseRequestId;
        uint256 quotationId;
        address buyer;
        address supplier;
        bytes32 orderNumberHash;
        uint256 orderedQuantity;
        uint256 totalAmount;
        bytes3 currency;
        uint64 deliveryDate;
        bytes32 incotermHash;
        bytes32 documentHash;
        bytes32 externalReferenceHash;
        uint64 createdAt;
        uint64 updatedAt;
        PurchaseOrderStatus status;
    }

    struct DeliveryRecord {
        uint256 deliveryId;
        uint256 orderId;
        uint256 deliveredQuantity;
        bytes32 deliveryNoteHash;
        bytes32 goodsReceiptReferenceHash;
        bytes32 externalReferenceHash;
        uint64 deliveredAt;
        address recordedBy;
    }

    struct InspectionRecord {
        uint256 inspectionId;
        uint256 orderId;
        uint256 deliveryId;
        address inspector;
        uint256 acceptedQuantity;
        uint256 rejectedQuantity;
        bytes32 inspectionReportHash;
        bytes32 externalReferenceHash;
        uint64 inspectedAt;
        InspectionResult result;
    }

    struct InvoiceRecord {
        uint256 invoiceId;
        uint256 orderId;
        bytes32 invoiceNumberHash;
        uint256 invoiceAmount;
        bytes3 currency;
        bytes32 invoiceDocumentHash;
        bytes32 externalReferenceHash;
        uint64 receivedAt;
        uint64 approvedAt;
        address approvedBy;
        InvoiceStatus status;
    }

    error ZeroAddress();
    error ZeroQuantity();
    error ZeroAmount();
    error EmptyHash(bytes32 fieldName);
    error InvalidCurrency(bytes3 currency);
    error InvalidDate(uint64 suppliedDate, uint64 minimumDate);
    error ObjectNotFound(uint256 objectId);
    error ObjectAlreadyExists(uint256 objectId);
    error UnauthorizedActor(address actor);
    error SelfApprovalNotAllowed(address actor, uint256 objectId);
    error InvalidStateTransition(uint8 oldStatus, uint8 newStatus);
    error TerminalState(uint8 status);
    error SupplierNotInvited(uint256 rfqId, address supplier);
    error SupplierRoleRequired(address supplier);
    error QuotationDeadlinePassed(uint256 rfqId, uint64 deadline, uint64 currentTime);
    error QuotationDeadlineNotReached(uint256 rfqId, uint64 deadline, uint64 currentTime);
    error QuotationOwnerMismatch(uint256 quotationId, address expected, address actual);
    error ActiveQuotationAlreadyExists(uint256 rfqId, address supplier, uint256 quotationId);
    error SupplierCountLimitExceeded(uint256 supplied, uint256 maximum);
    error OrderTermsLocked(uint256 orderId);
    error OrderSupplierMismatch(uint256 orderId, address expected, address actual);
    error DeliveryExceedsOrderedQuantity(uint256 orderId, uint256 attemptedTotal, uint256 orderedQuantity);
    error InspectionExceedsDeliveryQuantity(uint256 deliveryId, uint256 inspectedTotal, uint256 deliveredQuantity);
    error InspectionRequired(uint256 orderId);
    error InvoiceCurrencyMismatch(uint256 orderId, bytes3 orderCurrency, bytes3 invoiceCurrency);
    error InvoiceAmountExceedsOrder(uint256 orderId, uint256 attemptedTotal, uint256 orderAmount);
    error PaymentAlreadyConfirmed(uint256 invoiceId);
    error DocumentHashMismatch(bytes32 expected, bytes32 supplied);
    error AlreadyPaused();
    error NotPaused();

    event PurchaseRequestCreated(
        uint256 indexed requestId,
        address indexed requester,
        PurchaseRequestStatus status,
        uint64 timestamp
    );
    event PurchaseRequestSubmitted(
        uint256 indexed requestId,
        address indexed operator,
        PurchaseRequestStatus status,
        uint64 timestamp
    );
    event PurchaseRequestApproved(
        uint256 indexed requestId,
        address indexed approver,
        PurchaseRequestStatus status,
        uint64 timestamp
    );
    event PurchaseRequestRejected(
        uint256 indexed requestId,
        address indexed approver,
        bytes32 reasonHash,
        PurchaseRequestStatus status,
        uint64 timestamp
    );
    event RFQCreated(
        uint256 indexed rfqId,
        uint256 indexed purchaseRequestId,
        address indexed buyer,
        RFQStatus status,
        uint64 timestamp
    );
    event SupplierInvited(
        uint256 indexed rfqId,
        address indexed supplier,
        address indexed operator,
        uint64 timestamp
    );
    event QuotationSubmitted(
        uint256 indexed quotationId,
        uint256 indexed rfqId,
        address indexed supplier,
        uint256 totalAmount,
        bytes3 currency,
        QuotationStatus status,
        uint64 timestamp
    );
    event QuotationUpdated(
        uint256 indexed quotationId,
        uint256 indexed rfqId,
        address indexed supplier,
        uint256 totalAmount,
        bytes3 currency,
        QuotationStatus status,
        uint64 timestamp
    );
    event RFQClosed(
        uint256 indexed rfqId,
        uint256 indexed purchaseRequestId,
        address indexed operator,
        RFQStatus status,
        uint64 timestamp
    );
    event QuotationAwarded(
        uint256 indexed rfqId,
        uint256 indexed quotationId,
        address indexed operator,
        address supplier,
        uint64 timestamp
    );
    event PurchaseOrderCreated(
        uint256 indexed orderId,
        uint256 indexed rfqId,
        uint256 indexed purchaseRequestId,
        address operator,
        PurchaseOrderStatus status,
        uint64 timestamp
    );
    event PurchaseOrderSubmitted(
        uint256 indexed orderId,
        uint256 indexed purchaseRequestId,
        address indexed operator,
        PurchaseOrderStatus status,
        uint64 timestamp
    );
    event PurchaseOrderApproved(
        uint256 indexed orderId,
        uint256 indexed purchaseRequestId,
        address indexed approver,
        PurchaseOrderStatus status,
        uint64 timestamp
    );
    event PurchaseOrderSent(
        uint256 indexed orderId,
        uint256 indexed purchaseRequestId,
        address indexed operator,
        address supplier,
        PurchaseOrderStatus status,
        uint64 timestamp
    );
    event PurchaseOrderConfirmed(
        uint256 indexed orderId,
        uint256 indexed purchaseRequestId,
        address indexed supplier,
        PurchaseOrderStatus status,
        uint64 timestamp
    );
    event DeliveryRecorded(
        uint256 indexed deliveryId,
        uint256 indexed orderId,
        address indexed operator,
        uint256 deliveredQuantity,
        PurchaseOrderStatus orderStatus,
        uint64 timestamp
    );
    event InspectionRecorded(
        uint256 indexed inspectionId,
        uint256 indexed orderId,
        uint256 indexed deliveryId,
        address inspector,
        InspectionResult result,
        uint64 timestamp
    );
    event InvoiceRecorded(
        uint256 indexed invoiceId,
        uint256 indexed orderId,
        address indexed operator,
        uint256 invoiceAmount,
        InvoiceStatus status,
        uint64 timestamp
    );
    event InvoiceApproved(
        uint256 indexed invoiceId,
        uint256 indexed orderId,
        address indexed approver,
        InvoiceStatus status,
        uint64 timestamp
    );
    event PaymentConfirmed(
        uint256 indexed invoiceId,
        uint256 indexed orderId,
        address indexed operator,
        InvoiceStatus status,
        uint64 timestamp
    );
    event PurchaseOrderCompleted(
        uint256 indexed orderId,
        uint256 indexed purchaseRequestId,
        address indexed operator,
        PurchaseOrderStatus status,
        uint64 timestamp
    );
    event PurchaseOrderCancelled(
        uint256 indexed orderId,
        uint256 indexed purchaseRequestId,
        address indexed operator,
        bytes32 reasonHash,
        PurchaseOrderStatus status,
        uint64 timestamp
    );
    event DisputeOpened(
        uint256 indexed orderId,
        uint256 indexed purchaseRequestId,
        address indexed operator,
        bytes32 reasonHash,
        PurchaseOrderStatus status,
        uint64 timestamp
    );
    event DocumentHashUpdated(
        DocumentObjectType indexed objectType,
        uint256 indexed objectId,
        address indexed operator,
        bytes32 oldHash,
        bytes32 newHash,
        uint64 timestamp
    );
    event InvoiceApprovalPolicyUpdated(
        bool allowBeforeInspection,
        address indexed operator,
        uint64 timestamp
    );
    event ModuleAuthorizationChanged(
        address indexed module,
        bool authorized,
        address indexed operator,
        uint64 timestamp
    );
}
