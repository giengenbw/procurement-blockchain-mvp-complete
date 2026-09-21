# 第 4 步：Solidity 数据模型与状态机

## 1. Solidity 版本选择

MVP 固定使用 `pragma solidity 0.8.24;`，并在 Hardhat 中使用同一编译器版本，避免宽松 pragma 在不同环境产生不同字节码。部署前应重新核对该版本的已知编译器问题和目标 EVM 兼容性。

## 2. 状态机总览

### PurchaseRequest

```text
Draft -> Submitted -> Approved -> ConvertedToRFQ
  |          |           |
  +-> Cancelled          +-> Cancelled
             +-> Rejected
```

- Draft 仅 requester 可编辑、提交或取消。
- Submitted 仅非 requester 的 Approver 可批准或拒绝。
- Approved 仅 Buyer 模块可转为 RFQ，或 requester/Buyer 依据组织规则取消。
- Rejected、ConvertedToRFQ、Cancelled 为终态。

### RFQ

```text
Draft -> Published -> Closed -> Awarded
  |          |          |
  +----------+----------+-> Cancelled
```

- Draft 可邀请供应商，但发布前不能报价。
- Published 可报价或取消。
- Closed 禁止报价，只允许 Awarded 或 Cancelled。
- Awarded、Cancelled 为终态。

### SupplierQuotation

```text
Submitted -> Updated -> Updated ... -> Awarded
     |           |
     +-----------+-> Withdrawn
     +----------------> Rejected
```

用户要求没有给出完整报价状态枚举。为保证“一家供应商一个有效报价”和定标可审计，MVP 增加 `Submitted / Updated / Awarded / Rejected / Withdrawn`。更新并不新建 quotationId。

### PurchaseOrder

```text
Draft -> PendingApproval -> Approved -> SentToSupplier -> ConfirmedBySupplier
  |             |             |                |                 |
  |             +-> Cancelled |                +-> Cancelled     +-> PartiallyDelivered
  |             +-> Disputed  +-> Cancelled                      +-> Delivered
  +-> Cancelled                                              Delivered -> Inspected
                                                                  Inspected -> InvoiceApproved
                                                                  InvoiceApproved -> Completed
```

- `Disputed` 为冻结态，MVP 不提供自动离开路径，必须后续增加争议解决流程或管理员取消。
- `Completed`、`Cancelled` 为终态。
- 订单状态不是交货、检验、发票记录状态的替代品，各记录仍独立保存。

### InvoiceRecord

```text
Received -> UnderReview -> Approved -> Paid
    |            |
    +------------+-> Rejected
```

- Paid、Rejected 为终态。
- `PaymentConfirmed` 仅允许 Approved -> Paid，一次性写入。

## 3. 关键设计取舍

- 业务状态枚举值一经部署不能重新排序，否则 ABI 数值含义改变。
- `createdAt / updatedAt` 使用 `uint64` 足够表示现实业务时间，并减少 struct 存储空间。
- 时间戳仍来源于区块，允许少量出块偏差，不用于随机数。
- 状态校验集中在 library，权限校验仍在 Manager，以避免“合法状态但错误操作者”的漏洞。
- StateTransitions 返回 bool，Manager 在 false 时 revert `InvalidStateTransition`，便于统一 Custom Error。
- DocumentObjectType 明确标识文件所属对象，防止不同 ID 空间发生哈希碰撞式误关联。

## 4. 代码文件

完整代码见：

- `contracts/ProcurementTypes.sol`
- `contracts/StateTransitions.sol`

这些文件是步骤 4 的可编译领域模型。完整 Manager 实现属于第 5 步。
