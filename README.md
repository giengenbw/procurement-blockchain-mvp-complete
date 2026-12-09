<p align="center">
  <img src="assets/logo.png" alt="Procurement Blockchain MVP" width="128" />
</p>

<h1 align="center">Procurement Blockchain MVP</h1>

<p align="center">Prototype of an enterprise purchasing record: PostgreSQL holds the business data, and EVM contracts store roles, state, amounts, and file hashes.</p>

<p align="center">
  <a href="#readme-en"><img alt="English" src="https://img.shields.io/badge/English-EN-0F766E?style=for-the-badge" /></a>
  <a href="#readme-de"><img alt="Deutsch" src="https://img.shields.io/badge/Deutsch-DE-0F766E?style=for-the-badge" /></a>
  <a href="#readme-zh"><img alt="中文" src="https://img.shields.io/badge/%E4%B8%AD%E6%96%87-ZH-0F766E?style=for-the-badge" /></a>
</p>

<p align="center">
  <img alt="Solidity" src="https://img.shields.io/badge/Solidity-0.8.24-363636?style=flat-square&logo=solidity&logoColor=white" />
  <img alt="version" src="https://img.shields.io/badge/version-mvp-0F172A?style=flat-square" />
  <img alt="status" src="https://img.shields.io/badge/status-prototype-0369A1?style=flat-square" />
</p>

<a id="readme-en"></a>

## English

### Overview

This repository is a local prototype, not a production system. It sketches a purchasing path from request through RFQ, quotation, purchase order, delivery statement, inspection, invoice, and close. The chain is not a token, NFT, or payment network. It does not prove that goods were delivered, inspected, or paid in the physical world.

`docs/01-requirements-assumptions.md` and `docs/13-security-report.md` state the same boundary: the code has not had a formal audit and must not be used in production. Public-chain data is public. SAP, banking, logistics, and quality systems are trusted inputs and are not implemented as live adapters here.

### What it does

Solidity `0.8.24` contracts under `packages/contracts/contracts/`, compiled with Hardhat and using OpenZeppelin Contracts 5.1.0:

- `ProcurementAccessControl` — roles and pause
- `PurchaseRequestManager`, `RFQManager`, `QuotationManager`, `SealedBidRFQ`
- `PurchaseOrderManager`, `DeliveryManager`, `InspectionManager`, `InvoiceManager`
- `DocumentRegistry` — current file hash for an object, not the file itself

The NestJS API in `packages/api` uses Prisma on PostgreSQL. Models cover users, suppliers, requests, RFQs, quotations, orders, deliveries, inspections, invoices, documents, audit events, and a chain checkpoint. `ResourcesController` exposes a JWT-protected generic list, read, create, update, and delete over those models. Audit events cannot be created through that generic route. `docs/13-security-report.md` says this generic CRUD still needs resource-level validation and authorization before any production use.

`packages/api/src/blockchain/` contains an event indexer and a reconciliation service. The web app in `packages/web` is a React 18 / Vite shell: login, a wallet-connect button, a dashboard, generic resource tables, and a browser SHA-256 calculation. The dashboard figures in `packages/web/src/main.tsx` are fixed literals, not values loaded from the API. The file-compare control marks the check as done locally; the on-screen text says a real chain result requires a configured contract address. The create button on a resource page has no submit handler.

### Repository layout

- `packages/contracts/` — Solidity, Hardhat config, `scripts/deploy.ts`, `scripts/grant-role.ts`, and tests
- `packages/api/` — NestJS API, `prisma/schema.prisma`, `prisma/seed.ts`
- `packages/web/` — React client
- `docs/` — design notes `01`–`04` and `09`–`15`. Files `05` through `08` are not in the tree
- `docker-compose.yml` — PostgreSQL 16 for local use
- `.env.example` — variable names for the database, API, chain addresses, and unused Entra, SharePoint, and SAP placeholders
- Root `package.json` — npm workspaces; `engines.node` is `>=20.19`

There is no `packages/api/prisma/migrations` directory in the repository.

### Requirements

- Node.js `>=20.19`
- npm workspaces
- Docker, for the Postgres service in `docker-compose.yml`
- A local Hardhat node when contracts should actually be deployed (`npx hardhat node`)

### Quick start

