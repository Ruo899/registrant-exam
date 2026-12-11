<!-- SPECKIT START -->
For technologies, project structure, implementation phases, quality gates,
and validation commands, read `spec/plan.md` and `spec/quickstart.md`.
<!-- SPECKIT END -->

## Backend SQL and Pagination Conventions

- Use MyBatis-Plus LambdaWrapper only for simple single-table CRUD with a small number of typed equality or fuzzy-match conditions.
- Put CASE WHEN, database functions, calculated fields, multi-table joins, subqueries, aggregations, and special sorting in Mapper XML. Bind every runtime value with `#{...}`; never concatenate SQL strings.
- Prefer Lambda method references for all Wrapper fields. Do not use raw database column-name strings in Wrapper APIs.
- All list requests using `pageNum` and `pageSize` are globally validated: `pageNum >= 1`, `1 <= pageSize <= 200`.
- Break long query chains across lines. Add an inline comment for core business rules and special sorting. Use semantic variable names; do not use meaningless abbreviations.

## Implementation Commenting Conventions

- Every Java implementation class under `gaia-registrant-exam/registrant-exam-main/**/impl/` must keep a comment-line ratio of at least 20%, measured as full-line comments divided by nonblank source lines.
- Comments must explain business constraints, state transitions, authorization scope, transaction or batch boundaries, compatibility decisions, or non-obvious error handling. Do not add repetitive comments that merely restate code to meet the ratio.
- Each implementation class with executable methods must include meaningful method-body comments at its key business decisions; class-level Javadoc alone is not sufficient for methods containing non-trivial business logic. Do not use class-header comment blocks to meet the ratio.
- Every non-simple CRUD method must place comments immediately before its key validation, authorization boundary, state transition, transaction or batch boundary, amount calculation, snapshot freeze, exception branch, and external call when applicable.
- Key method-body comments use consecutive ordered inline markers such as `// 1. ...` and `// 2. ...`; each comment must explain why the adjacent logic is required, not merely restate what the code does.
- Simple CRUD methods may include concise method-body functional comments when a data scope, deletion restriction, save purpose, or other real business constraint exists; do not add meaningless comments solely to increase the ratio.
- When changing an implementation class, run `SourceComplianceTest#shouldKeepImplementationCommentRatioAtLeastTwentyPercent` and keep the new or changed comments consistent with the actual behavior.

## Data Access Performance and Compatibility Conventions

- Do not issue Mapper, Service, or repository queries inside collection loops. First collect IDs, then use one batch query (`IN` / `selectBatchIds`) or a Mapper XML join; assemble results in memory with a `Map`.
- A Mapper XML `<foreach>` is only for constructing one parameterized batch statement. It must not execute nested selects. Nested-loop data reads must be rewritten as a set-based query or separate batch queries.
- Collection-based create, update, delete, replace, import, publish, and copy operations must use batch DML. Do not call `insert`, `updateById`, `deleteById`, `save`, or `remove` once per item in a loop. Split large batches into bounded chunks and keep the entire batch transactionally consistent.
- Every join predicate and high-frequency `WHERE` / `ORDER BY` combination must have a matching leading-column index in the DDL. Before delivery, verify the execution plan in both Oracle 12c and DM8; full-table scans require a documented small-table or low-cardinality justification.
- Multi-table SQL must live in Mapper XML, name only the required columns with explicit aliases, and must never use `SELECT *` or `alias.*`. Keep all runtime values parameterized with `#{...}`.
- SQL must use only syntax verified on both Oracle 12c and DM8. Do not rely on MySQL-only syntax; use portable two-argument nested `CONCAT` or `||`, and validate all batch SQL and pagination SQL against both databases.

## 初始化数据 SQL 约定

- 初始化数据脚本必须为每条数据使用具名列的标准 `INSERT INTO 表名 (...) VALUES (...);` 语句。
- 不得使用 `WITH ... SELECT`、`UNION ALL`、`INSERT ALL` 或 `MERGE` 批量拼接初始化数据；大型字典应拆分为多个可读的标准 INSERT 语句。
- 初始化脚本使用的列名必须与对应 DDL 和实体映射一致。
- 字典初始化唯一基线为 `exam/dict-data-init.sql`，必须同时包含普通字典和 AREA 树；清空 `T_DICT_TYPE`、`T_DICT_VALUE` 后仅执行该文件，不得再拆分或单独执行 AREA 初始化脚本。
- 字典基线必须使用固定的字典类型 ID 和逐条标准 `INSERT INTO ... VALUES (...);`，不得使用过程块、动态子查询或重复数据更新逻辑；AREA 的 `PARENT_KEY` 必须引用同一 `TYPE_ID` 的父节点 `KEY`。

## 管理端接口权限登记约定

- 新增或调整管理端业务接口（`/admin/**`）时，必须同步更新 `mgt/mgt-data-init.sql`：在 `T_URL` 登记唯一 URL ID、接口名称、路径和 HTTP 方法，并在 `T_SUBJECT_URL_RELA` 建立该 URL 与所属 `T_SUBJECT_MANAGER` 菜单目录的关系。
- URL 的 HTTP 方法必须与 Controller 保持一致；目录应选择该业务功能所在的最小可授权菜单。未完成 URL 及目录关系登记的接口不得交付。
- 同步更新 `spec/6.api.yaml`、`spec/6.api.md` 及对应前端 API 模块；接口契约变更后重新生成 `quality-reports/全接口功能自测用例.md`。
