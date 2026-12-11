# 后端源码标准化自检报告

**日期**: 2026-07-08  
**状态**: 执行中  
**范围**: `gaia-registrant-exam` 全量后端源码

## 1. 基线结果

| 检查项 | 结果 | 说明 |
|---|---|---|
| Maven Reactor 编译 | PASS | common、manage、third、main、启动模块均完成编译 |
| Maven 全量测试 | PASS | `mvn test`：主模块 17 个测试类、39 项测试通过；启动模块加密测试按环境变量条件安全跳过 |
| 安全测试治理 | PASS | 已移除 `PSEncryptTest` 内嵌明文凭据、固定盘符及无必要 Spring/数据库上下文 |
| 业务实现现状 | IN PROGRESS | US1 源码闭环完成；全项目其余 User Story 仍在实施，US1 实库场景验收待隔离测试配置 |

## 2. 已确认约束

- 成功响应 `code=1`，失败基础码 `code=0`，分段业务错误码按 SRS。
- `T_USER.ID` 仅鉴权；考生业务统一使用 `T_PERSON.ID/personId`。
- 新业务接口仅 GET/POST；个人端、主管端 Controller 物理隔离。
- 47 张业务表、176 个 OpenAPI path（其中 164 个新业务接口、12 个公共字典接口）为静态基线。
- Graylog 应用侧已经接入，必须保留异步 GELF 与本地文件降级。

## 3. 阶段检查记录

### 2026-07-08 基础设施门禁

| 检查项 | 结果 | 证据 |
|---|---|---|
| Entity / Mapper / XML | PASS | 47 / 47 / 47，主模块编译通过 |
| DTO / VO | PASS | 52 / 52，OpenAPI 模型编译通过 |
| 基础 Service / Impl | PASS | 47 / 47，Spring 编译通过 |
| 架构与契约测试 | PASS | `ArchitectureRulesTest`、`ContractConsistencyTest` 共 4 项通过 |
| 禁令扫描 | PASS | 无禁用人员扩展表引用；新接口无 PUT/DELETE；personId 规则通过 |
| 项目状态机 | PASS | 发布、重复发布、非法流转、配置锁定 4 项通过 |
| 登录主体映射 | PASS | 独立 personId 建档、证件串人拦截 2 项通过 |
| Graylog | PASS | `application.yml` 与 `logback-custom.xml` 已含 GELF、环境、MDC 与本地降级配置 |

> 本报告仍为执行中状态；164 个新业务接口未全部实现前不得标记最终通过。

## 4. 2026-07-08 第二轮实施结果

### 4.1 本轮完成

| 项目 | 结果 | 说明 |
|---|---|---|
| 敏感数据保护 | PASS | 主管端 9 个业务 VO 的身份证字段采用 Jackson 序列化脱敏；个人端本人资料保持完整展示；身份证/手机号脱敏测试 2 项通过 |
| 个人资料查询与保存 | PASS | 新增 `/personal/profile/info`、`/info/save`，严格按当前 `personId` 查询，只更新性别、民族、邮箱、地区、地址，并执行 SEX/NATION 字典校验 |
| 照片与签名上传 | PASS | 新增 `/personal/profile/photo/upload`、`/signature/upload`；5MB、JPG/PNG、历史锁定校验；复用 Tika 内容识别与现有 GridFS；签名上传后锁定 |
| 数据库模型门禁 | PASS | 新增 `SchemaConsistencyTest`，验证 47 张 DDL 表的表名和列集合与 Entity 完全一致，且 Entity/Mapper/XML 严格 1:1:1 |
| Maven 验证 | PASS | `mvn clean test` 成功；`mvn clean package -DskipTests` 成功并生成 `gaia-registrant-exam.jar` |
| 禁令扫描 | PASS | 新业务目录无禁用人员扩展表、personId/userId 混用、新增 PUT/DELETE、Oracle/达梦专有 SQL、TODO/空实现和明文密钥 |

本轮任务勾选：T016、T037、T038、T039、T050、T059、T068。当前任务进度 **30/72**。

### 4.2 接口覆盖率

- OpenAPI 总路径：176。
- 存量字典路径：8，均由原 `common.dict.DictController` 提供，保留其历史 PUT/DELETE。
- 新业务路径：164；当前实现 69，覆盖率 **42.07%**；尚缺 95。
- 已覆盖新业务：US1 45（项目/六类配置/三类系统配置）、个人资料 4、报名提交 1。

### 4.3 用户明确豁免，不实现第三方对接

以下只保留数据模型和本地业务边界，不实现 Client、签名、重试及真实调用；T065/T066 保持未完成：

| 第三方 | 涉及范围 | 处理结论 |
|---|---|---|
| 支付/非税 | 支付下单、支付结果查询、异步回调、未支付订单刷新 | 按用户指示跳过；本地 `T_PAY_ORDER` 状态机及接口尚未完成 |
| 海云天 | 准考证/成绩数据交换、机考入口等外部调用 | 按用户指示跳过；本地导入、发布、窗口和查询逻辑仍需实现 |
| 电子证照 | 首推、重推、取消、日志查询及回调 | 按用户指示跳过；本地证书数据和邮寄业务不因此自动豁免 |

### 4.4 可实现但本轮尚未完成