The sequence below follows `docs/11-local-run.md`. Commands are run from the repository root unless noted.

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

`npm run db:migrate` runs `prisma migrate dev`. Because no migration history is checked in, that command may stop and ask to create the initial migration. Review the generated SQL before applying it.

After `deploy:local`, copy addresses from `packages/contracts/deployments/localhost.json` into the API and `VITE_` variables in `.env`. The web dev server is `http://localhost:5173`. The API listens on `API_PORT` (3000 in `.env.example`) with the global prefix `api`. Hardhat local chain id is `31337`.

Contract checks that do not need the database:

```bash
npm run contracts:compile
npm run contracts:test
```

The local demonstration login is written in `docs/11-local-run.md` and is prefilled in the web login form. Change it before any use beyond a private machine. Do not commit `.env`, private keys, or that password.

### Notes

- `docker-compose.yml` and `.env.example` contain development database credentials. Do not expose that Postgres port or reuse those values.
- Delivery, inspection, and payment records are statements by an authorized address. They are not evidence of physical events.
- Ordinary quotations on a public EVM chain are visible in storage, calldata, and events. `SealedBidRFQ` is the commit-reveal sketch described in the requirements note; a reveal is still public.
- Amounts on chain are integer minor units. File content stays off chain; only a hash is stored.
- The security note lists formal audit, coverage targets, multi-party admin control, and adapter review as unmet production gates.
- This repository has no `LICENSE` file. OpenZeppelin and other dependencies keep their own licenses.

<a id="readme-de"></a>

## Deutsch

### Überblick

Dieses Repository ist ein lokaler Prototyp, kein Produktivsystem. Es skizziert einen Beschaffungsablauf von der Bestellanforderung über Anfrage, Angebot, Bestellung, Liefererklärung, Prüfung und Rechnung bis zum Abschluss. Die Chain ist kein Token-, NFT- oder Zahlungsnetz. Sie beweist nicht, dass Ware in der realen Welt geliefert, geprüft oder bezahlt wurde.

`docs/01-requirements-assumptions.md` und `docs/13-security-report.md` setzen dieselbe Grenze: Der Code ist nicht formal auditiert und darf nicht produktiv eingesetzt werden. Daten auf einer öffentlichen Chain sind öffentlich. SAP, Bank, Logistik und Qualität sind vertrauenswürdige Eingaben und hier nicht als laufende Adapter umgesetzt.

### Funktionsumfang

Solidity-`0.8.24`-Verträge unter `packages/contracts/contracts/`, kompiliert mit Hardhat und OpenZeppelin Contracts 5.1.0:

- `ProcurementAccessControl` — Rollen und Pause
- `PurchaseRequestManager`, `RFQManager`, `QuotationManager`, `SealedBidRFQ`
- `PurchaseOrderManager`, `DeliveryManager`, `InspectionManager`, `InvoiceManager`
- `DocumentRegistry` — aktueller Dateihash eines Objekts, nicht die Datei selbst

Die NestJS-API in `packages/api` nutzt Prisma auf PostgreSQL. Die Modelle umfassen Benutzer, Lieferanten, Anforderungen, RFQs, Angebote, Bestellungen, Lieferungen, Prüfungen, Rechnungen, Dokumente, Audit-Ereignisse und einen Chain-Checkpoint. `ResourcesController` bietet eine JWT-geschützte generische Liste, das Lesen, Anlegen, Ändern und Löschen dieser Modelle. Audit-Ereignisse lassen sich über diese generische Route nicht anlegen. `docs/13-security-report.md` verlangt vor einem produktiven Einsatz noch ressourcenspezifische Prüfung und Autorisierung.

`packages/api/src/blockchain/` enthält einen Event-Indexer und einen Abgleichsdienst. Die Webanwendung in `packages/web` ist eine Hülle mit React 18 und Vite: Anmeldung, Schaltfläche zur Wallet-Verbindung, Dashboard, generische Ressourcentabellen und eine SHA-256-Berechnung im Browser. Die Kennzahlen im Dashboard in `packages/web/src/main.tsx` sind fest eingetragene Literale, keine API-Werte. Die Dateivergleich-Schaltfläche setzt die Prüfung nur lokal auf erledigt; der Text auf dem Bildschirm sagt, dass ein echtes Kettenresultat eine konfigurierte Vertragsadresse braucht. Die Schaltfläche zum Anlegen auf einer Ressourcenseite hat keinen Submit-Handler.

