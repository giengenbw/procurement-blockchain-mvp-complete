# 第 3 步：项目目录结构

```text
procurement-blockchain-mvp/
├── package.json
├── pnpm-workspace.yaml
├── .env.example
├── .gitignore
├── README.md
├── docs/
│   ├── 01-requirements-assumptions.md
│   ├── 02-architecture-data-flow.md
│   ├── 03-project-structure.md
│   ├── 04-solidity-model-state-machines.md
│   ├── security-model.md
│   └── integration-roadmap.md
├── packages/
│   ├── contracts/
│   │   ├── contracts/
│   │   │   ├── ProcurementTypes.sol
│   │   │   ├── ProcurementAccessControl.sol
│   │   │   ├── PurchaseRequestManager.sol
│   │   │   ├── RFQManager.sol
│   │   │   ├── QuotationManager.sol
│   │   │   ├── PurchaseOrderManager.sol
│   │   │   ├── DeliveryManager.sol
│   │   │   ├── InspectionManager.sol
│   │   │   ├── InvoiceManager.sol
│   │   │   ├── DocumentRegistry.sol
│   │   │   ├── SealedBidRFQ.sol
│   │   │   ├── libraries/
│   │   │   │   ├── StateTransitions.sol
│   │   │   │   └── ProcurementValidation.sol
│   │   │   ├── interfaces/
│   │   │   │   ├── IProcurementAccessControl.sol
│   │   │   │   ├── IPurchaseRequestManager.sol
│   │   │   │   ├── IRFQManager.sol
│   │   │   │   ├── IQuotationManager.sol
│   │   │   │   └── IPurchaseOrderManager.sol
│   │   │   ├── mocks/
│   │   │   │   └── MockDocumentConsumer.sol
│   │   │   └── test/
│   │   │       └── StateTransitionsHarness.sol
│   │   ├── deploy/
│   │   │   ├── 00-deploy-access.ts
│   │   │   ├── 01-deploy-managers.ts
│   │   │   └── 02-configure-modules.ts
│   │   ├── scripts/
│   │   │   ├── grant-role.ts
│   │   │   └── verify-contracts.ts
│   │   ├── test/
│   │   │   ├── access-control.spec.ts
│   │   │   ├── purchase-request.spec.ts
│   │   │   ├── rfq-quotation.spec.ts
│   │   │   ├── purchase-order.spec.ts
│   │   │   ├── delivery-inspection.spec.ts
│   │   │   ├── invoice.spec.ts
│   │   │   ├── document-registry.spec.ts
│   │   │   └── end-to-end.spec.ts
│   │   ├── hardhat.config.ts
│   │   ├── tsconfig.json
│   │   └── package.json
│   ├── api/
│   │   ├── src/
│   │   │   ├── auth/
│   │   │   ├── users/
│   │   │   ├── suppliers/
│   │   │   ├── purchase-requests/
│   │   │   ├── rfqs/
│   │   │   ├── quotations/
│   │   │   ├── purchase-orders/
│   │   │   ├── deliveries/
│   │   │   ├── inspections/
│   │   │   ├── invoices/
│   │   │   ├── documents/
│   │   │   ├── audit-events/
│   │   │   ├── blockchain/
│   │   │   │   ├── event-indexer.service.ts
│   │   │   │   ├── reorg-handler.service.ts
│   │   │   │   └── reconciliation.service.ts
│   │   │   └── main.ts
│   │   ├── prisma/schema.prisma
│   │   ├── test/
│   │   └── package.json
│   ├── web/
│   │   ├── src/
│   │   │   ├── api/
│   │   │   ├── blockchain/
│   │   │   ├── components/
│   │   │   ├── features/
│   │   │   ├── i18n/
│   │   │   ├── pages/
│   │   │   └── main.tsx
│   │   └── package.json
│   └── shared/
│       ├── src/contracts/
│       ├── src/dto/
│       └── package.json
└── infra/
    ├── docker-compose.yml
    └── postgres/init.sql
```

## 目录约束

1. `ProcurementTypes.sol` 只包含 enum、struct、errors、events 和常量，不保存状态。
2. `StateTransitions.sol` 只决定转换是否合法，不负责权限。
3. 每个 Manager 自己负责权限、存在性、业务前置条件和持久化。
4. 接口保持最小化，避免 Manager 彼此依赖完整实现。
5. ABI 编译后由脚本复制到 `packages/shared/src/contracts`，前端和后端不得手工维护 ABI。
6. `contracts/test` 存放 Solidity harness/mocks，`packages/contracts/test` 存放 TypeScript 测试。
7. 根目录统一 ESLint、Prettier 和 workspace 命令。
