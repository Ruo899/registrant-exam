-- =====================================================================================
--  福建省建设执业资格考试报名综合服务平台 —— 基础字典 / 初始数据脚本 (db-dml.sql)
-- -------------------------------------------------------------------------------------
--  适用数据库 : Oracle 12c / 达梦 DM8 —— 双库通用 (INSERT ... VALUES + SYSDATE)
--  依赖       : 先执行 spec/5.db-ddl.sql 建业务表
--  数据字典   : 业务数据字典复用 common/dict 的 T_DICT_TYPE + T_DICT_VALUE，基础字典数据固定于
--               exam/dict-ddl.sql，【本脚本不再初始化字典】(原 mgt T_DICT_LIST/T_DICT_ITEM 写入已废弃)。
--  说明       : 主键采用固定 36 位 UUID 字符串(便于幂等重跑识别)；时间统一 SYSDATE
--  幂等建议   : 重复执行前可先按 ID 删除，或在导入工具中按主键做 MERGE
--  版本       : v1.2   编制日期 : 2026-07-06
--               (v1.1：数据字典改为复用 common/dict，本脚本移除字典 INSERT)
--               (v1.2：人员主体重构 —— 业务考生主键改为 T_PERSON.ID，业务表 USER_ID→PERSON_ID；
--                      本脚本仅初始化商户/指标库/机考入口等基础数据，不含考生(T_PERSON)与登录(T_USER)数据)
-- =====================================================================================


-- =====================================================================================
-- 一、数据字典（复用 common/dict，本脚本不初始化）
-- -------------------------------------------------------------------------------------
--  业务数据字典（性别 SEX / 民族 NATION / 证件类型 ID_CARD_TYPE / 项目类型 PROJECT_TYPE /
--  考试层级 EXAM_LEVEL / 公告类型 NOTICE_TYPE / 科目性质 SUBJECT_NATURE / 地区 AREA 三级等）
--  统一由 common/dict 模块的 T_DICT_TYPE + T_DICT_VALUE 承载，基础字典数据固定于 exam/dict-ddl.sql。
--  ★ 因「字典表结构与基础数据固定不变」，本脚本【不再向字典表写入任何 INSERT】；
--    亦不向管理端隔离存量 T_DICT_LIST / T_DICT_ITEM 写入（原 v1.0 写入已废弃）。
--  ★ 如需初始化字典，请直接执行 exam/dict-ddl.sql（含建表 + 固定基础数据）。
--  ★ 字典码与字典键值清单参见 spec/5.data-dict.spec.json 的 dictTypes 节。
-- =====================================================================================


-- =====================================================================================
-- 二、收费商户 (T_MERCHANT) 与 项目类型↔商户绑定 (T_MERCHANT_BIND)
--      说明：示例商户/绑定，供考试项目按类型自动关联(DF-10)；实际编码以非税平台为准
-- =====================================================================================
INSERT INTO T_MERCHANT (ID, MERCHANT_NAME, MERCHANT_CODE, NON_TAX_CODE, STATUS, CREATE_TIME)
VALUES ('10000000-0000-0000-0000-000000000001', '通缴云二建非税账户', 'TONGJIYUN_ERJZ_NONTAX', 'NT_ERJZ_001', '1', SYSDATE);
INSERT INTO T_MERCHANT (ID, MERCHANT_NAME, MERCHANT_CODE, NON_TAX_CODE, STATUS, CREATE_TIME)
VALUES ('10000000-0000-0000-0000-000000000002', '通缴云造价直缴账户', 'TONGJIYUN_ERZJ_DIRECT', 'NT_ERZJ_001', '1', SYSDATE);
INSERT INTO T_MERCHANT (ID, MERCHANT_NAME, MERCHANT_CODE, NON_TAX_CODE, STATUS, CREATE_TIME)
VALUES ('10000000-0000-0000-0000-000000000003', '估价师易宝账户', 'YEEPAY_FDGJS', 'NT_FDGJS_001', '1', SYSDATE);

