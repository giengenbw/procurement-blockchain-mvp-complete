# 第 15 步：SAP、SharePoint 与企业 SSO

## SAP

建立独立 `SapAdapter`，通过 SAP Integration Suite 或经批准的 OData API 读取 PR、PO、GR、Invoice 状态。使用 Outbox、幂等键和业务映射表。区块链系统不直接写 SAP 核心表，由 SAP API 完成合法业务过账。

## SharePoint

后端取得 Microsoft Graph 令牌，将文件上传至指定 Site/Drive，数据库只保存 driveItemId、webUrl、version、SHA-256 与 ACL 元数据。小文件可直接 PUT，大文件使用 upload session。链上仅登记 SHA-256 和随机外部引用哈希。

## 企业 SSO

使用 Microsoft Entra ID OIDC Authorization Code + PKCE。后端校验 issuer、audience、tenant、nonce 和 token lifetime，并把 Entra objectId 映射到内部 User 与钱包地址。高风险角色分配需要审批，钱包绑定使用一次性 nonce 签名。

## 推荐阶段

1. 只读 SAP 查询与 SharePoint 文件上传。
2. SSO 和钱包绑定。
3. SAP PO/GR/Invoice 双向状态同步。
4. Integration Suite 事件驱动与死信队列。
5. 银行和物流 Oracle，配合人工复核与职责分离。