### Repository-Struktur

- `packages/contracts/` — Solidity, Hardhat-Konfiguration, `scripts/deploy.ts`, `scripts/grant-role.ts` und Tests
- `packages/api/` — NestJS-API, `prisma/schema.prisma`, `prisma/seed.ts`
- `packages/web/` — React-Client
- `docs/` — Entwurfsnotizen `01`–`04` und `09`–`15`. Die Dateien `05` bis `08` fehlen
- `docker-compose.yml` — PostgreSQL 16 für den lokalen Betrieb
- `.env.example` — Variablennamen für Datenbank, API, Vertragsadressen sowie ungenutzte Platzhalter für Entra, SharePoint und SAP
- Stamm-`package.json` — npm-Workspaces; `engines.node` ist `>=20.19`

Ein Verzeichnis `packages/api/prisma/migrations` ist nicht eingecheckt.

### Voraussetzungen

- Node.js `>=20.19`
- npm-Workspaces
- Docker für den Postgres-Dienst in `docker-compose.yml`
- Ein lokaler Hardhat-Knoten, wenn Verträge tatsächlich bereitgestellt werden sollen (`npx hardhat node`)

### Schnellstart

Die Folge entspricht `docs/11-local-run.md`. Die Befehle gelten im Stammverzeichnis, sofern nichts anderes steht.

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

`npm run db:migrate` führt `prisma migrate dev` aus. Weil keine Migrationshistorie eingecheckt ist, kann der Befehl anhalten und nach der ersten Migration fragen. Das erzeugte SQL ist vor dem Anwenden zu prüfen.

Nach `deploy:local` die Adressen aus `packages/contracts/deployments/localhost.json` in die API- und `VITE_`-Variablen von `.env` übernehmen. Der Web-Entwicklungsserver ist `http://localhost:5173`. Die API lauscht auf `API_PORT` (3000 in `.env.example`) mit dem globalen Präfix `api`. Die lokale Hardhat-Chain-ID ist `31337`.

Vertragsprüfungen ohne Datenbank:

```bash
npm run contracts:compile
npm run contracts:test
```

Die lokale Demonstrationsanmeldung steht in `docs/11-local-run.md` und ist im Anmeldeformular vorausgefüllt. Sie ist vor jeder Nutzung außerhalb eines privaten Rechners zu ändern. `.env`, private Schlüssel und dieses Kennwort nicht einchecken.

### Hinweise

- `docker-compose.yml` und `.env.example` enthalten Entwicklungszugangsdaten für die Datenbank. Diesen Postgres-Port nicht freigeben und die Werte nicht wiederverwenden.
- Liefer-, Prüf- und Zahlungsdatensätze sind Erklärungen einer berechtigten Adresse. Sie sind kein Nachweis physischer Ereignisse.
- Gewöhnliche Angebote auf einer öffentlichen EVM-Chain sind in Storage, Calldata und Events sichtbar. `SealedBidRFQ` ist der in der Anforderungsnotiz beschriebene Commit-Reveal-Entwurf; nach dem Reveal bleibt der Inhalt öffentlich.
- Beträge auf der Chain sind ganzzahlige Kleinsteinheiten. Dateiinhalte bleiben außerhalb der Chain; gespeichert wird nur ein Hash.
- Die Sicherheitsnotiz nennt formales Audit, Überdeckungsziele, mehrseitige Verwaltung und Adapterprüfung als noch offene Produktivkriterien.
- Dieses Repository enthält keine `LICENSE`-Datei. OpenZeppelin und andere Abhängigkeiten behalten ihre eigenen Lizenzen.

<a id="readme-zh"></a>

## 中文

### 概述

本仓库是本地原型，不是生产系统。它勾画从采购申请、询价、报价、采购订单、交货声明、检验、发票到关闭的路径。链不是代币、NFT 或支付网络，也不能证明现实世界中货物已经交货、检验或付款。

`docs/01-requirements-assumptions.md` 与 `docs/13-security-report.md` 给出同一边界：代码未经正式审计，不得用于生产。公链数据是公开的。SAP、银行、物流和质量系统属于可信输入，本仓库没有实现可用的实时适配器。