INSERT INTO T_MERCHANT_BIND (ID, PROJECT_TYPE, MERCHANT_ID, CREATE_TIME)
VALUES ('20000000-0000-0000-0000-000000000001', 'ERZJ', '10000000-0000-0000-0000-000000000002', SYSDATE);
INSERT INTO T_MERCHANT_BIND (ID, PROJECT_TYPE, MERCHANT_ID, CREATE_TIME)
VALUES ('20000000-0000-0000-0000-000000000002', 'FDGJS', '10000000-0000-0000-0000-000000000003', SYSDATE);
INSERT INTO T_MERCHANT_BIND (ID, PROJECT_TYPE, MERCHANT_ID, CREATE_TIME)
VALUES ('20000000-0000-0000-0000-000000000003', 'ERJZ', '10000000-0000-0000-0000-000000000001', SYSDATE);
INSERT INTO T_MERCHANT_BIND (ID, PROJECT_TYPE, MERCHANT_ID, CREATE_TIME)
VALUES ('20000000-0000-0000-0000-000000000004', 'ERJZ_ADDITIONAL', '10000000-0000-0000-0000-000000000001', SYSDATE);
INSERT INTO T_MERCHANT_BIND (ID, PROJECT_TYPE, MERCHANT_ID, CREATE_TIME)
VALUES ('20000000-0000-0000-0000-000000000005', 'ERZJ_ADDITIONAL', '10000000-0000-0000-0000-000000000002', SYSDATE);


-- =====================================================================================
-- 三、指标库基础指标 (T_INDICATOR_LIB)
--      说明：基础指标 IS_BASIC='1' 不可修改；来源数字身份认证平台的身份字段(DF-01)只读
--      DICT_TYPE 列填字典码(如 SEX/NATION/ID_CARD_TYPE)，对应 common/dict 的 T_DICT_TYPE.CODE
-- =====================================================================================
INSERT INTO T_INDICATOR_LIB (ID, INDICATOR_NAME, CATEGORY, FIELD_NAME, ATTR_TYPE, CONTROL_TYPE, DICT_TYPE, IS_BASIC, ECHO_ENABLE, ECHO_FIELD, STATUS, CREATE_TIME)
VALUES ('00000000-0000-0000-0000-000000000001', '姓名', 'BASE', 'name', 'BASIC', 'input', NULL, '1', '1', 'name', '1', SYSDATE);
INSERT INTO T_INDICATOR_LIB (ID, INDICATOR_NAME, CATEGORY, FIELD_NAME, ATTR_TYPE, CONTROL_TYPE, DICT_TYPE, IS_BASIC, ECHO_ENABLE, ECHO_FIELD, STATUS, CREATE_TIME)
VALUES ('00000000-0000-0000-0000-000000000002', '证件类型', 'BASE', 'idType', 'BASIC', 'select', 'ID_CARD_TYPE', '1', '1', 'userIdcardType', '1', SYSDATE);
INSERT INTO T_INDICATOR_LIB (ID, INDICATOR_NAME, CATEGORY, FIELD_NAME, ATTR_TYPE, CONTROL_TYPE, DICT_TYPE, IS_BASIC, ECHO_ENABLE, ECHO_FIELD, STATUS, CREATE_TIME)
VALUES ('00000000-0000-0000-0000-000000000003', '证件号码', 'BASE', 'idCard', 'BASIC', 'input', NULL, '1', '1', 'userIdcard', '1', SYSDATE);
INSERT INTO T_INDICATOR_LIB (ID, INDICATOR_NAME, CATEGORY, FIELD_NAME, ATTR_TYPE, CONTROL_TYPE, DICT_TYPE, IS_BASIC, ECHO_ENABLE, ECHO_FIELD, STATUS, CREATE_TIME)
VALUES ('00000000-0000-0000-0000-000000000004', '出生日期', 'BASE', 'birthday', 'BASIC', 'date', NULL, '1', '1', 'birthday', '1', SYSDATE);
INSERT INTO T_INDICATOR_LIB (ID, INDICATOR_NAME, CATEGORY, FIELD_NAME, ATTR_TYPE, CONTROL_TYPE, DICT_TYPE, IS_BASIC, ECHO_ENABLE, ECHO_FIELD, STATUS, CREATE_TIME)
VALUES ('00000000-0000-0000-0000-000000000005', '手机号码', 'BASE', 'mobile', 'BASIC', 'input', NULL, '1', '1', 'mobile', '1', SYSDATE);
INSERT INTO T_INDICATOR_LIB (ID, INDICATOR_NAME, CATEGORY, FIELD_NAME, ATTR_TYPE, CONTROL_TYPE, DICT_TYPE, IS_BASIC, ECHO_ENABLE, ECHO_FIELD, STATUS, CREATE_TIME)
VALUES ('00000000-0000-0000-0000-000000000006', '性别', 'BASE', 'sex', 'BASIC', 'select', 'SEX', '0', '1', 'genderId', '1', SYSDATE);
INSERT INTO T_INDICATOR_LIB (ID, INDICATOR_NAME, CATEGORY, FIELD_NAME, ATTR_TYPE, CONTROL_TYPE, DICT_TYPE, IS_BASIC, ECHO_ENABLE, ECHO_FIELD, ECHO_DEFAULT, STATUS, CREATE_TIME)
VALUES ('00000000-0000-0000-0000-000000000007', '民族', 'BASE', 'nation', 'BASIC', 'select', 'NATION', '0', '1', 'nation', '汉族', '1', SYSDATE);
INSERT INTO T_INDICATOR_LIB (ID, INDICATOR_NAME, CATEGORY, FIELD_NAME, ATTR_TYPE, CONTROL_TYPE, DICT_TYPE, IS_BASIC, ECHO_ENABLE, ECHO_FIELD, STATUS, CREATE_TIME)
VALUES ('00000000-0000-0000-0000-000000000008', '电子邮箱', 'EXTEND', 'email', 'EXTEND', 'input', NULL, '0', '0', NULL, '1', SYSDATE);
INSERT INTO T_INDICATOR_LIB (ID, INDICATOR_NAME, CATEGORY, FIELD_NAME, ATTR_TYPE, CONTROL_TYPE, DICT_TYPE, IS_BASIC, ECHO_ENABLE, ECHO_FIELD, STATUS, CREATE_TIME)
VALUES ('00000000-0000-0000-0000-000000000009', '通讯地址', 'EXTEND', 'address', 'EXTEND', 'input', NULL, '0', '0', NULL, '1', SYSDATE);


