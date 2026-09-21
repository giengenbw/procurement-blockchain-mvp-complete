# 第 12 步：测试网部署

1. 选择经批准的 EVM 测试网和 RPC 服务商。
2. 将部署私钥放入 Secret Vault 或 CI secret，不登记到 Git。
3. 配置 `TESTNET_RPC_URL`、`DEPLOYER_PRIVATE_KEY` 和多签 `ADMIN_ADDRESS`。
4. 执行 `npx hardhat run scripts/deploy.ts --network testnet`。
5. 验证源码、记录部署块、合约地址、编译器、optimizer 与 git commit。
6. 为后端配置确认数和重组回扫窗口。
7. 使用测试角色走完整流程，再开放给试点用户。

未审计代码不得部署至生产网络。