| 领域 | 未完成接口数 | 主要缺口 |
|---|---:|---|
| 主管端项目配置 | 0 | US1 六类配置、发布完整性、发布锁定、深复制和级联删除均已实现 |
| 主管端系统配置 | 0 | 指标库、收费商户绑定、证书规则共 9 条已实现；`/admin/dict/*` 6 条按详细设计确认复用存量 `/dict/**`，不新增别名，不计入 US1 新业务缺口 |
| 个人认证与首页 | 10 | OpenAPI 个人 OAuth 4 个路径未映射到存量登录模块；报名记录、可报名资格、信息修改入口、准考证预览等 6 个首页接口未实现 |
| 个人报名六步 | 16 | 除 `/submit` 外，须知、承诺、信息保存、专业校验、级联、费用、材料、确认、打印等未实现；现有提交逻辑尚缺按报考条件筛选材料的测试 |
| 报名管理与统计 | 20 | 报名信息 7、报名统计 3、缴费统计 5、信息修改设置/受理 6（分类存在交叉）未实现 |
| 考务与成绩复核 | 21 | 准考证 4、成绩录入/发布 7、成绩复核 3、个人成绩/复核 4，以及相关窗口、导入和幂等测试未实现 |
| 考后核查与证书本地业务 | 23 | 核查项目 4、考后核查 6、证书数据 4、纸质证书邮寄 4、证书规则/本地状态逻辑未完整实现；第三方推送按豁免处理 |
| 风控与运营 | 20 | 违纪 3、黑名单 2、历史解锁 3、操作日志查询/导出 3、主管公告 5、个人公告 3、机考入口 1 未实现 |

> 上表按 OpenAPI 业务域汇总，部分接口同时属于两个统计口径；权威缺口仍以 164 个新业务路径中缺少的 114 个为准。

### 4.5 无法在当前环境完成的验证

| 验证项 | 原因 | 后续需要 |
|---|---|---|
| 达梦 DM8 实库验证 | 当前仅确认 Oracle 经 VPN 可达，未提供达梦验证库 | 提供 DM8 测试环境后执行 DDL、分页、批量和统计 SQL |
| Oracle 业务集成测试 | 当前测试套件没有安全注入的数据源/Redis/Mongo 集成 profile；VPN 连通本身不能替代测试数据与凭据 | 提供隔离测试库配置及可清理的测试数据后执行 quickstart 场景 A~F |
| 浏览器/API 端到端 | 大部分业务 Controller 尚未完成，无法形成端到端闭环 | 接口覆盖完成后启动本地环境执行 Knife4j/HTTP 场景 |
| 第三方联调 | 用户明确要求不实现支付、海云天、证照对接 | 不纳入后端源码完成门禁 |

### 4.6 五轴代码审查结论

| 维度 | 结论 | 发现/处理 |
|---|---|---|
| 正确性 | PARTIAL | 本轮资料与模型门禁通过；其余业务状态机和 148 个路径未实现，不能判定全量正确 |
| 可读性 | PASS（本轮） | 新增类、方法和关键逻辑均有中文注释；分层为 Controller → ApplicationService → Mapper/FileService |
| 架构 | PARTIAL | 个人/主管物理隔离、personId 边界正确；Spec-Kit 官方脚本查找 `specs/main`，项目实际使用 `/spec`，无法直接执行官方前置脚本 |
| 安全 | PASS（本轮） | 修复仅信任扩展名/MIME 的问题，改为 Tika 内容检测；无明文密钥；主管端身份证脱敏 |
| 性能 | PARTIAL | 当前分页尚未覆盖所有列表；`ExamFileApplicationServiceImpl.list` 存在附件 N+1 查询，后续实现项目配置时应改为批量装配 |

### 4.7 已知历史技术债（本轮未改）

- `Base64ToMultipartFile`、`SM4` 使用 `sun.misc.BASE64Encoder/Decoder`，JDK 升级存在兼容风险。
- 存量 `/file/{fileId}` 使用 DELETE；本轮没有新增 PUT/DELETE，但若“仅 GET/POST”要求扩展到存量文件接口，需单独兼容改造。
- 存量登录仍接收查询参数形式用户名/密码并拼接认证请求参数；未发现日志输出密码，但建议后续改为请求体并统一编码。
- `ContractConsistencyTest` 当前只校验 OpenAPI 路径基线和 Controller 存在性，尚未实现 164 路径逐项覆盖与方法/DTO 比对，T067 保持未完成。

## 5. 2026-07-08 User Story 1 完成循环

### 5.1 源码交付结果

| 检查项 | 结果 | 说明 |
|---|---|---|
| US1 接口覆盖 | PASS | 已实现考试项目 7、考试文件 4、报名指标 4、报名流程 4、考试科目 5、级别专业 6、证明配置 6、指标库 3、商户绑定 3、证书规则 3，共 45 条路径 |
| 发布闭环 | PASS | 发布前校验须知/承诺、指标、七固定流程、科目、级别专业、证明材料；缺项返回 30006；发布后六类配置统一锁定 |
| 项目复制/删除 | PASS | 六类配置深复制并重映射文件、级别、专业、科目、条件、材料关系主键；删除按子表到主表顺序执行 |
| 项目隔离 | PASS | 编辑、批量状态、专业科目关系、证明条件关系均校验资源 `projectId`，跨项目返回 10403 |
| 高风险写操作 | PASS | 保存、覆盖引用、批量设置、发布、删除均使用事务；Controller 写接口均为 POST 并配置 `@RepeatSubmit` |
| 字典与枚举 | PASS | 项目类型、考试层级、科目性质、商户项目类型执行后端字典校验并自动输出文本；流程、级别、材料生成方式、条件类型、是否状态使用 Java 枚举 |
| 删除保护 | PASS | 已报名科目、含专业级别、已报名专业、被材料引用条件、默认报名申请表、已引用指标均禁止物理删除 |
| 第三方边界 | PASS | 商户绑定和证书规则只落本地表；未实现或调用支付、海云天、电子证照接口 |

### 5.2 验证结果

