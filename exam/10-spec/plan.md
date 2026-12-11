# Implementation Plan: 福建省建设执业资格考试报名综合服务平台

**Branch**: `main（工作区根目录）` | **Date**: 2026-07-07  
**Spec**: [spec.md](./spec.md) · [2.srs.md](./2.srs.md) v2.1  
**Constitution**: [../.specify/memory/constitution.md](../.specify/memory/constitution.md) v1.1.0  
**Input**: `spec/` 目录全套设计文档（PRD → SRS → 概要/详细设计 → 数据库 → API）

---

## Summary

将现有 **Vue3 交互原型**（`gaia-registrant-exam-web`，基线地址
`http://192.168.171.72:5173/#/login`）与 **可运行 Spring Boot 基础工程**
（`gaia-registrant-exam`，当前 `registrant-exam-main` 以 `common` 基础设施为主）
增量建设为完整的考试报名综合服务平台。

**实施策略**：按依赖顺序交付 **10 个可独立验收的纵向切片**（Phase 0~9），每个切片同步
完成后端（Controller/Service/Mapper/DDL 迁移）、OpenAPI 契约、前端 API 接入与 Mock 退役；
禁止大爆炸式一次性上线。

**已完成基线**（设计+部分代码）：

- 全套 `spec/1~6` 设计文档定稿
- Graylog 4.3.15 GELF 已接入（概要 v2.4 / 详细设计 §0.7.1）
- 人员主体 `T_PERSON` + `PERSON_ID` 模型定稿（SRS v2.1 / 数据库 v1.2 / API v1.2）
- `common.dict`、`common.fs`、`common.secutiry` 等公共模块可复用

**待建设核心**：`personal.*`、`admin.*` 业务包及 164 个业务接口实现、前端 Mock 全面替换。

---

## 权威文档与范围

| 优先级 | 路径 | 版本 | 用途 |
|:--:|------|:--:|------|
| 1 | `spec/2.srs.md` | v2.1 | FR/GR/DR/DF/OP/SM/ERR/AC |
| 2 | `spec/6.api.yaml`、`spec/6.api.md` | v1.2 | 164 业务接口 + `/dict/**` |
| 3 | `spec/5.db-design.md`、`spec/5.db-ddl.sql`、`spec/5.db-dml.sql` | v1.2 | 47 张业务表、索引、初始数据 |
| 4 | `spec/3.概要设计.md`、`spec/4.详细设计.md` | v2.4 / v1.4 | 模块、分层、事务、状态机 |
| 5 | `spec/1.prd.md`、`spec/1.需求补充.md`、`spec/1.*.spec.json` | — | 产品交互、联动、流程 |
| 6 | `gaia-registrant-exam-web` | — | 页面/路由/交互表现基线 |
| 7 | `.specify/memory/constitution.md` | v1.1.0 | 治理原则与质量门禁 |

**范围内**：个人端 `/personal/**`、主管端 `/admin/**`、公共认证、47 张新业务表、
164 接口实现、前端 API 接入、5 类第三方适配（`registrant-exam-third`）。

**范围外（只复用、不改造）**：

- `registrant-exam-manage` 管理端（机构/用户/角色/权限组/URL/栏目/模拟登录）
- `mgt/mgt-ddl.sql` 14 张管理表（含 `T_USER`，仅登录鉴权）
- `exam/dict-ddl.sql` + `common.dict`（`T_DICT_TYPE`/`T_DICT_VALUE` 及存量 `/dict/**`）

---

## Technical Context

