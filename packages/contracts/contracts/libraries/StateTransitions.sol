// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import {ProcurementTypes} from "../ProcurementTypes.sol";

/// @title StateTransitions
/// @notice Centralized pure validation for procurement object state transitions.
library StateTransitions {
    function isValidPurchaseRequestTransition(
        ProcurementTypes.PurchaseRequestStatus oldStatus,
        ProcurementTypes.PurchaseRequestStatus newStatus
    ) internal pure returns (bool) {
        if (oldStatus == ProcurementTypes.PurchaseRequestStatus.Draft) {
            return newStatus == ProcurementTypes.PurchaseRequestStatus.Submitted
                || newStatus == ProcurementTypes.PurchaseRequestStatus.Cancelled;
        }
        if (oldStatus == ProcurementTypes.PurchaseRequestStatus.Submitted) {
            return newStatus == ProcurementTypes.PurchaseRequestStatus.Approved
                || newStatus == ProcurementTypes.PurchaseRequestStatus.Rejected;
        }
        if (oldStatus == ProcurementTypes.PurchaseRequestStatus.Approved) {
            return newStatus == ProcurementTypes.PurchaseRequestStatus.ConvertedToRFQ
                || newStatus == ProcurementTypes.PurchaseRequestStatus.Cancelled;
        }
        return false;
    }

    function isValidRFQTransition(
        ProcurementTypes.RFQStatus oldStatus,
        ProcurementTypes.RFQStatus newStatus
    ) internal pure returns (bool) {
        if (oldStatus == ProcurementTypes.RFQStatus.Draft) {
            return newStatus == ProcurementTypes.RFQStatus.Published
                || newStatus == ProcurementTypes.RFQStatus.Cancelled;
        }
        if (oldStatus == ProcurementTypes.RFQStatus.Published) {
            return newStatus == ProcurementTypes.RFQStatus.Closed
                || newStatus == ProcurementTypes.RFQStatus.Cancelled;
        }
        if (oldStatus == ProcurementTypes.RFQStatus.Closed) {
            return newStatus == ProcurementTypes.RFQStatus.Awarded
                || newStatus == ProcurementTypes.RFQStatus.Cancelled;
        }
        return false;
    }

    function isValidQuotationTransition(
        ProcurementTypes.QuotationStatus oldStatus,
        ProcurementTypes.QuotationStatus newStatus
    ) internal pure returns (bool) {
        if (oldStatus == ProcurementTypes.QuotationStatus.Submitted) {
            return newStatus == ProcurementTypes.QuotationStatus.Updated
                || newStatus == ProcurementTypes.QuotationStatus.Awarded
                || newStatus == ProcurementTypes.QuotationStatus.Rejected
                || newStatus == ProcurementTypes.QuotationStatus.Withdrawn;
        }
        if (oldStatus == ProcurementTypes.QuotationStatus.Updated) {
            return newStatus == ProcurementTypes.QuotationStatus.Updated
                || newStatus == ProcurementTypes.QuotationStatus.Awarded
                || newStatus == ProcurementTypes.QuotationStatus.Rejected
                || newStatus == ProcurementTypes.QuotationStatus.Withdrawn;
        }
        return false;
    }

    function isValidPurchaseOrderTransition(
        ProcurementTypes.PurchaseOrderStatus oldStatus,
        ProcurementTypes.PurchaseOrderStatus newStatus
    ) internal pure returns (bool) {
        if (oldStatus == ProcurementTypes.PurchaseOrderStatus.Draft) {
            return newStatus == ProcurementTypes.PurchaseOrderStatus.PendingApproval
                || newStatus == ProcurementTypes.PurchaseOrderStatus.Cancelled;
        }
        if (oldStatus == ProcurementTypes.PurchaseOrderStatus.PendingApproval) {
            return newStatus == ProcurementTypes.PurchaseOrderStatus.Approved
                || newStatus == ProcurementTypes.PurchaseOrderStatus.Cancelled
                || newStatus == ProcurementTypes.PurchaseOrderStatus.Disputed;
        }
        if (oldStatus == ProcurementTypes.PurchaseOrderStatus.Approved) {
            return newStatus == ProcurementTypes.PurchaseOrderStatus.SentToSupplier
                || newStatus == ProcurementTypes.PurchaseOrderStatus.Cancelled
                || newStatus == ProcurementTypes.PurchaseOrderStatus.Disputed;
        }
        if (oldStatus == ProcurementTypes.PurchaseOrderStatus.SentToSupplier) {
            return newStatus == ProcurementTypes.PurchaseOrderStatus.ConfirmedBySupplier
                || newStatus == ProcurementTypes.PurchaseOrderStatus.Cancelled
                || newStatus == ProcurementTypes.PurchaseOrderStatus.Disputed;
        }
        if (oldStatus == ProcurementTypes.PurchaseOrderStatus.ConfirmedBySupplier) {
            return newStatus == ProcurementTypes.PurchaseOrderStatus.PartiallyDelivered
                || newStatus == ProcurementTypes.PurchaseOrderStatus.Delivered
                || newStatus == ProcurementTypes.PurchaseOrderStatus.Cancelled
                || newStatus == ProcurementTypes.PurchaseOrderStatus.Disputed;
        }
        if (oldStatus == ProcurementTypes.PurchaseOrderStatus.PartiallyDelivered) {
            return newStatus == ProcurementTypes.PurchaseOrderStatus.PartiallyDelivered
                || newStatus == ProcurementTypes.PurchaseOrderStatus.Delivered
                || newStatus == ProcurementTypes.PurchaseOrderStatus.Disputed;
        }
        if (oldStatus == ProcurementTypes.PurchaseOrderStatus.Delivered) {
            return newStatus == ProcurementTypes.PurchaseOrderStatus.Inspected
                || newStatus == ProcurementTypes.PurchaseOrderStatus.Disputed;
        }
        if (oldStatus == ProcurementTypes.PurchaseOrderStatus.Inspected) {
            return newStatus == ProcurementTypes.PurchaseOrderStatus.InvoiceApproved
                || newStatus == ProcurementTypes.PurchaseOrderStatus.Disputed;
        }
        if (oldStatus == ProcurementTypes.PurchaseOrderStatus.InvoiceApproved) {
            return newStatus == ProcurementTypes.PurchaseOrderStatus.Completed
                || newStatus == ProcurementTypes.PurchaseOrderStatus.Disputed;
        }
        return false;
    }

    function isValidInvoiceTransition(
        ProcurementTypes.InvoiceStatus oldStatus,
        ProcurementTypes.InvoiceStatus newStatus
    ) internal pure returns (bool) {
        if (oldStatus == ProcurementTypes.InvoiceStatus.Received) {
            return newStatus == ProcurementTypes.InvoiceStatus.UnderReview
                || newStatus == ProcurementTypes.InvoiceStatus.Rejected;
        }
        if (oldStatus == ProcurementTypes.InvoiceStatus.UnderReview) {
            return newStatus == ProcurementTypes.InvoiceStatus.Approved
                || newStatus == ProcurementTypes.InvoiceStatus.Rejected;
        }
        if (oldStatus == ProcurementTypes.InvoiceStatus.Approved) {
            return newStatus == ProcurementTypes.InvoiceStatus.Paid;
        }
        return false;
    }

    function validatePurchaseRequestTransition(
        ProcurementTypes.PurchaseRequestStatus oldStatus,
        ProcurementTypes.PurchaseRequestStatus newStatus
    ) internal pure {
        if (!isValidPurchaseRequestTransition(oldStatus, newStatus)) {
            revert ProcurementTypes.InvalidStateTransition(uint8(oldStatus), uint8(newStatus));
        }
    }

    function validateRFQTransition(
        ProcurementTypes.RFQStatus oldStatus,
        ProcurementTypes.RFQStatus newStatus
    ) internal pure {
        if (!isValidRFQTransition(oldStatus, newStatus)) {
            revert ProcurementTypes.InvalidStateTransition(uint8(oldStatus), uint8(newStatus));
        }
    }

    function validateQuotationTransition(
        ProcurementTypes.QuotationStatus oldStatus,
        ProcurementTypes.QuotationStatus newStatus
    ) internal pure {
        if (!isValidQuotationTransition(oldStatus, newStatus)) {
            revert ProcurementTypes.InvalidStateTransition(uint8(oldStatus), uint8(newStatus));
        }
    }

    function validatePurchaseOrderTransition(
        ProcurementTypes.PurchaseOrderStatus oldStatus,
        ProcurementTypes.PurchaseOrderStatus newStatus
    ) internal pure {
        if (!isValidPurchaseOrderTransition(oldStatus, newStatus)) {
            revert ProcurementTypes.InvalidStateTransition(uint8(oldStatus), uint8(newStatus));
        }
    }

    function validateInvoiceTransition(
        ProcurementTypes.InvoiceStatus oldStatus,
        ProcurementTypes.InvoiceStatus newStatus
    ) internal pure {
        if (!isValidInvoiceTransition(oldStatus, newStatus)) {
            revert ProcurementTypes.InvalidStateTransition(uint8(oldStatus), uint8(newStatus));
        }
    }
}