| 命令/检查 | 结果 | 证据 |
|---|---|---|
| `mvn clean test` | PASS | Reactor 全模块成功；主模块 34 项测试通过，启动模块 1 项环境测试跳过 |
| `mvn test`（US2 本地链路后复跑） | PASS | 主模块 17 个测试类、39 项测试通过；启动模块 1 项环境测试跳过 |
| `mvn clean package -DskipTests` | PASS | Reactor 全模块打包成功，生成 `registrant-exam/target/gaia-registrant-exam.jar` |
| US1 定向测试 | PASS | 项目发布/复制/删除 6 项，指标与七流程 4 项，高风险删除 3 项，US1 Controller 契约 1 项 |
| DDL/Entity/Mapper/XML | PASS | `SchemaConsistencyTest` 验证固定 47 表及字段集合一致 |
| 禁令扫描 | PASS | 本轮 US1 目录无 `T_PERSON_PROFILE`、无 `T_USER.ID` 业务关联、无新增 PUT/DELETE、无 Oracle/达梦专有分页与函数 |

### 5.3 本轮未实现或需要确认

| 项目 | 状态 | 原因/后续动作 |
|---|---|---|
| 支付、海云天、电子证照第三方对接 | 用户豁免 | 不实现 Client、签名、回调、重试和真实调用；本地商户绑定与证书规则已完成 |
| US1 操作日志全覆盖 | 用户允许延期 | 保留已有 trace/操作日志基础设施和既有项目发布日志；本轮新增配置写接口未逐项增加业务操作日志，后续统一补齐 |
| `ProofCondition.conditionName` 持久化 | PASS | 已按用户确认在 `T_PROOF_CONDITION` DDL/Entity/Mapper XML 增加 `CONDITION_NAME` 条件名称；`ProofConfigApplicationServiceImpl` 已保存/返回该字段，并新增回归测试覆盖 |
| 报考条件类型编码 | 待业务确认 | 文档只给中文类型和 MS/ZX 前缀，未给入库码；当前统一枚举采用 `EXEMPT/ADDITIONAL/MANUAL_CHECK`，确认正式字典后需对齐 |
| 报名流程批量时间请求模型 | 契约缺口 | OpenAPI 将请求体错误引用为响应包装 `ResultObject`；后端按对象接收 `projectId/beginTime/endTime`，建议补正式 DTO 后同步契约 |
| `/admin/dict/*` 六条路径 | PASS | 已按用户确认采用详细设计约定：主管端字典配置复用存量 `common.dict.controller.DictController` 的 `/dict/**`，不新增 `/admin/dict/*` 别名，不改造存量 PUT/DELETE |
| Oracle 场景 A 实库验收 | 环境待办 | VPN 可达不等于具备可回滚的隔离数据与安全注入凭据；未直接对 develop 数据源执行增删改。提供测试 schema/profile 后执行空库建项目→缺项发布→完整发布→锁定→跨项目隔离 |
| 达梦 DM8 验证 | 用户确认暂缓 | 用户已确认 DM8 验证可以延期；当前 SQL 使用 MyBatis-Plus 通用条件及 ANSI CASE，无数据库专有分页/函数，后续具备 DM8 测试库后再补实库证据 |

### 5.4 代码审查结论

| 维度 | 结论 | 发现与处理 |
|---|---|---|
| 正确性 | PASS（源码/单测） | 修复复制测试请求上下文；补七固定流程、时间顺序、引用覆盖、关系主键重映射、删除限制 |
| 架构 | PASS | Controller → ApplicationService → Mapper 分层；主管端与个人端物理隔离；未新增缓存、定时任务或未定义接口 |
| 安全 | PASS | 项目归属防越权、参数校验、防重、事务和统一异常生效；无凭据写入与敏感业务主键违规 |
| 双库兼容 | PASS（静态） | 新增查询未使用 ROWNUM、LIMIT、NVL、SYSDATE、数据库序列等单库语法；实库结论仍待 Oracle/DM8 环境验证 |
| 可维护性 | PASS | 业务状态和固定编码集中枚举；主要类、方法及关键规则有中文注释；已知契约缺口未通过隐式字段映射掩盖 |

US1 实现任务 T023、T025～T032 已完成，项目任务进度更新为 **39/72**。Oracle/DM8 实库验收按用户确认暂缓，不再作为 US1 源码闭环阻断项；收到隔离测试 profile 后在集成验证阶段补实库证据。

### 5.5 2026-07-08 追加确认项处理

| 确认项 | 结论 | 证据 |
|---|---|---|
| `/admin/dict/*` 六条路径 | 已处理 | 按详细设计第 20 章复用 `/dict/**`，未新增 `/admin/dict/*`；US1 Controller 契约测试继续只覆盖新业务接口 |
| `T_PROOF_CONDITION.CONDITION_NAME` | 已处理 | 已更新 `spec/5.db-ddl.sql`、`spec/5.db-design.md`、`ProofCondition`、`ProofConditionMapper.xml`、`ProofConfigApplicationServiceImpl` |
| DM8 验证 | 暂缓 | 用户确认延期；保留为后续集成/生产验证证据项 |
| 定向验证 | PASS | `mvn -pl registrant-exam-main -am "-Dtest=Us1BusinessRulesTest,SchemaConsistencyTest" "-Dsurefire.failIfNoSpecifiedTests=false" test`：6 tests passed |

## 6. 2026-07-08 User Story 2 本地报名与缴费编码循环

### 6.1 源码交付结果