-- =====================================================================================
-- 四、机考模拟入口 (T_MOCK_EXAM_ENTRY)  —— FR-MOCK-01（当前统一跳转至百度）
-- =====================================================================================
INSERT INTO T_MOCK_EXAM_ENTRY (ID, CITY_CODE, EXAM_TYPE, ENTRY_URL, STATUS, CREATE_TIME)
VALUES ('10000000-0000-0000-0000-000000000101', '350100', 'ERJZ', 'http://www.baidu.com', '1', SYSDATE);
INSERT INTO T_MOCK_EXAM_ENTRY (ID, CITY_CODE, EXAM_TYPE, ENTRY_URL, STATUS, CREATE_TIME)
VALUES ('10000000-0000-0000-0000-000000000102', '350100', 'ERZJ', 'http://www.baidu.com', '1', SYSDATE);
INSERT INTO T_MOCK_EXAM_ENTRY (ID, CITY_CODE, EXAM_TYPE, ENTRY_URL, STATUS, CREATE_TIME)
VALUES ('10000000-0000-0000-0000-000000000103', '350200', 'ERJZ', 'http://www.baidu.com', '1', SYSDATE);
INSERT INTO T_MOCK_EXAM_ENTRY (ID, CITY_CODE, EXAM_TYPE, ENTRY_URL, STATUS, CREATE_TIME)
VALUES ('10000000-0000-0000-0000-000000000104', '350200', 'ERZJ', 'http://www.baidu.com', '1', SYSDATE);
INSERT INTO T_MOCK_EXAM_ENTRY (ID, CITY_CODE, EXAM_TYPE, ENTRY_URL, STATUS, CREATE_TIME)
VALUES ('10000000-0000-0000-0000-000000000105', '350300', 'ERJZ', 'http://www.baidu.com', '1', SYSDATE);
INSERT INTO T_MOCK_EXAM_ENTRY (ID, CITY_CODE, EXAM_TYPE, ENTRY_URL, STATUS, CREATE_TIME)
VALUES ('10000000-0000-0000-0000-000000000106', '350300', 'ERZJ', 'http://www.baidu.com', '1', SYSDATE);
INSERT INTO T_MOCK_EXAM_ENTRY (ID, CITY_CODE, EXAM_TYPE, ENTRY_URL, STATUS, CREATE_TIME)
VALUES ('10000000-0000-0000-0000-000000000107', '350400', 'ERJZ', 'http://www.baidu.com', '1', SYSDATE);
INSERT INTO T_MOCK_EXAM_ENTRY (ID, CITY_CODE, EXAM_TYPE, ENTRY_URL, STATUS, CREATE_TIME)
VALUES ('10000000-0000-0000-0000-000000000108', '350400', 'ERZJ', 'http://www.baidu.com', '1', SYSDATE);
INSERT INTO T_MOCK_EXAM_ENTRY (ID, CITY_CODE, EXAM_TYPE, ENTRY_URL, STATUS, CREATE_TIME)
VALUES ('10000000-0000-0000-0000-000000000109', '350500', 'ERJZ', 'http://www.baidu.com', '1', SYSDATE);
INSERT INTO T_MOCK_EXAM_ENTRY (ID, CITY_CODE, EXAM_TYPE, ENTRY_URL, STATUS, CREATE_TIME)
VALUES ('10000000-0000-0000-0000-000000000110', '350500', 'ERZJ', 'http://www.baidu.com', '1', SYSDATE);
INSERT INTO T_MOCK_EXAM_ENTRY (ID, CITY_CODE, EXAM_TYPE, ENTRY_URL, STATUS, CREATE_TIME)
VALUES ('10000000-0000-0000-0000-000000000111', '350600', 'ERJZ', 'http://www.baidu.com', '1', SYSDATE);
INSERT INTO T_MOCK_EXAM_ENTRY (ID, CITY_CODE, EXAM_TYPE, ENTRY_URL, STATUS, CREATE_TIME)
VALUES ('10000000-0000-0000-0000-000000000112', '350600', 'ERZJ', 'http://www.baidu.com', '1', SYSDATE);
INSERT INTO T_MOCK_EXAM_ENTRY (ID, CITY_CODE, EXAM_TYPE, ENTRY_URL, STATUS, CREATE_TIME)
VALUES ('10000000-0000-0000-0000-000000000113', '350700', 'ERJZ', 'http://www.baidu.com', '1', SYSDATE);
INSERT INTO T_MOCK_EXAM_ENTRY (ID, CITY_CODE, EXAM_TYPE, ENTRY_URL, STATUS, CREATE_TIME)
VALUES ('10000000-0000-0000-0000-000000000114', '350700', 'ERZJ', 'http://www.baidu.com', '1', SYSDATE);
INSERT INTO T_MOCK_EXAM_ENTRY (ID, CITY_CODE, EXAM_TYPE, ENTRY_URL, STATUS, CREATE_TIME)
VALUES ('10000000-0000-0000-0000-000000000115', '350800', 'ERJZ', 'http://www.baidu.com', '1', SYSDATE);
INSERT INTO T_MOCK_EXAM_ENTRY (ID, CITY_CODE, EXAM_TYPE, ENTRY_URL, STATUS, CREATE_TIME)
VALUES ('10000000-0000-0000-0000-000000000116', '350800', 'ERZJ', 'http://www.baidu.com', '1', SYSDATE);
INSERT INTO T_MOCK_EXAM_ENTRY (ID, CITY_CODE, EXAM_TYPE, ENTRY_URL, STATUS, CREATE_TIME)
VALUES ('10000000-0000-0000-0000-000000000117', '350900', 'ERJZ', 'http://www.baidu.com', '1', SYSDATE);
INSERT INTO T_MOCK_EXAM_ENTRY (ID, CITY_CODE, EXAM_TYPE, ENTRY_URL, STATUS, CREATE_TIME)
VALUES ('10000000-0000-0000-0000-000000000118', '350900', 'ERZJ', 'http://www.baidu.com', '1', SYSDATE);


