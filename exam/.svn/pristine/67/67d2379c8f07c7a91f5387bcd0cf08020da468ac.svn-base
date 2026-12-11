# Tasks: 福建省建设执业资格考试报名综合服务平台后端全量实现

**Input**: `spec/spec.md`、`spec/plan.md`、`spec/data-model.md`、`spec/6.api.yaml`、`spec/5.db-ddl.sql`  
**Method**: 严格 TDD；每个行为先写失败测试，再实现；每阶段构建通过后进入下一阶段。

## Phase 1: Setup and Baseline

- [X] T001 核对并完善 Java/Maven 忽略规则与测试目录 `gaia-registrant-exam/.gitignore`、`gaia-registrant-exam/registrant-exam-main/src/test/java`
- [X] T002 在 `gaia-registrant-exam/registrant-exam-main/pom.xml` 补齐既有 Spring Boot Test 测试依赖且不引入新生产依赖
- [X] T003 建立统一后端架构约束测试 `gaia-registrant-exam/registrant-exam-main/src/test/java/com/sunnada/registrant/exam/main/ArchitectureRulesTest.java`
- [X] T004 建立 OpenAPI 与 Controller 映射校验测试 `gaia-registrant-exam/registrant-exam-main/src/test/java/com/sunnada/registrant/exam/main/ContractConsistencyTest.java`
- [X] T005 建立禁止 T_PERSON_PROFILE、业务 USER_ID、非 GET/POST 和硬编码状态的源码规则测试 `gaia-registrant-exam/registrant-exam-main/src/test/java/com/sunnada/registrant/exam/main/SourceComplianceTest.java`
- [X] T006 运行 Maven 全量测试与打包，记录基线到 `spec/self-check-report.md`

## Phase 2: Foundational Infrastructure

- [X] T007 [P] 为统一错误码先写失败测试 `gaia-registrant-exam/registrant-exam-main/src/test/java/com/sunnada/registrant/exam/main/common/exception/ErrorCodeEnumTest.java`
- [X] T008 [P] 为 personId 上下文先写失败测试 `gaia-registrant-exam/registrant-exam-main/src/test/java/com/sunnada/registrant/exam/main/common/security/PersonContextTest.java`
- [X] T009 [P] 为防重提交先写失败测试 `gaia-registrant-exam/registrant-exam-main/src/test/java/com/sunnada/registrant/exam/main/common/repeatsubmit/RepeatSubmitAspectTest.java`
- [X] T010 [P] 为字典枚举合法性与 VO 翻译先写失败测试 `gaia-registrant-exam/registrant-exam-main/src/test/java/com/sunnada/registrant/exam/main/common/dict/DictValidationTest.java`
- [X] T011 实现统一错误码、业务异常与全局异常映射 `gaia-registrant-exam/registrant-exam-main/src/main/java/com/sunnada/registrant/exam/main/common/exception`
- [X] T012 实现 userId/personId 双身份上下文并扩展登录态 `gaia-registrant-exam/registrant-exam-main/src/main/java/com/sunnada/registrant/exam/main/common/secutiry`
- [X] T013 实现 `@RepeatSubmit` 注解与 Redis AOP `gaia-registrant-exam/registrant-exam-main/src/main/java/com/sunnada/registrant/exam/main/common/repeatsubmit`
- [X] T014 实现统一业务常量、字典码及状态枚举 `gaia-registrant-exam/registrant-exam-main/src/main/java/com/sunnada/registrant/exam/main/common/enums`
- [X] T015 实现字典值服务端校验与 VO 自动翻译适配 `gaia-registrant-exam/registrant-exam-main/src/main/java/com/sunnada/registrant/exam/main/common/dict`
- [X] T016 实现 traceId、敏感字段脱敏和操作日志基础能力 `gaia-registrant-exam/registrant-exam-main/src/main/java/com/sunnada/registrant/exam/main/common/audit`
- [X] T017 校验并补齐 Graylog 配置 `gaia-registrant-exam/registrant-exam/src/main/resources/application.yml`、`gaia-registrant-exam/registrant-exam/src/main/resources/logback-custom.xml`
- [X] T018 生成 47 张表共用基础实体约定及全部 Entity `gaia-registrant-exam/registrant-exam-main/src/main/java/com/sunnada/registrant/exam/main/domain/entity`
- [X] T019 生成全部基础 Mapper 接口 `gaia-registrant-exam/registrant-exam-main/src/main/java/com/sunnada/registrant/exam/main/mapper`
- [X] T020 生成全部基础 Mapper XML 与双库通用列清单 `gaia-registrant-exam/registrant-exam-main/src/main/resources/mapper/business`
- [X] T021 运行基础设施测试和 Maven 打包并更新 `spec/self-check-report.md`