| 项 | 内容 |
|----|------|
| **Language** | Java 8；JavaScript ES Modules；Vue 3.5 |
| **Backend** | Spring Boot 2.7.18、MyBatis-Plus 3.5.3.2、PageHelper 1.4.7、Druid 1.2.20、FastJSON2 2.0.57 |
| **Frontend** | Vue 3、Vite 5、Element Plus、Pinia、Vue Router（Hash） |
| **Storage** | Oracle 12c（开发/测试）；达梦 DM8 Oracle 模式（生产）；MongoDB GridFS；Redis |
| **Testing** | JUnit + Spring Boot Test；Mapper/Service 集成测试；OpenAPI 契约测试；前端组件/E2E（Phase 0 引入并锁定） |
| **Platform** | Nginx 反向代理 + Spring Boot（端口 8180）；浏览器 SPA |
| **Performance** | 源文档未给数值 SLA；Phase 0 建立报名提交/支付回调/批量导入基准；Phase 9 压测后审批 SLA |
| **Constraints** | 新接口仅 GET/POST；`Result{code=1}` 成功；personId 归属；GR-01 脱敏；GR-02 单位过滤；配置实时查库；双库 SQL；`@RepeatSubmit` 四处写操作；Graylog 异步不阻塞 |
| **Scale** | 48 前端业务页面；47 业务表；164 接口；个人/主管两端；5 类外部系统 |

---

## Constitution Check

*GATE: Phase 0 启动前检查；Phase 1 设计产物完成后复查。*

| 门禁 | 结论 | 证据 / 执行方式 |
|------|:--:|----------------|
| I 前端页面为唯一真相 | PASS | 任务/测试挂 FR 编号；Mock 退役前不得超 SRS 范围 |
| II Spec-Kit 文档链 | PASS | 变更先改 `spec/2~6` 再编码；plan/tasks 挂 AC |
| III 存量边界隔离 | PASS | 不改 mgt/dict/manage；新业务仅 main/personal+admin |
| IV 人员主体 personId | PASS | PO/VO/API 统一 `personId`；`T_PERSON` 为考生数据源 |
| V 契约与双库兼容 | PASS | 对齐 `6.api.yaml` v1.2；DDL v1.2；Java8/SB2.7 不升级 |
| VI 状态机/事务/幂等 | PASS | SM-01~10 守卫；4 处 `@RepeatSubmit`；定时任务分布式锁 |
| VII 安全脱敏 | PASS | GR-01 在 VO 层；上传校验；日志不含明文敏感字段 |
| VIII 可观测性 | PASS | traceId MDC；Graylog 已接入；本地日志降级 |
| IX 测试与增量交付 | PASS | 10 Phase 纵向切片；每切片 quickstart 场景 |

**Post-design 复查（2026-07-07）**：PASS。`research.md`、`data-model.md`、
`contracts/README.md`、`quickstart.md` 与宪章无冲突；**无需 Complexity Tracking**。

---

## Project Structure

### Spec-Kit 文档（本仓库 `spec/`）

```text
spec/
├── plan.md                 # 本文件（实施计划）
├── spec.md                 # Spec-Kit 规格入口
├── research.md             # Phase 0 研究与决策
├── data-model.md           # Phase 1 领域模型摘要
├── quickstart.md           # Phase 1 可执行验证指南
├── contracts/
│   └── README.md           # 契约索引（权威：6.api.yaml）
├── tasks.md                # Phase 2 任务拆解（/speckit-tasks 生成）
├── 1.prd.md … 1.*.spec.json
├── 2.srs.md
├── 3.概要设计.md
├── 4.详细设计.md
├── 5.db-design.md / 5.db-ddl.sql / 5.db-dml.sql / 5.data-dict.spec.json
└── 6.api.md / 6.api.yaml
```

### 源代码

```text
gaia-registrant-exam/
├── registrant-exam-common/       # Result/Excel/工具，复用
├── registrant-exam/              # 启动类、logback-custom.xml、application.yml、全局异常
├── registrant-exam-main/
│   └── .../main/
│       ├── common/               # dict/fs/secutiry/levelpower/excel/page/util（复用）
│       ├── personal/             # 【新建】个人端 FR-PH/REG/PROFILE/SCORE/CERT/NOTICE/MOCK
│       └── admin/                # 【新建】主管端 FR-EP/CFG/RI/SE/PEC/CERT/…
├── registrant-exam-manage/       # 已上线，保持原样
└── registrant-exam-third/        # OAuth/支付/海云天/电子证照/照片审核适配器

gaia-registrant-exam-web/
└── src/
    ├── views/                    # 现有 48 业务页面
    ├── services/                 # 按域扩展 API 客户端
    ├── mock/                     # 按 Phase 逐步退役
    └── router/                   # 保持现有 Hash 路由
```

