-- =====================================================================================
--  PowerDesigner 导入说明与脚本 (db-powerdesigner.sql)
--  福建省建设执业资格考试报名综合服务平台 —— 数据库物理模型(PDM)反向工程
-- -------------------------------------------------------------------------------------
--  目标 : 将 47 张业务表(含主键/外键/注释)导入 PowerDesigner 生成 PDM 与实体关系图(ER)
--  来源 : spec/db-ddl.sql 为标准 Oracle 12c 方言 DDL(含 PRIMARY KEY / FOREIGN KEY / COMMENT)，
--         可被 PowerDesigner「逆向工程(脚本文件)」直接解析；本文件给出导入步骤与参数。
-- =====================================================================================

/* ====================================================================================
   一、推荐导入方式：逆向工程 db-ddl.sql（最完整，自动识别表/列/主键/外键/注释）
   ------------------------------------------------------------------------------------
   PowerDesigner 16.x / 操作步骤：
   1. 菜单 File > Reverse Engineer > Database...
   2. New Physical Data Model：
        - DBMS 选择 : ORACLE Version 12c   (达梦工程同理可另存为 DM 模型)
        - Model name : registrant_exam
   3. 弹出 "Database Reverse Engineering" 窗口，选择 "Using script files"
   4. Add 添加脚本文件 : spec/db-ddl.sql
        - 字符集选择 UTF-8（脚本含中文 COMMENT，务必 UTF-8 避免乱码）
   5. 勾选 Options：
        - Tables / Columns / Primary Keys / Foreign Keys / Indexes / Comments 全部勾选
   6. 点击 OK，PD 自动解析生成 PDM；
        - 表(Table) 47 张、列(Column)、主键(PK_*)、唯一索引(UK_*)、普通索引(IDX_*)、外键(FK_*) 自动建立
        - COMMENT ON TABLE / COMMENT ON COLUMN 自动映射为 PD 的 Comment 属性
   7. 视图自动布局 : Symbol > Auto-Layout 生成 ER 关系图
   ==================================================================================== */

/* ====================================================================================
   二、生成达梦(DM8) PDM
   ------------------------------------------------------------------------------------
   - 方式A：在 PD 中将上述 Oracle PDM 通过 Database > Change Current DBMS 切换为 "DM DBMS"
            (若已安装达梦 PD 适配 xdb)；
   - 方式B：直接按"一"的步骤，DBMS 选择达梦对应 xdb，再逆向 spec/db-ddl.sql。
   - 由于 db-ddl.sql 全程使用 Oracle/达梦通用类型(VARCHAR2/NVARCHAR2/CLOB/NUMBER/DATE)，
     两种 DBMS 逆向结果结构一致。
   ==================================================================================== */

/* ====================================================================================
   三、若 PD 版本要求"列内联注释"风格脚本，可使用本段等价 CREATE 语句示例
       (PD 对 COMMENT ON 已良好支持，通常无需本段；此处给出 2 张代表表的内联注释写法供参考)
   ==================================================================================== */

-- 代表表1：考试项目（内联 PK，列后无内联 comment —— Oracle 语法不支持列内联注释，
--          PD 通过随后的 COMMENT ON 关联，故仍依赖 COMMENT ON 段，与 db-ddl.sql 等价）
CREATE TABLE T_EXAM_PROJECT_PD_DEMO (
    ID                  CHAR(36)        NOT NULL,
    PROJECT_NAME        NVARCHAR2(100)  NOT NULL,
    PROJECT_TYPE        VARCHAR2(50)    NOT NULL,
    STATUS              VARCHAR2(20)    DEFAULT 'CUSTOMIZING' NOT NULL,
    CREATE_TIME         DATE            DEFAULT SYSDATE,
    CONSTRAINT PK_EXAM_PROJECT_PD_DEMO PRIMARY KEY (ID)
);
COMMENT ON TABLE  T_EXAM_PROJECT_PD_DEMO IS '考试项目表(PD演示，实际以 db-ddl.sql 为准)';
COMMENT ON COLUMN T_EXAM_PROJECT_PD_DEMO.ID IS '主键id';
-- 注：演示表名带 _PD_DEMO 后缀以免与正式表冲突；正式导入请直接逆向 db-ddl.sql 并删除本演示表。
DROP TABLE T_EXAM_PROJECT_PD_DEMO;

/* ====================================================================================
   四、PD 模型元信息建议(在 PD 中手工补充或通过扩展属性维护)
   ------------------------------------------------------------------------------------
   - Model > Code : REGISTRANT_EXAM
   - Tables 分组(Package)建议按模块：
       考生 / 项目配置 / 报名缴费 / 信息修改 / 准考证 / 成绩复核 / 考后核查 /
       证书 / 黑名单 / 系统管理 / 通知公告
   - 人员主体模型：本业务模型内 T_PERSON(考生业务主表，合并原 T_PERSON_PROFILE) 为考生主键载体，
     T_PERSON.ID=业务考生id/申请人id；业务表以 PERSON_ID → T_PERSON.ID(N:1) 关联。
   - 管理端复用表(T_USER/T_DICT_LIST 等14张)：如需在同一 ER 图体现 T_PERSON.USER_ID→T_USER.ID(1:1，
     仅登录映射) 关系，可在 PD 中通过 "External Shortcut" 引用 mgt-ddl.sql 逆向出的管理端模型，
     不在本业务模型内重建管理端表(遵循存量隔离)；T_USER.ID 仅登录鉴权，不作业务考生id。
   - 数据字典复用表(T_DICT_TYPE / T_DICT_VALUE)：业务侧数据字典复用 common/dict 模块，结构固定于
     exam/dict-ddl.sql。如需在 ER 图体现指标库→字典关系，可单独逆向 exam/dict-ddl.sql 生成
     T_DICT_TYPE/T_DICT_VALUE 并以 "External Shortcut" 引用，不在本业务模型内重建(遵循复用约束)。
   ==================================================================================== */

-- =====================================================================================
--  结论：直接对 spec/db-ddl.sql 执行 PowerDesigner 逆向工程即可生成完整 PDM 与 ER 图。
--        本文件为导入指引；正式模型不导入本文件的演示表。
-- =====================================================================================