## Phase 3: User Story 1 - 配置并发布考试项目 (P1)

**Goal**: 主管端完成项目、六类配置及发布闭环。  
**Independent Test**: 从空库建立完整项目，缺项不能发布，发布后配置锁定且项目隔离。

- [X] T022 [P] [US1] 先写考试项目状态、完整性和项目隔离失败测试 `gaia-registrant-exam/registrant-exam-main/src/test/java/com/sunnada/registrant/exam/main/admin/examproject/ExamProjectServiceTest.java`
- [X] T023 [P] [US1] 先写六类配置及引用上期失败测试 `gaia-registrant-exam/registrant-exam-main/src/test/java/com/sunnada/registrant/exam/main/admin/config/ProjectConfigServiceTest.java`
- [X] T024 [P] [US1] 生成项目配置 DTO/VO `gaia-registrant-exam/registrant-exam-main/src/main/java/com/sunnada/registrant/exam/main/admin/domain`
- [X] T025 [US1] 实现考试项目 Service/ServiceImpl `gaia-registrant-exam/registrant-exam-main/src/main/java/com/sunnada/registrant/exam/main/admin/examproject/service`
- [X] T026 [US1] 实现文件/指标/流程/科目/级别专业/证明材料 Service/ServiceImpl `gaia-registrant-exam/registrant-exam-main/src/main/java/com/sunnada/registrant/exam/main/admin/config`
- [X] T027 [US1] 实现指标库/商户/证书规则 Service/ServiceImpl `gaia-registrant-exam/registrant-exam-main/src/main/java/com/sunnada/registrant/exam/main/admin/system`
- [X] T028 [US1] 实现主管端考试项目 Controller `gaia-registrant-exam/registrant-exam-main/src/main/java/com/sunnada/registrant/exam/main/admin/examproject/controller`
- [X] T029 [US1] 实现主管端六类配置 Controller `gaia-registrant-exam/registrant-exam-main/src/main/java/com/sunnada/registrant/exam/main/admin/config`
- [X] T030 [US1] 实现系统配置 Controller 且字典维护复用存量 DictController `gaia-registrant-exam/registrant-exam-main/src/main/java/com/sunnada/registrant/exam/main/admin/system/controller`
- [X] T031 [US1] 实现项目列表、完整性和配置联动双库 SQL `gaia-registrant-exam/registrant-exam-main/src/main/resources/mapper/business/admin`
- [X] T032 [US1] 运行 US1 单元/契约/集成测试并更新 `spec/self-check-report.md`

## Phase 4: User Story 2 - 考生完成报名与缴费 (P1)

**Goal**: 考生完成登录映射、资料维护、六步报名和支付闭环。  
**Independent Test**: `WAIT_FILL → WAIT_PAY → SUCCESS` 只推进一次，重复提交和回调不产生重复数据。