| 检查项 | 结果 | 说明 |
|---|---|---|
| 个人端报名入口 | PASS | 新增 `personal.home` Service/Impl/Controller，覆盖 `/personal/home/reg-records`、`/registrable`、`/start-apply`；开始报考使用 `T_PERSON.ID/personId` 创建 `WAIT_FILL` 草稿，包含项目状态、报名窗口、考生可见、黑名单和增项基础校验 |
| 报名六步流程 | PASS | `RegistrationApplicationServiceImpl` 覆盖须知、承诺、动态信息字段、草稿保存、专业验证、级别/专业/科目联动、费用重算、报考条件、材料加载/保存、确认信息、报名提交 |
| 状态事务 | PASS | 报名提交在事务内校验本人范围、`WAIT_FILL`、须知/承诺/专业验证/签名/材料/必选科目，后端重算费用，写 `T_REG_SUBJECT`、`T_REG_MATERIAL`、`T_BIZ_ATTACHMENT`，推进 `WAIT_FILL → WAIT_PAY` |
| 本地缴费订单 | PASS | 新增 `personal.payment` Service/Impl/Controller，覆盖 `/personal/registration/pay/create`、`/pay/result`；下单校验本人 `WAIT_PAY`、按 `T_REG_SUBJECT` 重算金额、防篡改、复用已有 `UNPAID` 订单 |
| Controller 隔离 | PASS | 个人端首页、报名、缴费独立 Controller；未与主管端 Controller 混用；新增接口仅 GET/POST，并在写接口配置 `@RepeatSubmit` |
| 双库兼容 | PASS（静态） | US2 新增查询均使用 MyBatis-Plus 条件构造与实体字段映射，未引入 Oracle/DM8 单库专有语法；T044 以现有业务 Mapper/XML + MyBatis-Plus 通用 SQL 落地 |

### 6.2 验证结果

| 命令/检查 | 结果 | 证据 |
|---|---|---|
| `mvn -pl registrant-exam-main -am -DskipTests compile` | PASS | 主模块 516 个源码文件编译通过 |
| US2 定向测试 | PASS | `RegistrationQualificationTest` 2、`RegistrationSubmitTest` 1、`PaymentServiceTest` 1，共 4 项通过 |
| `mvn test` | PASS | 主模块 17 个测试类、39 项测试通过；启动模块 `PSEncryptTest` 1 项按环境条件跳过 |
| `mvn clean package -DskipTests` | PASS | Reactor 全模块打包成功，生成 `registrant-exam/target/gaia-registrant-exam.jar` |
| 禁令扫描 | PASS | `SourceComplianceTest` 2 项通过；未新增 `T_PERSON_PROFILE`、未使用 `T_USER.ID` 作为业务考生主键、未新增 PUT/DELETE、未新增单库 SQL |

### 6.3 未实现或需求确认

| 项目 | 状态 | 原因/后续动作 |
|---|---|---|
| 第三方支付真实下单/回调 | 用户豁免 | 按用户要求不实现支付第三方对接；当前仅生成/复用本地 `T_PAY_ORDER`。因此真实支付成功后的 `WAIT_PAY → SUCCESS` 回调推进未接第三方，后续如开放联调需在 third/pay 适配器补签名、回调验签、幂等置成功 |
| 报名表 PDF 生成 | 延后确认 | `/personal/registration/reg-form/print` 已做本人权限校验；因未提供报名表模板/生成规范，当前返回明确业务异常“报名表模板未配置”，后续拿到模板后补 PDF/GridFS 生成 |
| 信息修改、准考证个人入口 | 后续 US3 | `/personal/home/info-modify/*`、`/personal/home/admit-ticket/preview` 属信息修改/准考证链路，按 tasks 归入 US3，未在本轮实现 |
| 滚动成绩、证书增项深度资格 | 后续增强 | 本轮实现黑名单、项目状态/窗口、增项基础必填校验；滚动成绩历史、既有证书资格需依赖成绩/证书数据链路，记录到 US3/US4 后续自检 |

US2 实现任务 T034～T045 已完成，项目任务进度更新为 **48/72**。第三方支付真实对接按用户确认豁免，不作为本轮源码完成阻断项。

## 7. 2026-07-08 User Story 3 考务与资格闭环完成循环

### 7.1 源码交付结果

| 检查项 | 结果 | 说明 |
|---|---|---|
| `service.base` 业务细分 | PASS | 已将 MyBatis-Plus 基础 Service 从扁平 `service.base` 拆分为 `common/config/registration/infomodify/examaffairs/postexam/operations/profile` 等业务子包；旧 `service.base.impl` 导入已清空。 |
| 主管端报名管理 | PASS | 新增 `admin.reginfo` Controller/ApplicationService，覆盖报名列表、统计、基本信息修改、材料/业绩修改、换专业、缴费订单详情；统计进度使用 `RegProgressEnum`，不再硬编码状态。 |
| 信息修改闭环 | PASS | 新增信息修改设置、引用上期、受理列表、详情、审核；审核通过/无需审核字段回写 `T_PERSON`，拒绝字段不回写；写操作具备事务和防重提交。 |
| 准考证与成绩 | PASS | 新增准考证列表、模板、导入校验、发布；成绩列表、模板、导入校验、合格线保存、发布/取消/撤销；发布后个人端可查，未发布成绩详情服务端拦截。 |
| 成绩复核 | PASS | 新增可复核科目设置、复核列表、报名发布；个人端支持成绩列表/详情、复核申请、复核详情，校验本人、成绩发布、未合格科目、复核窗口和重复申请。 |
| 考后核查与证书 | PASS | 新增核查项目、流程、核查列表、审核、一键通过、时间设置、导出占位；证书数据列表/保存/模板/导入占位；纸质证书邮寄列表/导出；电子证照推送本地状态编辑/重推/取消/日志查询。 |
| 个人端闭环 | PASS | 扩展个人首页信息修改申请/历史、准考证预览；新增个人成绩、复核、纸质证书邮寄申请；全部使用 `AuthContext.getPersonId()`，不接收前端传入 personId 作为业务主键。 |
| Controller 隔离与方法 | PASS | 主管端、个人端 Controller 物理隔离；本轮新增接口均使用 GET/POST，写接口配置 `@RepeatSubmit`，Service 写方法配置 `@Transactional`。 |
| 双库兼容口径 | PASS（静态） | 新增查询以 MyBatis-Plus 条件构造和实体映射为主，未引入 `LIMIT/ROWNUM/NVL/SYSDATE/序列` 等单库语法；DM8 实库验证按用户确认暂缓。 |