-- =====================================================================================
-- 四点一、指标库前端契约字段初始化修正
--      说明：ALLOW_EDIT/EMPTY_STRATEGY/OVERWRITE_STRATEGY 对齐系统管理-指标库管理页面。
-- =====================================================================================
UPDATE T_INDICATOR_LIB
   SET ALLOW_EDIT = '0', EMPTY_STRATEGY = 'no_echo', OVERWRITE_STRATEGY = 'no_overwrite'
 WHERE FIELD_NAME IN ('name', 'idType', 'idCard', 'birthday', 'mobile');

UPDATE T_INDICATOR_LIB
   SET ALLOW_EDIT = '1', EMPTY_STRATEGY = 'prompt_user', OVERWRITE_STRATEGY = 'no_overwrite'
 WHERE FIELD_NAME = 'sex';

UPDATE T_INDICATOR_LIB
   SET ALLOW_EDIT = '1', EMPTY_STRATEGY = 'show_default', ECHO_DEFAULT = NVL(ECHO_DEFAULT, '汉族'), OVERWRITE_STRATEGY = 'no_overwrite'
 WHERE FIELD_NAME = 'nation';

UPDATE T_INDICATOR_LIB
   SET ALLOW_EDIT = '1', EMPTY_STRATEGY = 'no_echo', OVERWRITE_STRATEGY = 'no_overwrite'
 WHERE FIELD_NAME IN ('email', 'address');


