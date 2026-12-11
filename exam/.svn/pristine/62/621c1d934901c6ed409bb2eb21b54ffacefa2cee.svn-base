# Data Model: 领域摘要与实施分组

完整字段、索引和 DDL 以 [5.db-design.md](./5.db-design.md) 与 [5.db-ddl.sql](./5.db-ddl.sql) 为准。
本文不复制字段级定义，只为实施计划提供领域边界、关系和状态校验入口。

## Global Identity and Ownership

```text
T_USER (存量登录账号，不可改)
  1 ── 1 T_PERSON (业务考生主体)
            │
            ├── N T_REG / T_PAY_ORDER / T_SCORE_REVIEW
            ├── N T_CERT_MAIL / T_VIOLATION / T_BLACKLIST
            └── N T_ARCHIVE_UNLOCK / T_NOTICE_READ
```

- `T_USER.ID` 仅用于认证映射。
- `T_PERSON.ID` 是所有考生业务的 `personId`；业务表使用 `PERSON_ID`。
- 主管端数据范围由存量机构/权限体系决定，不通过前端参数授予。
- 业务主键统一由应用层生成 UUID，存储为 `CHAR(36)`。

## Domain Groups

### 1. 人员、附件与通用能力

| Entity | Responsibility | Key relationships/rules |
|---|---|---|
| `T_PERSON` | 考生身份、资料、照片/签名引用、锁定状态 | `USER_ID` 1:1 关联存量 `T_USER` |
| `T_BIZ_ATTACHMENT` | 项目文件、材料、公告等通用附件元数据 | 以业务类型 + 业务 ID 关联；实体文件在 GridFS |
| `T_BIZ_OPERATION_LOG` | 关键业务操作审计 | 不存完整敏感字段；保留 traceId、操作人、对象和结果；管理端操作日志仍使用 mgt/mgt-ddl.sql 的 `T_OPERATION_LOG` |

### 2. 考试项目与动态配置

| Entity | Responsibility | Key relationships/rules |
|---|---|---|
| `T_EXAM_PROJECT` | 考试项目、时间窗、类型、层级和状态 | 发布前完整性校验；发布后核心配置锁定 |
| `T_EXAM_FILE` | 须知/承诺书 | 同项目同文件类型唯一 |
| `T_INDICATOR_LIB` | 系统指标库 | 基础指标受保护 |
| `T_PROJECT_INDICATOR` | 项目动态报名字段 | 按项目隔离，个人端实时读取 |
| `T_REG_PROCESS` | 项目报名步骤 | 控制个人端步骤显示和顺序 |
| `T_SUBJECT` | 项目考试科目 | 已被使用时不可物理删除 |
| `T_EXAM_LEVEL` | 报考级别 | 关联专业和滚动年限 |
| `T_EXAM_MAJOR` | 报考专业 | 同级别名称唯一 |
| `T_MAJOR_SUBJECT` | 专业与科目关系 | 标识必选/可选科目 |
| `T_PROOF_CONDITION` | 报考条件 | 与材料配置多对多 |
| `T_PROOF_MATERIAL` | 证明材料定义 | 格式、份数、单文件大小由配置约束 |
| `T_PROOF_MATERIAL_COND` | 材料与报考条件关系 | 决定个人端需上传材料 |

### 3. 报名、科目、材料和缴费

| Entity | Responsibility | Key relationships/rules |
|---|---|---|
| `T_REG` | 一次考生对项目的报名记录 | 关联 `PERSON_ID`、`PROJECT_ID`；承载报名进度 |
| `T_REG_SUBJECT` | 本次报考科目及费用 | 滚动有效期内已通过科目不可重复选择 |
| `T_REG_MATERIAL` | 本次报名材料 | 关联材料配置与附件 |
| `T_PAY_ORDER` | 支付订单、渠道流水和回调状态 | 业务幂等键唯一；重复回调不得重复推进报名 |

核心关系：

```text
T_EXAM_PROJECT 1 ── N T_REG N ── 1 T_PERSON
T_REG          1 ── N T_REG_SUBJECT N ── 1 T_SUBJECT
T_REG          1 ── N T_REG_MATERIAL
T_REG          1 ── N T_PAY_ORDER
```

### 4. 信息修改

| Entity | Responsibility | Key relationships/rules |
|---|---|---|
| `T_INFO_MODIFY_SETTING` | 项目可修改字段、窗口和审核方式 | 项目维度生效 |
| `T_INFO_MODIFY_APPLY` | 考生修改申请主记录 | 本人范围、窗口和重复申请校验 |
| `T_INFO_MODIFY_FIELD` | 每个字段原值、新值和审核结果 | 仅通过/无需审核字段回写报名信息 |

### 5. 准考证、成绩与复核

