# Feature Specification: 福建省建设执业资格考试报名综合服务平台

**Feature Branch**: `N/A（工作区根目录非 Git 仓库）`  
**Created**: 2026-07-07  
**Status**: Approved document set  
**Constitution**: [../.specify/memory/constitution.md](../.specify/memory/constitution.md) v1.1.0  
**Plan**: [plan.md](./plan.md)  
**Input**: 将现有前端交互原型与后端基础工程建设为完整的考试报名综合服务平台。

## Normative Specification Set

本文件是 Spec Kit 的规格入口，不复制既有完整规格。规范内容按以下优先级解释：

1. [软件需求规格说明书](./2.srs.md)：用户场景、FR/GR/DR/DF/OP/SM/ERR/AC。
2. [OpenAPI 契约](./6.api.yaml) 与 [接口说明](./6.api.md)：请求、响应、错误码和接口边界。
3. [数据库设计](./5.db-design.md)、[DDL](./5.db-ddl.sql) 与 [DML](./5.db-dml.sql)：数据模型和约束。
4. [概要设计](./3.概要设计.md) 与 [详细设计](./4.详细设计.md)：架构、分层和实现规则。
5. [PRD](./1.prd.md)、[需求补充](./1.需求补充.md) 及 JSON 规格：产品交互与流程补充。

发生冲突时必须先修订权威上游文档及其下游契约，不得在代码中自行选择口径。

## Prioritized User Journeys

### P1 — 配置并发布考试项目

主管人员完成项目、文件、指标、流程、科目、级别专业、证明材料和收费配置，并在完整性校验通过后发布。
独立验收口径见 SRS `FR-EP-*`、`FR-CFG-*` 及 `AC-CFG-*`。

### P1 — 考生完成报名与缴费

考生登录后查询可报名项目，按实时配置完成信息、科目、材料、确认和缴费，最终进入报名成功状态。
独立验收口径见 SRS `FR-AUTH-*`、`FR-PH-*`、`FR-REG-*` 及相关状态机。

### P1 — 完成考务与资格闭环

主管人员处理报名、准考证、成绩、复核、考后核查和证书，结果在允许窗口反馈个人端。
独立验收口径见 SRS `FR-RI-*`、`FR-AT-*`、`FR-SE-*`、`FR-SR-*`、`FR-PEC-*`、`FR-CERT-*`。

### P2 — 风险控制与运营支撑

主管人员处理违纪、黑名单、历史资料解锁、公告、操作日志和系统配置。
独立验收口径见 SRS `FR-VIO-*`、`FR-BL-*`、`FR-CA-*`、`FR-NOTICE-*`、`FR-LOG-*`。

## Global Acceptance Gates

- 所有需求可追溯到 SRS 标识符、OpenAPI path、实体/表及自动化测试。
- 个人端只访问本人数据；主管端执行单位范围和项目范围过滤。
- 所有状态转换、事务、幂等和错误码符合 SRS/详细设计。
- 新接口只使用 GET/POST 并统一返回 `Result<T>`/`PageResult<T>`。
- Oracle 12c 与达梦 DM8 的迁移及核心 SQL 均通过验证。
- 敏感信息脱敏、上传/导入校验、操作审计和 traceId 验证通过。
- 前后端构建、契约测试、集成测试和 `quickstart.md` 场景通过。

## Assumptions and Boundaries

- 复用现有管理端、公共字典、文件、权限、Redis 和 Graylog 能力，不重建、不修改存量表。
- `T_USER.ID` 仅代表登录账号；考生业务归属统一使用 `T_PERSON.ID`。
- 第三方系统通过 `registrant-exam-third` 适配器接入，并允许测试桩先行。
- 源文档未给出生产数值 SLA；实施 Phase 0 建基准，投产前压测并审批 SLA。

