# 第 11 步：本地运行

```bash
cp .env.example .env
docker compose up -d
npm install
npm run db:generate
npm run db:migrate
npm -w @procurement/api run seed
npx hardhat node --config packages/contracts/hardhat.config.ts
npm -w procurement-contracts run deploy:local
npm run dev:api
npm run dev:web
```

将 `packages/contracts/deployments/localhost.json` 地址复制到根 `.env` 的 API 与 VITE 变量。浏览器访问 `http://localhost:5173`。演示账号为 `admin@example.com / ChangeMe123!`，首次启动后必须修改。