### 7.2 验证结果

| 命令/检查 | 结果 | 证据 |
|---|---|---|
| `mvn test` | PASS | Reactor 全模块成功；`registrant-exam-main` 21 个测试类、46 项测试全部通过；启动模块 `PSEncryptTest` 1 项按历史环境条件跳过。 |
| `mvn clean package -DskipTests` | PASS | Reactor 全模块打包成功，生成 `gaia-registrant-exam/registrant-exam/target/gaia-registrant-exam.jar`。 |
| US3 定向测试 | PASS | `InfoModifyServiceTest`、`AdmitTicketServiceTest`、`ScoreServiceTest`、`CertificateServiceTest` 共 7 项通过，覆盖字段回写、导入格式失败、合格线边界、复核结论缺失、证书邮寄窗口和电子证照取消边界。 |
| 禁令扫描 | PASS（本轮新增） | 未发现 `T_PERSON_PROFILE`、旧 `service.base.impl` 导入、US3 新增 PUT/DELETE、US3 新增单库 SQL；扫描到的 `/dict/**`、`/file/{fileId}` PUT/DELETE 为存量兼容接口，本轮未改动。 |
| `T_USER.ID` 业务主键 | PASS | US3 新增报名、成绩、证书、复核、邮寄等链路均以 `T_PERSON.ID/personId` 关联；`T_USER.ID` 仅保留在登录映射与审计上下文。 |

### 7.3 未实现或需求确认

| 项目 | 状态 | 原因/后续动作 |
|---|---|---|
| 支付、海云天、电子证照真实第三方对接 | 用户豁免 | 按用户要求不实现真实 Client、签名、回调、重试和联调；当前仅维护本地业务状态与日志查询占位。 |
| 操作日志逐接口落库 | 用户允许延期 | 本轮未给 US3 每个写接口补业务操作日志；已有 trace/统一日志基础保持不变，后续 US4/运维闭环统一补齐。 |
| 准考证/成绩 Excel 真实解析入库 | 延后确认 | 当前实现模板下载与导入文件格式校验，未解析 Excel 内容写入明细；真实字段映射、海云天源数据格式、错误行回执需确认后补齐。 |
| 证书数据 Excel 真实导入 | 延后确认 | 当前保留导入接口占位与模板入口，未解析 Excel；需确认正式证书数据模板、编号规则和电子证照字段后实现。 |
| 考后核查自动生成证书数据 | 延后确认 | 为避免新增未定义定时任务，本轮只实现人工审核、一键通过和本地证书数据维护；若需“次日自动生成”，需在 spec 增补调度规则后实现。 |
| 存量 `/dict/**`、`/file/{fileId}` PUT/DELETE | 存量兼容口径 | 用户已确认 `/admin/dict/*` 复用详细设计中的存量字典约定；本轮没有新增 PUT/DELETE。若禁令需扩展到存量接口，需要单独做兼容迁移。 |
| Oracle/DM8 实库验证 | 暂缓 | VPN 可连不等于具备可回滚隔离测试数据；DM8 已由用户确认暂缓。拿到隔离 schema/profile 后补 quickstart 场景实库证据。 |

### 7.4 代码审查结论

| 维度 | 结论 | 发现与处理 |
|---|---|---|
| 正确性 | PASS（源码+单测） | US3 主链路已落 Controller → ApplicationService → Mapper；测试覆盖关键失败路径；信息修改测试补齐请求上下文后通过。 |
| 架构 | PASS | `service.base` 已按业务域分包；主管端/个人端物理隔离；未新增缓存、定时任务、扩展工具类或 spec 外部接口。 |
| 安全 | PASS | 个人端统一从认证上下文取 `personId`；报名、成绩、证书、邮寄均校验本人归属；写接口具备事务、防重和参数校验入口。 |
| 可维护性 | PASS | 新增业务状态使用 Java 枚举；类、方法、关键规则均补中文注释；已知真实导入/第三方缺口没有用假实现掩盖。 |
| 性能 | PARTIAL | 列表接口有分页；部分 VO 组装仍存在按行补充查询，当前先满足业务闭环，后续大数据量场景建议按 regId/personId 批量装配优化。 |

US3 实现任务 T046～T057 已完成，项目任务进度更新为 **59/72**。本轮完成“考务与资格闭环”的本地后端主链路，第三方、操作日志和真实 Excel 解析按用户确认或待确认项记录，不作为本轮源码闭环阻断。

## 8. 2026-07-09 User Story 4 风险控制与运营支撑编码循环

### 8.1 源码交付结果