-- =====================================================================================
-- 准考证 PDF 模板基线：新建环境执行本文件后即可预览或下载；存量环境改执行
-- exam/patch-20260727-admit-ticket-template.sql，不能对同一数据库重复执行两套初始化语句。
-- =====================================================================================
INSERT INTO T_ADMIT_TICKET_TEMPLATE
    (ID, TEMPLATE_CODE, TEMPLATE_VERSION, TEMPLATE_CONTENT, ACTIVE_FLAG, CREATE_TIME, UPDATE_TIME)
VALUES
    ('10000000-0000-0000-0000-000000000701', 'COMPUTER', 1,
     TO_CLOB('<html><head><meta charset="UTF-8"/><style>@page{size:A4;margin:14mm}body{font-family:AdmitTicketChinese,sans-serif;font-size:12px;color:#111}.watermark{position:absolute;top:250px;left:210px;color:#ddd;font-size:76px;transform:rotate(-30deg)}h1,h2{text-align:center;margin:0 0 8px}.info{width:100%;border-collapse:collapse}.info td{border:1px solid #222;padding:7px}.label{background:#f5f5f5;text-align:center;font-weight:bold;width:14%}.photo{width:92px;text-align:center}.photo img{width:78px;height:104px;object-fit:cover}.section{font-weight:bold;text-align:center;background:#f5f5f5;padding:8px;border:1px solid #222;border-bottom:0}.notice{border:1px solid #222;padding:9px;line-height:1.8}.red{color:#b42318}</style></head><body><div class="watermark">{{watermark}}</div><h1>{{projectName}}</h1><h2>准 考 证（机考）</h2><table class="info"><tr><td class="label">姓名</td><td>{{candidateName}}</td><td class="label">报名序号</td><td>{{regNo}}</td><td class="photo" rowspan="3"><img src="{{photoDataUri}}"/></td></tr><tr><td class="label">身份证号</td><td colspan="3">{{idCard}}</td></tr><tr><td class="label">考区</td><td>{{examArea}}</td><td class="label">报考级别</td><td>{{examLevel}}</td></tr><tr><td class="label">报考专业</td><td colspan="4">{{applyMajor}}</td></tr><tr><td class="label">考试地点</td><td colspan="4">{{examSite}}</td></tr></table>')
     || TO_CLOB('<div class="section">考试安排</div><table class="info"><tr><td class="label">准考证号</td><td>{{admitNo}}</td><td class="label">科目</td><td>{{subjectInfo}}</td></tr><tr><td class="label">考试时间</td><td>{{examTime}}</td><td class="label">考场 / 座位</td><td>{{examRoom}} / {{seatNo}}</td></tr></table><p class="red">请携带纸质准考证和本人有效身份证件参加考试；信息有误请及时联系主管部门。</p><div class="notice"><b>应试人员须知</b><br/>1. 请携带准考证和有效身份证件入场。<br/>2. 请提前到达机考考点，服从现场安排。<br/>3. 开考后按系统提示作答，不得擅自离场。</div></body></html>'),
     '1', SYSDATE, SYSDATE);

INSERT INTO T_ADMIT_TICKET_TEMPLATE
    (ID, TEMPLATE_CODE, TEMPLATE_VERSION, TEMPLATE_CONTENT, ACTIVE_FLAG, CREATE_TIME, UPDATE_TIME)
VALUES
    ('10000000-0000-0000-0000-000000000702', 'PAPER', 1,
     TO_CLOB('<html><head><meta charset="UTF-8"/><style>@page{size:A4;margin:14mm}body{font-family:AdmitTicketChinese,sans-serif;font-size:12px;color:#111}.watermark{position:absolute;top:250px;left:210px;color:#ddd;font-size:76px;transform:rotate(-30deg)}h1,h2{text-align:center;margin:0 0 8px}.info{width:100%;border-collapse:collapse}.info td{border:1px solid #222;padding:7px}.label{background:#f5f5f5;text-align:center;font-weight:bold;width:14%}.photo{width:92px;text-align:center}.photo img{width:78px;height:104px;object-fit:cover}.section{font-weight:bold;text-align:center;background:#f5f5f5;padding:8px;border:1px solid #222;border-bottom:0}.notice{border:1px solid #222;padding:9px;line-height:1.8}.red{color:#b42318}</style></head><body><div class="watermark">{{watermark}}</div><h1>{{projectName}}</h1><h2>准 考 证（纸笔考试）</h2><table class="info"><tr><td class="label">姓名</td><td>{{candidateName}}</td><td class="label">报名序号</td><td>{{regNo}}</td><td class="photo" rowspan="3"><img src="{{photoDataUri}}"/></td></tr><tr><td class="label">身份证号</td><td colspan="3">{{idCard}}</td></tr><tr><td class="label">考区</td><td>{{examArea}}</td><td class="label">报考级别</td><td>{{examLevel}}</td></tr><tr><td class="label">报考专业</td><td colspan="4">{{applyMajor}}</td></tr><tr><td class="label">考试地点</td><td colspan="4">{{examSite}}</td></tr></table>')
     || TO_CLOB('<div class="section">考试安排</div><table class="info"><tr><td class="label">准考证号</td><td>{{admitNo}}</td><td class="label">科目</td><td>{{subjectInfo}}</td></tr><tr><td class="label">考试时间</td><td>{{examTime}}</td><td class="label">考场 / 座位</td><td>{{examRoom}} / {{seatNo}}</td></tr></table><p class="red">请携带纸质准考证和本人有效身份证件参加考试；信息有误请及时联系主管部门。</p><div class="notice"><b>应试人员须知</b><br/>1. 请携带准考证和有效身份证件入场。<br/>2. 请提前到达考场并按座位号就座。<br/>3. 请按规定使用答题卡和试卷。</div></body></html>'),
     '1', SYSDATE, SYSDATE);