**Structure Decision**：不新增微服务；后端业务集中在 `registrant-exam-main`，
第三方隔离在 `registrant-exam-third`；前端按 Phase 逐模块替换 Mock。

---

## 架构与编码规则（摘自概要/详细设计）

### 后端分层

`controller → service → service.impl → mapper → domain(po/dto/vo) → enums`

- Controller：入参绑定、鉴权上下文、`Result` 封装；**仅 GET/POST**
- Service：状态机、personId/单位/项目范围、事务、幂等、业务校验
- Mapper：单表简单 CRUD 使用 LambdaWrapper；CASE WHEN、函数、运算字段、多表关联、子查询、复杂统计和特殊排序必须使用参数化 Mapper XML（双库校验）。禁止拼接 SQL 与 Wrapper 裸字段名。
- 个人端与主管端：**独立 Controller**，可复用 Service

### 前端接入

- 统一 request 层：token、`Result`、错误码、分页、10401/10403、文件上传下载
- 每完成后端域，同步迁移对应页面 Mock → `services/` 真实 API
- 页面不得自行拼接 personId 范围或改写业务状态

### 持久化与迁移

- 目标基线：`spec/5.db-ddl.sql`（47 表，含 `T_PERSON`）
- 按 Phase 拆分**可审计迁移脚本**（正向 SQL + 验证 SQL + 回滚 SQL）
- 主键：`IdGeneratorUtil.uuid()`；禁止序列、BOOLEAN、非通用 JSON 类型

### 安全与运维

- 后端强制：本人 personId / 主管单位 GR-02 / 项目 projectId 三层范围
- 外部系统：超时、有限重试、幂等键、适配器测试桩（Phase 8 换真实）
- traceId 全链路；Graylog 异常时本地日志兜底

---

## Implementation Roadmap

### Phase 0 — 基线、契约与自动化门禁

**目标**：建立可重复构建、测试、契约校验入口。

| 任务 | 关联文档 |
|------|---------|
| 固化 JDK8/Maven/Node 版本与环境 profile 边界 | 概要 8.3 |
| 建立后端测试目录 + 前端测试框架 + CI 命令 | 宪章 IX |
| 校验 `6.api.yaml` 语法、GET/POST、Result  schema | 6.api.md |
| 将 `5.db-ddl.sql` 拆为阶段迁移；Oracle/达梦静态 SQL 检查 | 5.db-design §1 |
| 建立报名提交/支付回调/导入性能基准 | research.md |

**出口**：前后端 clean build；契约与 DDL 检查可重复运行。

---

### Phase 1 — 公共业务基础设施

**目标**：所有业务域共享的安全、上下文、防重、日志能力。

| 任务 | 关联 FR/章节 |
|------|-------------|
| `ErrorCodeEnum` + `BusinessException` + 全局异常映射 | SRS 8.3；详细设计 0.5 |
| OAuth 回调 → `T_USER` 匹配 → 解析/初始化 `T_PERSON` → 会话 `userId+personId` | FR-AUTH-02；DF-13 |
| `HttpContextUtil.getPersonId()`；`@CheckLevelOwner` 按 personId | 详细设计 0.3 |
| `@RepeatSubmit` AOP + Redis（4 处写操作） | 概要 5.6 |
| `@OperationLog` AOP + traceId 过滤器 + MDC | FR-LOG-01；Graylog §0.7.1 |
| 第一批 DDL 迁移：`T_PERSON`、操作日志、附件元数据等 | 5.db-ddl 模块 0 |