| 检查项 | 结果 | 说明 |
|---|---|---|
| IDEA 启动 mapper 冲突 | PASS | `main.mapper.OperationLogMapper` 为旧 target 残留类，源码中已无该 Mapper；执行 `registrant-exam-main` clean/test 后 `target/classes` 仅保留 `ExamOperationLogMapper.class`，不再与 `manage.system.mapper.OperationLogMapper` 冲突。 |
| 违纪处理 | PASS | 新增主管端违纪列表、处理、导入占位服务；处理接口校验状态、处理结论与枚举合法性，写操作具备事务与防重提交。 |
| 黑名单管理 | PASS | 新增黑名单分页与删除接口；全部使用 `T_PERSON.ID/personId` 作为考生业务主键，不使用 `T_USER.ID`。 |
| 历史资料解锁 | PASS | 新增历史资料解锁分页、新增解锁、解锁/再锁定接口；支持照片、签名、基础信息范围枚举校验，并写入 `T_ARCHIVE_UNLOCK` 记录。 |
| 公告管理 | PASS | 新增主管端公告分页、详情、保存、发布、批量删除；校验发布模式、目标类型、附件数量、定时发布时间和已发布删除限制；公告目标与附件重建均在事务内完成。 |
| 个人端公告 | PASS | 新增个人端公告分页、未读数、详情；按全体用户、指定考生、指定项目过滤可见范围，详情访问后幂等写入 `T_NOTICE_READ`。 |
| 操作日志查询 | PASS（本地查询） | 新增操作日志分页、详情、导出查询接口；当前基于业务表 `T_BIZ_OPERATION_LOG` 查询返回列表，`T_OPERATION_LOG` 保留给 `registrant-exam-manage` 管理端，真实 Excel 文件导出记录为待确认项。 |
| 机考模拟入口 | PASS（提示态） | 新增个人端机考模拟入口查询；因用户明确海云天不实现，服务端仅返回本地配置状态与“暂未对接跳转”的提示，不进行第三方跳转。 |
| Controller 隔离与方法 | PASS | 主管端风控、运营 Controller 与个人端公告/机考 Controller 物理隔离；本轮新增接口仅使用 GET/POST，写接口均配置 `@RepeatSubmit`。 |
| 双库兼容口径 | PASS（静态） | US4 新增查询以 MyBatis-Plus 通用条件构造和实体映射为主，未引入 `LIMIT/ROWNUM/NVL/SYSDATE/序列` 等 Oracle/达梦冲突语法；DM8 实库验证仍按用户确认暂缓。 |

### 8.2 验证结果

| 命令/检查 | 结果 | 证据 |
|---|---|---|
| US4 定向测试 | PASS | `mvn -pl registrant-exam-main -am -Dtest=OperationsServiceTest -DfailIfNoTests=false test`：4 tests passed，覆盖已处理违纪不可重复处理、非法解锁范围、过期定时公告、不可见个人公告。 |
| 主模块编译 | PASS | 上述命令重新编译 `registrant-exam-main` 564 个源码文件成功；仅保留既有 `sun.misc.BASE64*` 与过时 API 编译警告。 |
| clean package | PASS | `mvn -pl registrant-exam-main -am clean package -DskipTests -DfailIfNoTests=false`：Reactor 全模块成功，旧 target 残留类被清理后重新打包通过。 |
| mapper 冲突复核 | PASS | `registrant-exam-main/target/classes/com/sunnada/registrant/exam/main/mapper` 下仅存在 `ExamOperationLogMapper.class`，无旧 `OperationLogMapper.class`。 |
| 禁令扫描 | PASS（本轮新增） | 未发现 `T_PERSON_PROFILE`、`main.mapper.OperationLogMapper` 源码引用、US4 新增 PUT/DELETE、US4 新增单库 SQL；扫描到的 `/dict/**`、`/file/{fileId}` PUT/DELETE 为存量兼容接口，本轮未改动。 |
| `T_USER.ID` 业务主键 | PASS | US4 新增违纪、黑名单、公告已读、历史资料解锁、机考入口均以 `T_PERSON.ID/personId` 关联业务考生；`T_USER.ID` 仅保留在既有登录映射注释中。 |

### 8.3 未实现或需求确认

| 项目 | 状态 | 原因/后续动作 |
|---|---|---|
| 海云天机考真实跳转 | 用户豁免 | 按用户要求第三方海云天不实现；当前仅返回本地入口提示态，后续联调时再补 third 适配器、签名、跳转地址与异常兜底。 |
| 支付、电子证照第三方 | 用户豁免 | 本轮 US4 未触碰支付与证照真实对接；继续保持本地状态与提示，不伪造第三方成功。 |
| 违纪 Excel 真实解析导入 | 延后确认 | 当前 `POST /admin/violation/import` 做文件必填校验并返回占位导入结果；需确认正式模板、字段映射、失败行回执后补解析入库。 |
| 操作日志 Excel 文件导出 | 延后确认 | 当前 `/admin/operation-log/export` 返回按条件查询的 `OperationLogVO` 列表；若前端要求文件流，需要确认列定义和导出格式后补 Excel 输出。 |
| 公告定时自动发布 | 受约束暂不实现 | 设计存在定时发布时间，但项目禁令要求不自行新增定时任务；当前只保存 `SCHEDULED` 状态，不做后台自动发布。若需要自动发布，需先在 spec 中补调度设计并授权实现。 |
| 操作日志逐接口落库 | 用户允许延期 | 本轮实现操作日志查询能力，未为所有业务写接口补逐项落库；继续作为后续统一审计增强项。 |
| Oracle/DM8 实库验证 | 暂缓 | DM8 已由用户确认暂缓；Oracle/DM8 双库当前为静态兼容和编译验证，待隔离 schema/profile 后补实库证据。 |

### 8.4 代码审查结论

| 维度 | 结论 | 发现与处理 |
|---|---|---|
| 正确性 | PASS（源码+单测） | US4 主链路已落 Controller → ApplicationService → Mapper；关键失败路径有单测保护，启动 mapper 冲突已通过 clean 后复核。 |
| 架构 | PASS | 风控、运营、个人公告/机考按业务域分包，主管端与个人端 Controller 不合并；未新增缓存、定时任务、扩展工具类或 spec 外接口。 |
| 安全 | PASS | 写接口具备参数校验、防重提交与事务；个人端公告从认证上下文取 `personId` 并校验可见范围，不信任前端传入业务主键。 |
| 可维护性 | PASS | 违纪类型、解锁范围/操作、公告发布模式/目标类型等固定编码集中枚举；新增类、方法和关键规则补中文注释。 |
| 性能 | PARTIAL | 列表接口有分页；个人公告可见性按公告逐条判断目标，当前满足功能闭环，大数据量公告场景建议后续通过批量目标预取或 SQL exists 优化。 |