- [X] T033 [P] [US2] 先写 OAuth 登录到 T_PERSON 初始化失败测试 `gaia-registrant-exam/registrant-exam-main/src/test/java/com/sunnada/registrant/exam/main/personal/auth/PersonalAuthServiceTest.java`
- [X] T034 [P] [US2] 先写报名资格/滚动科目/黑名单失败测试 `gaia-registrant-exam/registrant-exam-main/src/test/java/com/sunnada/registrant/exam/main/personal/registration/RegistrationQualificationTest.java`
- [X] T035 [P] [US2] 先写报名提交事务和防重失败测试 `gaia-registrant-exam/registrant-exam-main/src/test/java/com/sunnada/registrant/exam/main/personal/registration/RegistrationSubmitTest.java`
- [X] T036 [P] [US2] 先写支付下单/回调幂等失败测试 `gaia-registrant-exam/registrant-exam-main/src/test/java/com/sunnada/registrant/exam/main/personal/payment/PaymentServiceTest.java`
- [X] T037 [P] [US2] 生成个人认证/资料/报名/缴费 DTO/VO `gaia-registrant-exam/registrant-exam-main/src/main/java/com/sunnada/registrant/exam/main/personal/domain`
- [X] T038 [US2] 实现个人登录与 T_PERSON 初始化 Service `gaia-registrant-exam/registrant-exam-main/src/main/java/com/sunnada/registrant/exam/main/personal/auth`
- [X] T039 [US2] 实现个人资料/照片/签名 Service/ServiceImpl `gaia-registrant-exam/registrant-exam-main/src/main/java/com/sunnada/registrant/exam/main/personal/profile`
- [X] T040 [US2] 实现报名入口和资格校验 Service/ServiceImpl `gaia-registrant-exam/registrant-exam-main/src/main/java/com/sunnada/registrant/exam/main/personal/home`
- [X] T041 [US2] 实现报名六步、材料和状态事务 Service/ServiceImpl `gaia-registrant-exam/registrant-exam-main/src/main/java/com/sunnada/registrant/exam/main/personal/registration`
- [X] T042 [US2] 实现支付适配接口与幂等 Service/ServiceImpl `gaia-registrant-exam/registrant-exam-main/src/main/java/com/sunnada/registrant/exam/main/personal/payment`
- [X] T043 [US2] 实现个人认证/资料/报名/缴费独立 Controller `gaia-registrant-exam/registrant-exam-main/src/main/java/com/sunnada/registrant/exam/main/personal`
- [X] T044 [US2] 实现本人范围报名和配置联动双库 SQL `gaia-registrant-exam/registrant-exam-main/src/main/resources/mapper/business/personal`
- [X] T045 [US2] 运行 US2 单元/契约/集成测试并更新 `spec/self-check-report.md`

## Phase 5: User Story 3 - 完成考务与资格闭环 (P1)

**Goal**: 报名管理、信息修改、准考证、成绩复核、核查和证书全链路。  
**Independent Test**: 主管配置/处理结果按时间窗和权限反馈个人端，状态流转及批量导入可审计。

- [X] T046 [P] [US3] 先写信息修改字段回写与单位范围失败测试 `gaia-registrant-exam/registrant-exam-main/src/test/java/com/sunnada/registrant/exam/main/admin/infomodify/InfoModifyServiceTest.java`
- [X] T047 [P] [US3] 先写准考证窗口和导入失败测试 `gaia-registrant-exam/registrant-exam-main/src/test/java/com/sunnada/registrant/exam/main/admin/admitticket/AdmitTicketServiceTest.java`
- [X] T048 [P] [US3] 先写成绩发布/取消/复核失败测试 `gaia-registrant-exam/registrant-exam-main/src/test/java/com/sunnada/registrant/exam/main/admin/score/ScoreServiceTest.java`
- [X] T049 [P] [US3] 先写核查与证书幂等失败测试 `gaia-registrant-exam/registrant-exam-main/src/test/java/com/sunnada/registrant/exam/main/admin/cert/CertificateServiceTest.java`
- [X] T050 [P] [US3] 生成报名管理到证书全域 DTO/VO `gaia-registrant-exam/registrant-exam-main/src/main/java/com/sunnada/registrant/exam/main/admin/domain`
- [X] T051 [US3] 实现报名管理/统计/信息修改 Service/ServiceImpl `gaia-registrant-exam/registrant-exam-main/src/main/java/com/sunnada/registrant/exam/main/admin/reginfo`
- [X] T052 [US3] 实现准考证和成绩复核 Service/ServiceImpl `gaia-registrant-exam/registrant-exam-main/src/main/java/com/sunnada/registrant/exam/main/admin/examaffairs`
- [X] T053 [US3] 实现考后核查和证书 Service/ServiceImpl `gaia-registrant-exam/registrant-exam-main/src/main/java/com/sunnada/registrant/exam/main/admin/postexam`
- [X] T054 [US3] 实现个人信息修改/准考证/成绩复核/证书 Service/ServiceImpl `gaia-registrant-exam/registrant-exam-main/src/main/java/com/sunnada/registrant/exam/main/personal/business`
- [X] T055 [US3] 实现 US3 个人端与主管端独立 Controller `gaia-registrant-exam/registrant-exam-main/src/main/java/com/sunnada/registrant/exam/main/admin`、`gaia-registrant-exam/registrant-exam-main/src/main/java/com/sunnada/registrant/exam/main/personal`
- [X] T056 [US3] 实现 US3 双库统计/批量/分页 SQL `gaia-registrant-exam/registrant-exam-main/src/main/resources/mapper/business/examaffairs`
- [X] T057 [US3] 运行 US3 单元/契约/集成测试并更新 `spec/self-check-report.md`