**出口**：越权/防重/异常码/日志脱敏/事务回滚测试通过。

---

### Phase 2 — 主管端项目与六类报名配置

**目标**：主管可创建、配置、发布项目；个人端唯一实时数据源。

| 域 | 包路径 | FR |
|----|--------|-----|
| 考试项目 | `admin.examproject` | FR-EP-01~06 |
| 考试文件 | `admin.config.file` | FR-CFG-FILES-01 |
| 报名指标 | `admin.config.indicator` | FR-CFG-IND-01 |
| 报名流程 | `admin.config.process` | FR-CFG-PROC-01 |
| 考试科目 | `admin.config.subject` | FR-CFG-SUBJ-01 |
| 级别专业 | `admin.config.levelmajor` | FR-CFG-LM-01 |
| 证明材料 | `admin.config.proof` | FR-CFG-PM-01 |
| 指标库/商户/证书规则 | `admin.system.*` | FR-SI/DICT/PM/CRC |

**关键规则**：发布完整性校验（SM-02）；已发布 6 Tab 锁定；引用上期覆盖确认；项目隔离。

**出口**：空库建立并发布完整项目；配置实时下发个人端。

---

### Phase 3 — 个人端报名与缴费 MVP（P0）

**目标**：考生登录 → 可报名列表 → 六步报名 → 缴费成功。

| 步骤 | 内容 | FR |
|------|------|-----|
| 入口 | 我的报名记录、当前可报名 | FR-PH-01~02 |
| 流程 | 简章→承诺→信息→材料→确认→缴费 | FR-REG-01~08 |
| 资料 | 我的信息/照片/签名（`T_PERSON`） | FR-PROFILE-01~03 |
| 支付 | 下单、回调、查单、重复支付保护 | FR-REG-07~08；DF-12 |

**状态**：`WAIT_FILL → WAIT_PAY → SUCCESS`（SM-01，成功为终态）。

**出口**：端到端报名缴费；重复提交/回调不产生脏数据。

---

### Phase 4 — 报名管理、信息修改与统计

| 能力 | FR |
|------|-----|
| 报名信息查询/修改/导出/替换专业 | FR-RI-01~05 |
| 信息修改设置 + 个人申请 + 主管受理 | FR-IMS/IMA |
| 报名统计 + 缴费统计 | FR-STAT-REG/PAY |

**出口**：修改申请闭环；scorePublished 后基本信息锁定（SM/DF）。

---

### Phase 5 — 准考证、成绩与复核

| 能力 | FR |
|------|-----|
| 准考证模板/导入/发布/个人预览下载 | FR-AT-01~02 |
| 成绩导入/合格线/发布/撤销/取消 | FR-SE-01~04 |
| 复核科目窗口/个人申请/主管登记 | FR-SR-01~03 |

**出口**：已编排对考生仍显示报名成功；取消成绩保留原始记录（DF-05）。

---

### Phase 6 — 考后核查与证书

| 能力 | FR |
|------|-----|
| 核查项目/流程/办件/区域三态 | FR-PEC-01~04 |
| 证书数据/邮寄/个人申请 | FR-CERT-01~02 |
| 电子证照推送/重推/注销 | FR-EP-PUSH |

**出口**：核查完成隔天发证（DF-07）；推送可重试不重复。

---

### Phase 7 — 风控、公告与系统运营

| 能力 | FR |
|------|-----|
| 违纪/黑名单/历史资料解锁 | FR-VIO/BL/CA |
| 主管公告 + 个人公告已读 | FR-NOTICE |
| 操作日志查询（前端 Mock→真实） | FR-LOG-01 |
| 机考模拟入口 | FR-MOCK-01 |

**出口**：剩余 Mock 业务退役；GR-01/GR-02 验证通过。

---

### Phase 8 — 真实第三方联调