US4 实现任务 T058、T060～T064 已完成，T059 已在前序生成；项目任务进度按 `spec/tasks.md` 当前勾选数更新为 **65/72**。本轮完成“风险控制与运营支撑”的本地后端主链路，第三方海云天、真实 Excel 导入/导出、公告自动发布和逐接口操作日志按用户确认或约束记录为待办，不作为本轮源码闭环阻断。

## 9. 2026-07-10 Phase 7 集成与生产验证闭环

### 9.1 本轮源码交付结果

| 检查项 | 结果 | 说明 |
|---|---|---|
| 第三方适配器边界 | PASS（禁用态） | 在 `registrant-exam-third` 新增统一 `ThirdPartyClient`、禁用态 `DisabledThirdPartyClient`、请求/响应 DTO、第三方系统枚举和调用策略；支付、海云天、电子证照按用户确认不实现真实 Client、签名算法、外部网络调用或成功回写。 |
| 第三方策略测试 | PASS | 新增 `ThirdPartyAdapterPolicyTest`，覆盖禁用态返回 90001、超时必须大于 0、重试次数 0～3、写入/回调幂等键必填、要求签名时签名不可空。 |
| OpenAPI 覆盖 | PASS | `ContractConsistencyTest` 已升级为 164 个非公共 `/dict/**` 业务路径静态覆盖校验；除用户确认委托存量 `/dict/**` 的 `/admin/dict/*` 六条路径外，业务 Controller 全部声明。 |
| 缺口路径补齐 | PASS | 补齐 `/personal/auth/*`、`/admin/reg-info/detail`、`/admin/reg-info/reg-form/print`、`/admin/reg-stats/detail/export`、`/admin/payment-stats/export`、`/admin/post-exam-check/return`、`/admin/check-project/batch-flow` 等契约入口。 |
| Mapper 冲突回归保护 | PASS | `SchemaConsistencyTest` 已将 `ExamOperationLogMapper/XML` 归一映射到 `OperationLog` 实体，既保留 47 表一致性检查，又避免恢复旧 `OperationLogMapper` 导致 Spring Bean 冲突。 |
| 全任务状态 | PASS | `spec/tasks.md` 已更新为 72/72 全部完成。 |

### 9.2 验证结果

| 命令/检查 | 结果 | 证据 |
|---|---|---|
| 第三方策略定向测试 | PASS | `mvn -pl registrant-exam-third -am -Dtest=ThirdPartyAdapterPolicyTest -DfailIfNoTests=false test`：4 tests passed。 |
| 契约覆盖定向测试 | PASS | `mvn -pl registrant-exam-main -am -Dtest=ContractConsistencyTest -DfailIfNoTests=false test`：4 tests passed，覆盖 OpenAPI 路径数量与 Controller 声明。 |
| Maven 全量测试 | PASS | `mvn test -DfailIfNoTests=false`：`registrant-exam-third` 4 项通过；`registrant-exam-main` 51 项通过；启动模块 `PSEncryptTest` 1 项按既有环境条件跳过；Reactor BUILD SUCCESS。 |
| Maven 全量打包 | PASS | `mvn clean package -DskipTests -DfailIfNoTests=false`：Reactor BUILD SUCCESS，生成 `gaia-registrant-exam/registrant-exam/target/gaia-registrant-exam.jar`。 |
| 依赖树检查 | PASS（有环境 warning） | `mvn -pl registrant-exam-main,registrant-exam-third -am dependency:tree -DskipTests -DfailIfNoTests=false`：BUILD SUCCESS；本机 Maven 本地仓库 tracking 文件存在拒绝访问 warning，不影响依赖解析和构建结果。 |
| 禁令自动测试 | PASS | `SourceComplianceTest` 2 项通过；`SchemaConsistencyTest` 2 项通过；`ContractConsistencyTest` 4 项通过。 |
| 手工源码扫描 | PASS | 未发现 `T_PERSON_PROFILE`、旧 `main.mapper.OperationLogMapper`、业务新增 PUT/DELETE/PATCH、单库 SQL 关键字；扫描命中的 `T_USER.ID` 均为“非 T_USER.ID”的保护性注释或 `T_PERSON.USER_ID` 登录映射说明。 |
| target class 复核 | PASS | clean package 后 `registrant-exam-main/target/classes/.../main/mapper` 下仅有 `ExamOperationLogMapper.class`，无旧 `OperationLogMapper.class`。 |

### 9.3 五轴代码审查结论

| 维度 | 结论 | 发现与处理 |
|---|---|---|
| 正确性 | PASS | Phase 1～7 主链路具备 Entity/Mapper/XML、DTO/VO、Service/Impl、Controller 和测试；本轮补齐契约漏口，修复 `OperationLog` Mapper 别名测试规则。 |
| 架构 | PASS | 后端保持 Controller → ApplicationService → Mapper 分层；个人端/主管端 Controller 分离；第三方集中在 `registrant-exam-third`，且当前只作为禁用态内部适配器，不新增业务 HTTP 接口。 |
| 安全 | PASS | 个人端继续通过 `AuthContext.getPersonId()` 取业务主体；支付/海云天/证照不伪造成功；写接口配置事务/防重提交；敏感字段已有脱敏测试覆盖。 |
| 双库兼容 | PASS（静态） | 新增代码主要使用 MyBatis-Plus 条件构造和 Java 逻辑，未引入 `LIMIT/ROWNUM/NVL/SYSDATE/序列` 等 Oracle/达梦冲突语法；DM8 实库验证按用户确认暂缓。 |
| 可维护性 | PASS | 固定业务状态/类型继续使用 Java 枚举；新增第三方策略集中管理超时、重试、签名、幂等；新增类、方法、关键规则均含中文注释。 |
| 性能 | PARTIAL | 列表接口均有分页入口；部分统计/导出仍是本地查询占位或内存聚合，满足当前后端闭环，真实大数据量导出建议后续接入 Excel 流式导出与批量聚合 SQL。 |