-- 准考证模板 V2：按已确认的机考、纸笔考试预览稿提供版式及须知。
UPDATE T_ADMIT_TICKET_TEMPLATE
SET ACTIVE_FLAG = '0',
    UPDATE_TIME = SYSDATE
WHERE TEMPLATE_CODE IN ('COMPUTER', 'PAPER')
  AND ACTIVE_FLAG = '1';

INSERT INTO T_ADMIT_TICKET_TEMPLATE
    (ID, TEMPLATE_CODE, TEMPLATE_VERSION, TEMPLATE_CONTENT, ACTIVE_FLAG, CREATE_TIME, UPDATE_TIME)
VALUES
    ('10000000-0000-0000-0000-000000000703', 'COMPUTER', 2,
     TO_CLOB('<html><head><meta charset="UTF-8"/><style>@page{size:A4;margin:8mm}body{font-family:AdmitTicketChinese,SimSun,serif;color:#111;font-size:10.5pt;line-height:1.55}.ticket{width:100%}.title{margin:17px 0 23px;text-align:center;font-size:20pt;letter-spacing:2px}.base,.schedule{width:100%;border-collapse:collapse;table-layout:fixed}.base td,.schedule td{border:1px solid #333;padding:8px 10px;vertical-align:middle}.label{width:10%;background:#f7f7f7;font-weight:bold;text-align:center;white-space:nowrap}.value{width:34%}.photo{width:13%;padding:0!important;text-align:center}.photo img{width:96px;height:126px;margin:10px;object-fit:cover}.site{height:28px}.schedule th,.schedule td{border:1px solid #333;padding:9px 7px;text-align:center}.schedule th{background:#edf2ff;font-size:11pt}.warning{border:1px solid #333;border-top:0;padding:10px 14px;color:#e43d30;line-height:1.8}.notice{border:1px solid #333;border-top:0;padding:12px 14px 14px}.notice-title{text-align:center;font-size:14pt;font-weight:bold;letter-spacing:7px;margin:3px 0 10px}.notice ol{margin:0;padding-left:25px}.notice li{padding-left:4px;margin:0 0 7px;text-align:justify}.watermark{position:fixed;top:43%;left:28%;z-index:-1;color:#eee;font-size:54pt;transform:rotate(-30deg)}</style></head><body><div class="watermark">{{watermark}}</div><div class="ticket"><div class="title">{{projectName}}（机考）准考证</div><table class="base"><tr><td class="label">姓　名</td><td class="value">{{candidateName}}</td><td class="label">报名序号</td><td class="value">{{regNo}}</td><td class="photo" rowspan="4"><img src="{{photoDataUri}}"/></td></tr><tr><td class="label">身份证号</td><td colspan="3">{{idCard}}</td></tr><tr><td class="label">考　区</td><td>{{examArea}}</td><td class="label">报考级别</td><td>{{examLevel}}</td></tr><tr><td class="label">报考专业</td><td>{{applyMajor}}</td><td class="label">工作单位</td><td>{{workUnit}}</td></tr><tr><td class="label">考点地址</td><td class="site" colspan="4">{{examSite}}</td></tr></table><table class="schedule"><tr><th style="width:25%">准考证号</th><th style="width:16%">科目</th><th style="width:25%">考试时间</th><th style="width:17%">考场</th><th style="width:17%">座位</th></tr><tr><td>{{admitNo}}</td><td>{{subjectInfo}}</td><td>{{examTime}}</td><td>{{examRoom}}</td><td>{{seatNo}}</td></tr></table><div class="warning">注意：请携带纸质准考证和有效期内的身份证原件，按照应试人员须知要求参加考试。请认真核对报考信息，信息有误请于 <strong>报名截止前</strong> 联系：0591-38161636-2。学校无法提供停车位，建议考生乘坐公共交通工具出行，请提前熟悉路线，提早出行。</div><div class="notice"><div class="notice-title">应 试 人 员 须 知</div><ol><li>本次考试为计算机化考试（即机考）。应试人员可提前在福建省建设执业资格注册中心网站通过模拟作答系统熟悉考试作答界面。</li><li>应试人员应提前熟悉准考证上指定的考试地点，确认考试地点的具体位置和乘车路线。考试当天请预留足够时间并尽量选择公共交通工具前往，应试人员可于考前1小时进入考点。</li><li>自考试开始前30分钟起，应试人员可凭本人准考证和有效居民身份证件（不含电子证照）进入指定考场，对号入座。</li><li>应试人员参加考试可携带的文具只限于蓝色或黑色钢笔、签字笔。严禁将手机、智能手表（手环）、蓝牙耳机等具有通信、记录、拍照、存储、传输功能的电子设备及与考试内容相关的资料等物品带入考场座位。</li>')
     || TO_CLOB('<li>《建设工程施工管理》和《专业工程管理与实务》科目配发草稿纸，应试人员须写上姓名和准考证号，考后单独收回；其余科目不配发草稿纸。</li><li>开始考试5分钟后，一律禁止进入考场。《专业工程管理与实务》科目开始考试2小时内不得交卷离场；其余科目开始考试1小时45分钟内不得交卷离场；离场后不得再次进入考场。</li><li>应试人员应按照考试系统的提示登录系统，须认真阅读《考场规则》及《操作指南》，并点击“阅读并同意”和“继续”按钮。</li><li>考试开始后，考试系统将自动进行计时，应试人员作答时间以考试系统计时器显示的结果为准。</li><li>应试人员不得将草稿纸和考试相关信息以任何方式带出考场，交卷后不得在考场附近逗留、谈论。</li><li>考试违纪违规行为按照人力资源和社会保障部《违纪违规行为处理规定》处理。</li></ol></div></div></body></html>'),
     '1', SYSDATE, SYSDATE);

