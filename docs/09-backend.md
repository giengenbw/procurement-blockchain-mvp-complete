# 第 9 步：NestJS 后端

后端位于 `packages/api`，实现 JWT、Prisma、PostgreSQL、全部要求的 REST 资源、Event 幂等索引、确认数、回扫窗口与每日对账钩子。Indexer 唯一键为 chainId、contractAddress、transactionHash、logIndex。用户钱包交易由前端签名，后端不保存用户私钥。

MVP 的通用 CRUD 控制器减少重复代码。生产版本应将各资源拆成独立 Controller/Service/DTO，并添加字段级 RBAC、分页、OpenAPI、审计与速率限制。
