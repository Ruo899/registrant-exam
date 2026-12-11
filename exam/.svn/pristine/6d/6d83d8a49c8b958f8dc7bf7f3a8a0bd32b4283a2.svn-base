# Research: 全平台实施决策

**Date**: 2026-07-07  
**Basis**: `spec/` 文档、现有前后端源码及构建配置；未引入文档范围外的新业务需求。

## Decision 1: 沿用现有双仓、后端多模块单体

**Decision**: 不拆微服务。新业务集中在 `registrant-exam-main`，第三方适配集中在
`registrant-exam-third`，前端继续使用现有 Vue SPA。

**Rationale**: 概要设计已明确模块边界；现有启动、权限、字典、文件、Redis 和日志基础设施可复用。

**Alternatives considered**: 按报名、成绩、证书拆微服务。当前缺少独立部署、流量隔离和团队边界证据，
会额外引入分布式事务与数据一致性成本，因此拒绝。

## Decision 2: 将现有 SRS 作为 Spec Kit 的 feature specification

**Decision**: `spec/spec.md` 作为 Spec Kit 入口清单，`spec/2.srs.md` 是全平台详细特性规格；PRD、HLD、
LLD、DDL 和 OpenAPI 是配套规范，不在入口文件复制正文。

**Rationale**: SRS 已包含用户类别、FR/GR/DR/DF/OP/SM/ERR/AC 和实现状态，复制会形成两个权威来源。

**Alternatives considered**: 把完整 SRS 复制到 `spec.md`。这会形成双份权威来源，因此仅建立链接清单。

## Decision 3: 契约与数据模型保持既有设计

**Decision**: `6.api.yaml` 为机器可读 API 权威，`5.db-design.md`/`5.db-ddl.sql` 为数据模型权威；
配套 Spec Kit 文件只做导航、实施分组和验证说明，不复制完整定义。

**Rationale**: 既有契约已覆盖 164 个业务接口，数据库设计已覆盖 47 张表并完成一致性说明。

**Alternatives considered**: 在 `contracts/` 复制 OpenAPI 或重新生成 DDL。复制容易漂移，故采用引用和校验。

## Decision 4: 先建立内部适配器，再进行第三方真实联调

**Decision**: 数字身份/CAS、支付、海云天、电子证照和照片审核均以接口适配器和测试桩先闭环，真实联调
放在业务内部契约稳定后。

**Rationale**: 外部系统部分待对接；核心领域不应因网络、凭据或联调窗口而不可测试。

**Alternatives considered**: 直接在 Service 中调用真实 URL。该方案耦合环境、难以故障测试，拒绝。

## Decision 5: 按纵向业务价值而非仅按技术层实施

**Decision**: 公共门禁完成后，按“项目配置 → 报名缴费 → 报名管理 → 准考证/成绩 → 核查/证书”交付，
每个阶段同步完成数据库、后端、前端和测试。

**Rationale**: 原型页面很多，但后端业务包尚未建立。纵向切片可持续产生可验收结果，并及时暴露契约问题。

**Alternatives considered**: 先实现所有表和 Mapper，再统一实现 Service/Controller/前端。该方式长期不可演示，
且会把设计错误延迟到集成期，拒绝。

## Decision 6: 双库兼容作为持续门禁

**Decision**: 单表使用 MyBatis-Plus；复杂查询使用 XML，并持续检查 Oracle 12c/达梦 DM8 通用 SQL。
应用层 UUID、`SYSDATE`、`NVL`、`CHAR(1)`、`CLOB` 等沿用数据库设计约定。

**Rationale**: 开发与生产数据库不同，若只在发布前验证，风险集中且修复成本高。

**Alternatives considered**: 仅对 Oracle 开发，投产前集中适配达梦。风险不可接受，拒绝。

## Decision 7: 测试与性能基线需在业务开发前补齐

**Decision**: Phase 0 引入后端分层测试、OpenAPI 契约验证、前端测试和关键路径性能基准。

**Rationale**: 当前前端没有测试脚本，后端测试极少；文档也未规定数值 SLA。先建立可重复基线，后续才能
判断回归并在投产前形成容量指标。

**Alternatives considered**: 功能完成后统一补测试和压测。状态、权限和幂等缺陷会过晚暴露，拒绝。

## Resolved Unknowns

| Unknown | Resolution |
|---|---|
| Spec Kit feature spec 路径 | `spec/spec.md` 为入口清单，详细规格为 `spec/2.srs.md` |
| 实施代码位置 | 后端 `registrant-exam-main`，第三方 `registrant-exam-third`，现有 Vue 前端 |
| API 权威 | `spec/6.api.yaml` OpenAPI 3.0.3 |
| 数据权威 | `spec/5.db-design.md` + `spec/5.db-ddl.sql` |
| 性能 SLA | 文档无数值；Phase 0 建基准，Phase 9 压测并审批生产 SLA |
| 第三方不可用时开发方式 | 适配器 + 测试桩 + 故障注入 |
| 管理/字典存量是否改造 | 不改造，只复用 |