## Phase 6: User Story 4 - 风险控制与运营支撑 (P2)

**Goal**: 违纪/黑名单/历史资料、公告、日志和机考入口完整可用。  
**Independent Test**: 风控数据实时影响报名，公告按对象可见，操作可追溯且敏感字段脱敏。

- [X] T058 [P] [US4] 先写黑名单/解锁/公告可见性失败测试 `gaia-registrant-exam/registrant-exam-main/src/test/java/com/sunnada/registrant/exam/main/admin/operations/OperationsServiceTest.java`
- [X] T059 [P] [US4] 生成运营域 DTO/VO `gaia-registrant-exam/registrant-exam-main/src/main/java/com/sunnada/registrant/exam/main/admin/operations/domain`
- [X] T060 [US4] 实现违纪/黑名单/历史解锁 Service/ServiceImpl `gaia-registrant-exam/registrant-exam-main/src/main/java/com/sunnada/registrant/exam/main/admin/risk`
- [X] T061 [US4] 实现公告/已读/操作日志/机考入口 Service/ServiceImpl `gaia-registrant-exam/registrant-exam-main/src/main/java/com/sunnada/registrant/exam/main/admin/operations`
- [X] T062 [US4] 实现 US4 个人端与主管端独立 Controller `gaia-registrant-exam/registrant-exam-main/src/main/java/com/sunnada/registrant/exam/main/admin/operations/controller`、`gaia-registrant-exam/registrant-exam-main/src/main/java/com/sunnada/registrant/exam/main/personal/notice/controller`
- [X] T063 [US4] 实现 US4 双库 SQL `gaia-registrant-exam/registrant-exam-main/src/main/resources/mapper/business/operations`
- [X] T064 [US4] 运行 US4 单元/契约/集成测试并更新 `spec/self-check-report.md`

## Phase 7: Integration and Production Verification

- [X] T065 [P] 实现既定第三方接口适配器 DTO/Client 且不新增接口 `gaia-registrant-exam/registrant-exam-third/src/main/java/com/sunnada/registrant/exam/third`
- [X] T066 [P] 编写第三方超时、重试、回调签名和幂等测试 `gaia-registrant-exam/registrant-exam-third/src/test/java/com/sunnada/registrant/exam/third`
- [X] T067 校验 164 个业务接口 Controller 覆盖率与 OpenAPI 一致性 `gaia-registrant-exam/registrant-exam-main/src/test/java/com/sunnada/registrant/exam/main/ContractConsistencyTest.java`
- [X] T068 校验 47 个 Entity/Mapper/XML 与 DDL 一致性 `gaia-registrant-exam/registrant-exam-main/src/test/java/com/sunnada/registrant/exam/main/SchemaConsistencyTest.java`
- [X] T069 执行 Maven 全量测试、打包和依赖检查并记录 `spec/self-check-report.md`
- [X] T070 对照 AGENTS、Constitution、SRS、API、DDL 和禁止清单完成五轴代码审查并修复全部阻断项 `spec/self-check-report.md`
- [X] T071 执行源码扫描确认无 T_PERSON_PROFILE、业务 USER_ID、PUT/DELETE、裸状态码、敏感日志和越权查询 `spec/self-check-report.md`
- [X] T072 完成最终标准化自检报告、任务勾选和交付清单 `spec/self-check-report.md`、`spec/tasks.md`

## Dependencies and Execution Order

```text
Setup → Foundational → US1 项目配置 → US2 报名缴费 → US3 考务证书
                                  └→ US4 风控运营
US1/US2/US3/US4 → Third-party integration → Full verification
```

- TDD 任务必须先失败，再实现对应代码并转绿。
- 同一目录/文件的任务串行；带 `[P]` 且文件不重叠的任务可并行。
- 推荐 MVP：Phase 1~4（基础设施 + 项目配置 + 报名缴费）。

## Completion Standard

- 72 项任务全部标记 `[X]`。
- 47 个业务实体均有 Entity、Mapper、XML；所有接口均有 DTO/VO、Service/Impl、Controller。
- OpenAPI、DDL、状态机、personId、字典、事务、防重、Graylog 和双库检查全部通过。
- Maven 全量测试与打包成功，`spec/self-check-report.md` 无未解决阻断项。
