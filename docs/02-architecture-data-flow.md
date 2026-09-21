# 第 2 步：系统架构与数据流

## 1. 逻辑架构

```mermaid
flowchart LR
  U[企业用户 / 供应商] -->|JWT + REST| FE[React + Vite]
  U -->|钱包签名| FE
  FE -->|读取链下详情| API[NestJS API]
  FE -->|ethers.js 交易| RPC[EVM RPC]
  RPC --> AC[Access Control]
  RPC --> PR[Purchase Request]
  RPC --> R[RFQ]
  RPC --> Q[Quotation]
  RPC --> PO[Purchase Order]
  RPC --> D[Delivery]
  RPC --> I[Inspection]
  RPC --> IV[Invoice]
  RPC --> DR[Document Registry]
  AC --> PR
  AC --> R
  AC --> Q
  AC --> PO
  AC --> D
  AC --> I
  AC --> IV
  AC --> DR
  RPC -->|Events| IDX[Event Indexer]
  IDX --> DB[(PostgreSQL)]
  API --> DB
  API --> SP[SharePoint / DMS / IPFS]
  API --> SAP[SAP / QMS / Logistics]
  REC[Reconciliation Worker] --> DB
  REC -->|eth_call| RPC
```

## 2. 合约拆分策略

### 2.1 MVP 采用“共享权限 + 分域 Manager”

`ProcurementAccessControl` 是唯一角色来源。每个业务 Manager 保存自己的对象并通过只读接口验证前序对象。需要反向更新父对象时，采用两种方式之一：

1. 首选：父 Manager 向获授权的模块暴露窄接口，例如 `markConvertedToRFQ(requestId)`；
2. 备选：仅发 Event，由后端投影，不改变父对象状态。此方案会削弱链上状态完整性，因此只用于派生信息。

生产代码应避免任意 Manager 地址可替换。模块地址变更只允许 admin，多签执行，并触发 `ModuleAuthorizationChanged`。

### 2.2 不使用 ReentrancyGuard 的默认理由

步骤 1 至 4 的业务模型没有 ETH、Token 转账，也不调用不可信供应商合约。跨 Manager 调用后续将保持“验证 -> 本地状态更新 -> 受信任模块调用”的 Checks-Effects-Interactions 顺序。只有未来增加外部资产转移或任意回调时才引入 ReentrancyGuard，避免把它当作无条件装饰器。

## 3. 数据所有权

### 链上权威字段

- 对象 ID、父对象 ID；
- 创建或操作钱包地址；
- 当前状态；
- 创建和更新时间；
- 数量、必要金额、币种；
- 供应商钱包；
- 文件和外部引用哈希；
- Event 审计轨迹。

### PostgreSQL 权威字段

- 描述、备注、业务展示编号；
- 供应商主数据和联系人；
- 物料文本、成本中心、部门名称；
- 完整报价明细、税务、付款条件；
- SharePoint/DMS URL 与 ACL；
- JWT 用户、SSO 映射；
- Event 投影、检索索引和报表。

## 4. 端到端数据流

### 4.1 创建采购申请

1. 前端计算文件 SHA-256；
2. 后端创建链下草稿，返回随机 UUID；
3. 前端将 UUID 规范化后哈希为 externalReferenceHash；
4. 用户钱包调用 `createPurchaseRequest`；
5. 钱包显示目标合约、网络和交易摘要；
6. 合约校验角色、数量、金额、币种、日期和哈希；
7. 合约保存最小链上结构并发出 `PurchaseRequestCreated`；
8. Indexer 等待规定确认数后幂等入库；
9. API 将链上 requestId 与链下 UUID 绑定。

### 4.2 询价与报价

1. Buyer 从 Approved PR 创建 RFQ；
2. RFQ Manager 调用 PR 窄接口标记 ConvertedToRFQ；
3. Buyer 分批邀请最多 50 个供应商；
4. Supplier 钱包提交或更新报价；
5. 合约不保存其他供应商私有可见性承诺，因为公链无法保证；
6. Buyer 在截止后或主动截止时关闭 RFQ；
7. Buyer 选择有效 quotation，RFQ 变为 Awarded；
8. PO 草稿引用中标 quotation 的 supplier、amount、currency、quantity。

### 4.3 订单到关闭

1. Buyer 提交 Draft PO 审批；
2. 非 buyer 的 Approver 批准；
3. Buyer 发送给指定 supplier；
4. 指定 Supplier 确认；
5. Supplier 或 Buyer 登记交货；
6. Quality 对 delivery 登记检验；
7. Finance 登记发票；
8. Inspected 后批准发票，除非治理配置允许例外；
9. Finance 确认 Paid；
10. Buyer 或 Finance 完成订单，状态进入 Completed 终态。

## 5. Event 同步与重组处理

- 唯一键：`chainId + contractAddress + transactionHash + logIndex`。
- 保存：blockNumber、blockHash、transactionHash、transactionIndex、logIndex、eventName、decodedPayload、removed。
- 仅处理配置确认数以前的“候选事件”，达到确认数后才标记 confirmed。
- 每轮启动从 `lastFinalizedBlock - reorgLookback` 重扫。
- 若同一 blockNumber 的 blockHash 改变，回滚相应投影并按新主链重放。
- 每日运行 reconciliation：使用 getter 比较链上当前状态与 DB 投影。
- Event 是历史来源，getter 是当前状态校验来源。

## 6. 身份模型

- 企业用户先通过 SSO/OIDC 登录并取得 JWT；
- 用户在受保护页面签署一次 nonce，后端绑定 `userId <-> walletAddress`；
- JWT 决定链下页面和数据访问；
- AccessControl 决定链上交易能否成功；
- 两套授权均必须通过，不能用 JWT 替代链上角色；
- AUDITOR_ROLE 不提供任何写函数，仅允许读取。实际上公链读取不可限制，因此该角色主要用于应用层审计视图和导出权限。

## 7. 文件哈希流程

- 浏览器使用 Web Crypto API 或后端流式 SHA-256；
- 哈希输入必须是原始文件字节，不是文件名；
- 文件修改一个字节就产生不同哈希；
- DMS 保存文件、版本、权限和 retention；
- DocumentRegistry 保存对象类型、ID、当前 hash、外部引用 hash；
- 更新文件哈希必须保留 `DocumentHashUpdated` Event，链上只保存最新 hash。

## 8. 部署拓扑

- Local：Hardhat Node、PostgreSQL、NestJS、React。
- Testnet：EVM 测试网 RPC、托管 PostgreSQL、Indexer Worker、HTTPS API。
- Production：许可 EVM 或经法务批准的公链、多签管理员、独立 RPC、密钥库、WAF、监控、灾备和审计。