### 功能

`packages/contracts/contracts/` 中的 Solidity `0.8.24` 合约使用 Hardhat 编译，并依赖 OpenZeppelin Contracts 5.1.0：

- `ProcurementAccessControl` — 角色与暂停
- `PurchaseRequestManager`、`RFQManager`、`QuotationManager`、`SealedBidRFQ`
- `PurchaseOrderManager`、`DeliveryManager`、`InspectionManager`、`InvoiceManager`
- `DocumentRegistry` — 保存对象当前文件哈希，不保存文件本身

`packages/api` 中的 NestJS API 通过 Prisma 使用 PostgreSQL。模型包括用户、供应商、申请、询价、报价、订单、交货、检验、发票、文档、审计事件和链检查点。`ResourcesController` 对这些模型提供受 JWT 保护的通用列表、读取、创建、更新和删除。审计事件不能经这条通用路由创建。`docs/13-security-report.md` 写明，投入生产前仍须补上按资源划分的校验和授权。

`packages/api/src/blockchain/` 含事件索引与对账服务。`packages/web` 是 React 18 / Vite 壳层：登录、连接钱包按钮、仪表板、通用资源表，以及浏览器内 SHA-256 计算。`packages/web/src/main.tsx` 中的仪表板数字是写死的字面量，不是 API 返回值。文件比对按钮只在本地把检查标为完成；界面文字说明，真实链上结果需要已配置的合约地址。资源页上的新建按钮没有提交处理函数。

### 仓库结构

- `packages/contracts/` — Solidity、Hardhat 配置、`scripts/deploy.ts`、`scripts/grant-role.ts` 与测试
- `packages/api/` — NestJS API、`prisma/schema.prisma`、`prisma/seed.ts`
- `packages/web/` — React 客户端
- `docs/` — 设计说明 `01`–`04` 与 `09`–`15`。树中没有 `05` 至 `08`
- `docker-compose.yml` — 本地 PostgreSQL 16
- `.env.example` — 数据库、API、链上地址的变量名，以及尚未使用的 Entra、SharePoint 和 SAP 占位项
- 根目录 `package.json` — npm workspaces；`engines.node` 为 `>=20.19`

仓库中没有 `packages/api/prisma/migrations` 目录。

### 环境要求

- Node.js `>=20.19`
- npm workspaces
- Docker，用于 `docker-compose.yml` 中的 Postgres
- 需要实际部署合约时，再启动本地 Hardhat 节点（`npx hardhat node`）

### 快速开始

下列顺序遵循 `docs/11-local-run.md`。除特别说明外，命令在仓库根目录执行。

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

`npm run db:migrate` 执行的是 `prisma migrate dev`。由于没有检入迁移历史，该命令可能会停下来要求创建初始迁移。应用前应审阅生成的 SQL。

`deploy:local` 之后，把 `packages/contracts/deployments/localhost.json` 中的地址写入 `.env` 的 API 与 `VITE_` 变量。Web 开发服务器为 `http://localhost:5173`。API 监听 `API_PORT`（`.env.example` 中为 3000），全局前缀为 `api`。本地 Hardhat 链 ID 为 `31337`。

不依赖数据库的合约检查：

```bash
npm run contracts:compile
npm run contracts:test
```

本地演示登录写在 `docs/11-local-run.md` 中，并预填在网页登录表单里。在私人机器以外使用前必须更换。不要提交 `.env`、私钥或该口令。

### 说明

- `docker-compose.yml` 和 `.env.example` 含有开发用数据库凭据。不要把该 Postgres 端口暴露到外面，也不要复用这些值。
- 交货、检验和付款记录是获授权地址提交的声明，不是物理事件的证据。
- 普通报价在公有 EVM 链上的 storage、calldata 和事件中可见。`SealedBidRFQ` 是需求说明中的 commit-reveal 草稿；揭示之后内容仍然公开。
- 链上金额是整数形式的最小货币单位。文件内容不上链，只保存哈希。
- 安全说明把正式审计、覆盖率目标、多方管理以及适配器评审列为尚未达到的上线条件。
- 本仓库没有 `LICENSE` 文件。OpenZeppelin 及其他依赖保留各自的许可证。
