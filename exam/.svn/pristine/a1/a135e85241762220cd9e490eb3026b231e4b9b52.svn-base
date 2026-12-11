# Quickstart: 实施与验收指南

本文件给出可重复的构建和端到端验证入口。环境凭据必须通过本地安全配置注入，不得写入仓库。

## Prerequisites

- JDK 8、Maven 3.6+
- 与项目锁定版本兼容的 Node.js/npm
- Oracle 12c 测试库；投产前另需达梦 DM8 验证库
- Redis、MongoDB GridFS
- 可选的第三方测试桩；真实系统联调不作为本地构建前置

## Build Baseline

```powershell
cd gaia-registrant-exam
mvn clean test
mvn clean package -DskipTests

cd ../gaia-registrant-exam-web
npm ci
npm run build
```

Phase 0 增加前端测试和契约校验脚本后，必须一并加入本节及 CI。

## Local Run

```powershell
cd gaia-registrant-exam
mvn -pl registrant-exam -am spring-boot:run -Dspring-boot.run.profiles=local

cd ../gaia-registrant-exam-web
npm run dev
```

启动后检查 Actuator 健康端点、Knife4j/OpenAPI 页面、前端登录页和浏览器控制台。不得使用生产凭据启动本地环境。

## Validation Scenarios

### Scenario A — 项目配置与发布

1. 主管用户创建一个处于“定制中”的考试项目。
2. 完成文件、指标、流程、科目、级别专业、证明材料及收费商户配置。
3. 验证缺少任一必填配置时发布失败且返回约定错误码。
4. 配置完整后发布成功，六个配置区域转只读。
5. 验证另一个项目的数据不可串入当前项目。

**Expected**: 状态机、项目隔离、实时配置及发布完整性全部符合 SRS。

### Scenario B — 个人报名与缴费

1. 以测试身份登录并建立 `T_USER → T_PERSON` 映射。
2. 查询可报名项目，验证时间窗、同年度项目类型、证书/增项和黑名单规则。
3. 完成简章、承诺、动态信息、科目、材料和确认步骤。
4. 连续提交两次报名及两次支付回调。

**Expected**: 进度只发生一次 `WAIT_FILL → WAIT_PAY → SUCCESS`，只生成一个有效订单，重复请求幂等。

### Scenario C — 信息修改闭环

1. 主管端配置可修改字段、时间窗及审核方式。
2. 考生提交修改申请，主管端按单位范围查询并受理。
3. 验证仅“通过/无需审核”字段回写，拒绝字段保持原值。

**Expected**: 非本人、跨单位、非开放字段和窗口外请求全部被后端拦截。

### Scenario D — 准考证、成绩与复核

1. 导入准考证并设置发布/打印时间，验证个人端窗口外不可下载。
2. 导入成绩、设置合格线并发布，验证合格状态回写。
3. 设置可复核科目和窗口，考生申请，主管登记并发布结果。
4. 撤销或取消成绩，验证原始数据保留且个人端展示正确。

**Expected**: 所有状态转换、时间窗口、错误报告和可见性均符合 SRS。

### Scenario E — 考后核查与证书

1. 配置核查项目和流程并处理办件。
2. 在全部核查结束后触发隔天发证任务两次。
3. 申请纸质证书邮寄，并模拟电子证照首次失败、后续重推成功。

**Expected**: 不重复生成证书；邮寄窗口正确；推送全程可追踪且可安全重试。

### Scenario F — 安全、双库与可观测性

1. 使用非本人 `personId`、越权单位和错误 `projectId` 调用接口。
2. 上传超格式/大小文件，提交非法枚举、时间、金额和富文本。
3. 在 Oracle 12c 与达梦 DM8 执行阶段迁移及核心分页/统计查询。
4. 模拟 Graylog、Redis 和第三方服务短时不可用。

**Expected**: 越权与非法输入被拒绝；日志不含完整证件号/手机号；双库结果一致；日志或外部依赖故障不造成
重复交易或无限重试。

## Completion Evidence

每个阶段需归档：测试报告、OpenAPI 校验、数据库迁移/回滚验证、前端构建结果、关键链路截图或请求记录、
安全检查、性能基准/压测结果，以及对应 FR/AC 清单。
