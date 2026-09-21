# 基于区块链的企业采购管理系统 MVP

完整交付覆盖步骤 1 至 15：需求、架构、目录、数据模型、Solidity、Hardhat、部署、测试、NestJS、React、本地运行、测试网、安全、README 与企业集成。

## 快速开始

```bash
cp .env.example .env
docker compose up -d
npm install
npm run db:generate
npm run db:migrate
npm -w @procurement/api run seed
npm run contracts:compile
npm run contracts:test
```

详见 `docs/11-local-run.md`。

## 重要声明

代码未经正式安全审计，不得直接用于生产。公链数据公开。区块链不能验证现实世界交货事实。SAP、银行、物流和质量系统需通过可信后端或 Oracle 接入。
