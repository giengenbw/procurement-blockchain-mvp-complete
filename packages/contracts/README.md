# 第 5 至第 8 步：智能合约、Hardhat、部署与测试

## 安装与运行

```bash
cp .env.example .env
npm install
npm run compile
npm test
npm run coverage
```

本地部署：

```bash
npx hardhat node
npm run deploy:local
```

测试网部署：

```bash
npx hardhat run scripts/deploy.ts --network testnet
```

## 覆盖范围

合约包括 AccessControl、采购申请、RFQ、报价、采购订单、交货、检验、发票、文档登记及可选 commit-reveal。测试覆盖正常流程、未授权、自我审批、零值、暂停恢复、未邀请供应商、截止时间、非法状态、重复操作、Event 和哈希验证。

## 安全边界

代码未经正式安全审计，不得直接用于生产。普通 EVM 数据公开，commit-reveal 仅减少提前跟价。区块链只能记录地址声明，不能证明现实交货事实。SAP、银行、物流和质量数据需可信适配器或 Oracle。