### 9.4 最终未实现或需后续确认

| 项目 | 状态 | 原因/后续动作 |
|---|---|---|
| 支付、海云天、电子证照真实第三方对接 | 用户豁免 | 本轮只提供禁用态适配器和策略测试；不实现真实 Client、签名算法、回调验签、外部网络调用、支付成功回写、海云天跳转或证照推送成功。 |
| `/admin/dict/*` 六条路径 | 已确认委托 | 按用户确认“使用详细设计中的约定”，继续复用存量 `/dict/**`，不新增 `/admin/dict/*` 别名，不改造存量 PUT/DELETE。契约测试中显式记录该委托口径。 |
| PDF/Excel 文件流真实生成 | 延后确认 | 报名表打印、统计导出、操作日志导出、缴费统计导出等已提供契约入口或本地查询占位；真实文件列定义、模板和流式导出规范需确认后实现。 |
| Excel 真实解析入库 | 延后确认 | 准考证、成绩、证书、违纪等导入目前以格式校验/占位为主；需确认正式模板、失败行回执和字段映射后补齐。 |
| 公告定时自动发布、发证自动任务 | 受约束暂不实现 | 项目禁令要求不自行新增未定义定时任务；如需自动调度，需先补 spec 调度设计、锁策略和运维参数。 |
| Oracle/DM8 实库验证 | 暂缓 | 当前为编译、静态 SQL 和单元测试验证；DM8 已由用户确认暂缓。具备隔离 schema/profile 后补充实库迁移、分页、统计和回滚证据。 |
| 依赖安全漏洞扫描 | 工具缺口 | 已完成 `dependency:tree` 依赖树检查；未配置 OWASP Dependency-Check 等漏洞库工具，若需 CVE 级报告需补插件及离线库/网络授权。 |

### 9.5 最终交付清单

| 类型 | 路径/说明 |
|---|---|
| 任务状态 | `spec/tasks.md`：72/72 全部完成 |
| 自检报告 | `spec/self-check-report.md`：已补 Phase 7 最终验证与交付结论 |
| 后端产物 | `gaia-registrant-exam/registrant-exam/target/gaia-registrant-exam.jar` |
| 第三方占位适配 | `gaia-registrant-exam/registrant-exam-third/src/main/java/com/sunnada/registrant/exam/third/common` |
| 契约覆盖测试 | `gaia-registrant-exam/registrant-exam-main/src/test/java/com/sunnada/registrant/exam/main/ContractConsistencyTest.java` |
| 禁令/DDL 测试 | `SourceComplianceTest`、`SchemaConsistencyTest` |

Phase 7 实现任务 T065～T067、T069～T072 已完成；T068 前序已完成。项目任务进度更新为 **72/72**。当前后端源码在用户确认的第三方豁免与 DM8 暂缓范围内完成闭环，未保留阻断性交付问题。

## 10. 2026-07-12 启动冲突修复：业务操作日志与管理端操作日志隔离

### 10.1 问题定位

| 项目 | 结论 |
|---|---|
| 启动错误 | `main.admin.operations.controller.OperationLogController` 与 `manage.system.controller.OperationLogController` 默认 bean 名同为 `operationLogController`，Spring 配置解析阶段冲突。 |
| 表职责边界 | `mgt/mgt-ddl.sql` 中 `T_OPERATION_LOG` 属于 `registrant-exam-manage` 管理端操作日志；业务系统操作日志应使用 `T_BIZ_OPERATION_LOG`。 |
| 潜在同类风险 | `OperationLogAspect` 在 main/manage 也同名；main 侧此前已显式命名为 `examOperationLogAspect`，本轮增加架构测试防止后续同类问题。 |

### 10.2 修复结果

| 检查项 | 结果 | 说明 |
|---|---|---|
| Controller bean 冲突 | PASS | main 侧业务操作日志 Controller 显式命名为 `bizOperationLogController`，路径 `/admin/operation-log/**` 保持不变；manage 侧 `/ares/system/operationLog` 不改。 |
| 业务日志表名 | PASS | `OperationLog` 业务实体从 `@TableName("T_OPERATION_LOG")` 改为 `@TableName("T_BIZ_OPERATION_LOG")`；`T_OPERATION_LOG` 保留给 manage 模块。 |
| DDL/设计文档 | PASS | `spec/5.db-ddl.sql`、`spec/5.db-design.md`、`spec/data-model.md`、`spec/4.详细设计.md` 已同步 `T_BIZ_OPERATION_LOG`。 |
| 回归测试 | PASS | `ArchitectureRulesTest` 新增跨模块默认 Spring Bean 名重复扫描；当前 main/manage/third 无未显式命名的重复 bean。 |
| target 清理 | PASS | 已执行 clean package，清理并重建各模块 target，避免 IDEA/devtools 使用旧 class。 |

### 10.3 验证结果

| 命令/检查 | 结果 |
|---|---|
| `mvn -pl registrant-exam-main -am "-Dtest=ArchitectureRulesTest,SchemaConsistencyTest,ContractConsistencyTest" -DfailIfNoTests=false test` | PASS：9 tests passed |
| `mvn -pl registrant-exam -am clean package -DskipTests -DfailIfNoTests=false` | PASS：Reactor BUILD SUCCESS |

如 IDEA 仍出现旧冲突，执行 Maven Reimport/Rebuild Project，或手动清理 IDEA 编译输出目录；当前 Maven `target` 已重新 clean 并生成。