INSERT INTO T_ADMIT_TICKET_TEMPLATE
    (ID, TEMPLATE_CODE, TEMPLATE_VERSION, TEMPLATE_CONTENT, ACTIVE_FLAG, CREATE_TIME, UPDATE_TIME)
VALUES
    ('10000000-0000-0000-0000-000000000704', 'PAPER', 2,
     TO_CLOB('<html><head><meta charset="UTF-8"/><style>@page{size:A4;margin:8mm}body{font-family:AdmitTicketChinese,SimSun,serif;color:#111;font-size:10.5pt;line-height:1.55}.ticket{width:100%}.title{margin:17px 0 23px;text-align:center;font-size:20pt;letter-spacing:2px}.base,.schedule{width:100%;border-collapse:collapse;table-layout:fixed}.base td,.schedule td{border:1px solid #333;padding:8px 10px;vertical-align:middle}.label{width:10%;background:#f7f7f7;font-weight:bold;text-align:center;white-space:nowrap}.value{width:34%}.photo{width:13%;padding:0!important;text-align:center}.photo img{width:96px;height:126px;margin:10px;object-fit:cover}.site{height:28px}.schedule th,.schedule td{border:1px solid #333;padding:9px 7px;text-align:center}.schedule th{background:#edf2ff;font-size:11pt}.warning{border:1px solid #333;border-top:0;padding:10px 14px;color:#e43d30;line-height:1.8}.notice{border:1px solid #333;border-top:0;padding:12px 14px 14px}.notice-title{text-align:center;font-size:14pt;font-weight:bold;letter-spacing:7px;margin:3px 0 10px}.notice ol{margin:0;padding-left:25px}.notice li{padding-left:4px;margin:0 0 7px;text-align:justify}.watermark{position:fixed;top:43%;left:28%;z-index:-1;color:#eee;font-size:54pt;transform:rotate(-30deg)}</style></head><body><div class="watermark">{{watermark}}</div><div class="ticket"><div class="title">{{projectName}}（纸笔）准考证</div><table class="base"><tr><td class="label">姓　名</td><td class="value">{{candidateName}}</td><td class="label">报名序号</td><td class="value">{{regNo}}</td><td class="photo" rowspan="4"><img src="{{photoDataUri}}"/></td></tr><tr><td class="label">身份证号</td><td colspan="3">{{idCard}}</td></tr><tr><td class="label">考　区</td><td>{{examArea}}</td><td class="label">报考级别</td><td>{{examLevel}}</td></tr><tr><td class="label">报考专业</td><td>{{applyMajor}}</td><td class="label">工作单位</td><td>{{workUnit}}</td></tr><tr><td class="label">考点地址</td><td class="site" colspan="4">{{examSite}}</td></tr></table><table class="schedule"><tr><th style="width:25%">准考证号</th><th style="width:16%">科目</th><th style="width:25%">考试时间</th><th style="width:17%">考场</th><th style="width:17%">座位</th></tr><tr><td>{{admitNo}}</td><td>{{subjectInfo}}</td><td>{{examTime}}</td><td>{{examRoom}}</td><td>{{seatNo}}</td></tr></table><div class="warning">注意：请携带纸质准考证和有效期内的身份证原件，按照应试人员须知要求参加考试。请认真核对报考信息，信息有误请于 <strong>报名截止前</strong> 联系：0591-38161636-2。学校无法提供停车位，建议考生乘坐公共交通工具出行，请提前熟悉路线，提早出行。</div><div class="notice"><div class="notice-title">应 试 人 员 须 知</div><ol><li>应试人员携带准考证和有效期内的法定身份证原件（与报名时一致，不含电子证件，驾照、护照、学历证书、户口簿及各类证明等不能作为替代证件参加考试）。入场后对号入座并将准考证和身份证件放在桌面右上角。</li><li>应试人员参加每个科目的考试各有不同的准考证号。考试时凭准考证上相应科目的考场号、座位号入座，并在试卷、答题卡规定的位置上准确填写（填涂）本人所在单位、姓名、准考证号。身份证原件和准考证两证不齐全的，不能参加考试。开始考试5分钟后，不得入场；《专业工程管理与实务》科目开始考试2小时内不得交卷离场；其余科目开始考试1小时45分钟内不得交卷离场。</li><li>应试人员应试时携带的文具仅限于黑色签字笔、2B铅笔、无封套橡皮、计算器（无声、无文本编辑功能），开考后不得传递任何物品。严禁将手机、智能手表（手环）、蓝牙耳机等具有通信、记录、拍照、存储、传输功能的电子设备带入考场座位。</li>')
     || TO_CLOB('<li>《建设工程施工管理》和《建设工程法规及相关知识》科目试卷和答题卡配套发放，一一对应，考生应将答题卡页从试卷本上沿裁切线小心撕下，切勿损坏答题卡。</li><li>应试人员每场考试应在监考人员所持的座次表上本人签名处签名。</li><li>二级建造师执业资格考试为闭卷考试，共3个科目。《建设工程施工管理》和《建设工程法规及相关知识》科目为选择题，以填涂答题卡的方式，用2B铅笔作答；《专业工程管理与实务》科目选择题用2B铅笔填涂和非选择题用黑色签字笔书写相结合的方式作答。</li><li>考场内时钟上的时间仅供参考，具体时间以学校统一响铃为准。</li></ol></div></div></body></html>'),
     '1', SYSDATE, SYSDATE);