| Entity | Responsibility | Key relationships/rules |
|---|---|---|
| `T_ADMIT_TICKET` | 准考证号、考场和考试安排 | 导入后推进主管端考务进度 |
| `T_ADMIT_PUBLISH` | 发布和打印时间窗 | 仅窗口内个人端可下载 |
| `T_SCORE` | 考生某考期成绩主记录 | 发布、撤销、取消均保留审计信息 |
| `T_SUBJECT_SCORE` | 各科成绩和合格状态 | 0~150；合格线保存时批量回写 |
| `T_PASS_LINE` | 专业/科目合格线 | 项目范围；跳过已取消成绩 |
| `T_REVIEW_SETTING` | 可复核科目和申请窗口 | 决定个人端可申请范围 |
| `T_SCORE_REVIEW` | 复核申请、处理和发布结果 | 同科目/窗口重复申请受限 |

### 6. 考后核查与证书

| Entity | Responsibility | Key relationships/rules |
|---|---|---|
| `T_CHECK_PROJECT` | 核查项目设置 | 绑定考试项目和核查规则 |
| `T_CHECK_STEP_FLOW` | 核查步骤及顺序 | 驱动办件状态流转 |
| `T_CHECK_RECORD` | 考生核查办件 | 按单位范围处理，完整保留处理轨迹 |
| `T_CERT_DATA` | 证书资格与邮寄窗口 | 关联考生、项目、专业和状态 |
| `T_CERT_MAIL` | 纸质证书邮寄申请 | 仅有效窗口且可申请证书可创建 |
| `T_ECERT_PUSH` | 电子证照推送主记录 | 业务对象唯一，状态可重试 |
| `T_ECERT_PUSH_LOG` | 每次推送请求与结果 | 敏感报文脱敏，关联 traceId |

### 7. 风险控制、运营和通知

| Entity | Responsibility | Key relationships/rules |
|---|---|---|
| `T_VIOLATION` | 违纪事实及处理结果 | 支持导入和批量处理 |
| `T_BLACKLIST` | 报名拦截名单 | 报名资格校验实时读取 |
| `T_ARCHIVE_UNLOCK` | 历史资料解锁记录 | 只解除维护限制，不删除历史数据 |
| `T_MERCHANT` | 收费商户 | 系统级配置 |
| `T_MERCHANT_BIND` | 项目类型与商户绑定 | 同项目类型不可重复绑定 |
| `T_CERT_RULE` | 资格证书生成规则 | 同证书类型/专业唯一 |
| `T_CERT_RULE_SUBJECT` | 取证科目规则 | 科目数和规则行一致性校验 |
| `T_MOCK_EXAM_ENTRY` | 机考模拟入口 | 实际跳转由第三方适配器控制 |
| `T_NOTICE` | 公告、草稿、定时发布 | 到达发布时间后不可删除 |
| `T_NOTICE_TARGET` | 指定用户/项目发送对象 | 控制个人端可见范围 |
| `T_NOTICE_READ` | 个人公告已读记录 | 人员 + 公告唯一 |

## State Transitions

### Exam project

```text
CUSTOMIZING → PUBLISHED → REGISTRATION_ENDED → POST_CHECKING
            → POST_CHECK_COMPLETED → CLOSED
```

只有 `CUSTOMIZING` 可编辑和发布；发布必须通过配置完整性校验。精确 code 以状态字典为准。

### Candidate registration

```text
WAIT_FILL → WAIT_PAY → SUCCESS
```

`SUCCESS` 是个人端终态；主管端可在准考证导入后以独立考务进度表示 `ARRANGED`，不得改变个人端成功语义。

### Payment

```text
UNPAID → PAID
   └──→ CLOSED/FAILED（按支付契约）
PAID + duplicate callback → PAID（no-op）
```

### Score and review

```text
Score: UNPUBLISHED ↔ PUBLISHED → CANCELLED
Review: SUBMITTED → PROCESSED → PUBLISHED
```

取消成绩必须保留原始成绩和原因；复核只能在配置窗口和允许科目范围内提交。

### Notice and electronic certificate

```text
Notice: DRAFT → SCHEDULED/PUBLISHED
E-certificate: PENDING → SUCCESS
                        └→ FAILED → RETRYING → SUCCESS/FAILED
```

## Validation Rules

- 证件号和手机号按 GR-01 脱敏；持久层保留原值但日志不得记录完整值。
- 照片 JPG ≤5MB；签名 JPG/PNG ≤5MB；材料按配置为 1~20 份、单文件 1~50MB。
- 考试文件/公告附件 ≤5 个且单个 ≤10MB；准考证/成绩导入仅 xlsx/xls。
- 成绩、合格线和复核成绩范围 0~150；复核理由 ≤2000 字。
- 配置实时联动数据不得使用字典缓存；真正字典继续复用 `common.dict` 两级缓存。
- 所有时间窗口在后端校验闭区间与先后关系，不能依赖浏览器时间。

## Migration Order

1. `T_PERSON`、`T_BIZ_ATTACHMENT`、系统配置和操作日志基础表。
2. 考试项目及六类动态配置表。
3. 报名、科目、材料、支付表。
4. 信息修改、准考证、成绩和复核表。
5. 核查、证书和电子证照表。
6. 风险控制、公告和已读表。

每批迁移必须提供执行前检查、正向 SQL、验证 SQL、回滚 SQL，并在 Oracle 12c 与达梦 DM8 验证。