| 系统 | 模块 | 顺序 |
|------|------|:--:|
| 福建省数字身份 OAuth2.0 | third.auth | 1 |
| 主管 CAS/模拟登录 | third.auth | 2 |
| 非税支付 | third.pay | 3 |
| 海云天考务 | third.exam | 4 |
| 电子证照 | third.ecert | 5 |

**要求**：每项有契约测试、回调幂等、超时重试、故障注入证据。

---

### Phase 9 — 双库、性能、安全与发布

| 项 | 内容 |
|----|------|
| 双库回归 | Oracle 12c + 达梦 DM8 全量迁移与核心 SQL |
| 压测 | 报名高峰、支付回调、批量导入、统计导出 |
| 安全 | 越权矩阵、上传、注入、依赖漏洞、密钥扫描 |
| 运维 | Nginx/HTTPS、Redis、GridFS、Graylog、Actuator、Druid |
| 发布 | 小流量灰度；DB/应用回滚演练 |

**出口**：`quickstart.md` 全场景通过；质量门禁签字；回滚成功。

---

## 依赖与交付顺序

```text
Phase 0 → Phase 1 → Phase 2 → Phase 3 → Phase 4
                         └────→ Phase 5 → Phase 6
                 Phase 2/3 ──→ Phase 7
Phase 3/5/6/7 ───────────────→ Phase 8 → Phase 9
```

- Phase 2 是 Phase 3 配置前置；Phase 3 是 Phase 4~6 数据前置
- Phase 5 不得绕过「报名成功」基线独立上线
- Phase 7 子域可并行，但依赖 Phase 1 权限/日志/导入能力
- Phase 8 延后到内部契约与测试桩闭环后

---

## 验证策略

每个 FR 至少映射：**1 个自动化测试 + 1 个 quickstart 场景**。

| 层次 | 内容 |
|------|------|
| 单元 | 枚举、校验、状态守卫、金额/时间计算 |
| 集成 | Service 事务、幂等、personId 范围、Mapper 双库 |
| 契约 | OpenAPI path/响应/错误码/分页/上传下载 |
| 前端 | 组件、路由、错误提示、Mock 退役回归 |
| E2E | 主管配置 → 个人办理 → 主管审核闭环 |
| 故障 | 超时、重复回调、重试、日志脱敏 |

可执行步骤见 [quickstart.md](./quickstart.md)。

---

## 风险与缓解

| 风险 | 影响 | 缓解 |
|------|------|------|
| 后端业务基本为空 | 并行失控 | Phase 0/1 先建测试与基础设施 |
| 前端大量 Mock | UI 假象 | 每后端域同步迁移并删除 Mock |
| Oracle 开发 / 达梦生产 | 生产才暴露 SQL 问题 | 迁移与复杂 SQL 双库回归 |
| 第三方部分待确认 | 阻塞链路 | third 适配器 + 测试桩，Phase 8 联调 |
| 文档体量大 | 口径漂移 | 强制 FR/API/DDL 标识符挂接 |
| 高峰/批量压力未知 | 容量不足 | Phase 0 基准 + Phase 9 压测 |
| 配置含敏感信息 | 泄露 | Jasypt、环境隔离、提交前扫描 |

---

## Complexity Tracking

当前计划完全沿用既有模块与已定稿契约，**无宪章违规项**。

若后续提出以下变更，必须在本节记录理由、替代方案与批准人：

- 新增微服务或拆分应用
- 修改 `mgt/mgt-ddl.sql` / `exam/dict-ddl.sql` / `registrant-exam-manage`
- 升级 Java 8 / Spring Boot 2.7
- 引入数据库专有语法或弃用 `T_PERSON` 模型

---

## 附录：Spec 文档版本快照（2026-07-07）

| 文档 | 版本 |
|------|:--:|
| `2.srs.md` | v2.1 |
| `3.概要设计.md` | v2.4 |
| `4.详细设计.md` | v1.4 |
| `5.db-design.md` / DDL | v1.2 |
| `6.api.yaml` / `6.api.md` | v1.2 |
| `constitution.md` | v1.1.0 |