COMMIT;

-- =====================================================================================
--  初始化数据结束
--  备注：
--   1) 业务运行数据(项目/科目/级别专业/报名/成绩/证书等)由前后端业务流程产生，本脚本不预置。
--   2) 数据字典(含 AREA 全国省市区树)统一复用 common/dict 的 T_DICT_TYPE/T_DICT_VALUE，
--      由唯一基线 exam/dict-data-init.sql 初始化（普通字典与 AREA 树已合并）；亦不写入管理端 T_DICT_LIST/T_DICT_ITEM。
--   3) 指标库 DICT_TYPE 列引用的字典码须存在于 T_DICT_TYPE.CODE。
-- =====================================================================================

-- =====================================================================================
-- 外部初始化数据依赖（执行顺序）
-- 1. exam/dict-data-init.sql：唯一字典初始化基线，包含业务字典 T_DICT_TYPE、T_DICT_VALUE 及 AREA 全国省/市/区树。
--    执行后调用 GET /dict/value/refresh?code=AREA 刷新 Redis，再执行 exam/dict-area-data-verify.sql，
--    确认 31/342/3056 层级和 3429 个节点均正确。
-- 2. mgt/mgt-data-init.sql：管理端栏目、URL、栏目-URL 关联及系统基础初始化数据。
-- 本文件只初始化业务基础数据；不得重复写入以上两类数据。
-- =====================================================================================
