# 接口清单

所有接口都在 `/api` 下；未配置大模型时，`engine` 字段返回 `rule`，并在界面上标注「离线规则/检索引擎」。

`subject` 参数只接受统一的 9 科口径：`语文 / 数学 / 英语 / 物理 / 化学 / 生物 / 政治 / 历史 / 地理`
（是「英语」，不是「外语」）；9 科都有知识底座与种子题，`GET /api/knowledge` 不带参数时返回全部学科。

## 系统与档案

| 方法 | 路径 | 说明 |
| --- | --- | --- |
| GET | `/api/health` | 引擎状态（是否配置大模型/ASR/字幕/搜索）+ 题库规模 + `daily_sync` 摘要 + 免责说明 |
| GET | `/api/profile` | 学生档案 + 一分一段表概况 |
| PUT | `/api/profile` | 保存档案（姓名/省份/年级/选科/目标分/高考年份）；校验 9 科标准名并返回完整档案 |
| POST | `/api/profile/score-table` | 导入一分一段表 `{table:[{score,rank}],province?}`（至少 2 行） |

## 题库 / 知识底座

| 方法 | 路径 | 说明 |
| --- | --- | --- |
| GET | `/api/knowledge?subject=` | 考纲知识树（学科 → 模块 → 考点，含权重/核心思想/常见陷阱/考法） |
| GET | `/api/questions` | 检索与分页：`q,subject,knowledge_ids,b_min,b_max,qtype,source_type,sort(default/random/difficulty_asc/difficulty_desc/newest),seed,offset,limit`；返回 `items,count,total,offset,limit,sort` |
| POST | `/api/questions/pick` | 智能选题：`{subject,qtype,source_type,difficulty(all/easy/medium/hard),knowledge_ids,count,seed}` 从题库直接随机选题 |
| GET | `/api/questions/daily` | 每日轮换必刷选题：`date,subject,reroll,limit`；同日默认稳定，跨 9 科均衡抽取 |
| GET | `/api/questions/{id}` | 题目详情 + `related` / `similar`（按同考点从题库筛选） |
| POST | `/api/questions` | 新建题目（个人上传；校验学科/题型/分值/IRT 参数范围） |
| GET | `/api/error-types` | 错因枚举 |

## 每日公开题源自动同步（免 Key，遵守 robots.txt）

前端入口：`#/bank` →「每日更新」tab、首页「今日题源同步」卡片、`#/exams`「同步今日公开题源」按钮。
后台启动时若当日尚未同步则自动跑一次，之后按 `AUTO_SYNC_INTERVAL_MIN`（默认 360 分钟）定时检查；测试环境通过 `XUEBAN_DISABLE_AUTO_SYNC=1` 关闭。

| 方法 | 路径 | 说明 |
| --- | --- | --- |
| GET | `/api/sync/status` | 自动同步开关、渠道数、今日发布数、累计动态数、网页入库题数与最近一次运行记录 |
| GET | `/api/sync/channels` | 9 个已验证公开同步渠道（高考100 模考/总汇/5 科专栏、中学历史教学园地、高考网高三试卷）健康统计与 robots 说明 |
| GET | `/api/sync/feeds` | 最新模考/试卷动态流：`q,subject,source_key,today_only,limit,offset`；返回 `items,count,total,today`（北京时间） |
| POST | `/api/sync/run` | 手动触发同步 `{source_keys,auto_import_questions,import_limit}`；自动关联匹配的联考写入 `exam_updates`（`provider="live_sync"`） |
| POST | `/api/sync/feeds/{feed_id}/import` | 对支持抓取的公开页面一键抽题入库（仅标题流或付费域名返回 400） |

## 作答与四层拆解

| 方法 | 路径 | 说明 |
| --- | --- | --- |
| POST | `/api/attempts` | 提交作答 → 返回 `grade`（判分明细）+ `diagnosis.layers{origin,essence,traps,gap}` + `scene`（动态图）+ `similar` + `card_id` |
| PATCH | `/api/attempts/{id}/error-type` | 手动修正错因（保留 `layers.gap` 原有证据与建议） |

## 理科动态图

| 方法 | 路径 | 说明 |
| --- | --- | --- |
| GET | `/api/scenes` | 已注册场景列表 |
| GET | `/api/scenes/{key}` | 场景规格 + 约束校验结果 |
| POST | `/api/scenes/{key}/instantiate` | 用 `overrides` 实例化参数（非法参数返回 400） |

## 试卷 OCR 与 PDF 直出

| 方法 | 路径 | 说明 |
| --- | --- | --- |
| POST | `/api/papers/upload` | 上传 PDF/图片 → OCR 切题（拒绝空文件；返回 `items` + `warnings`） |
| GET | `/api/papers` · `/api/papers/{id}` | 试卷列表 / 详情（含 `image_urls` 原题裁图） |
| PUT | `/api/papers/{id}/items` | 保存人工校正（按 index 合并，保留 OCR 字段） |
| POST | `/api/papers/{id}/import` | 选中/全部入库 `{indexes:[]}` |
| DELETE | `/api/papers/{id}` | 删除试卷（同步清理上传原文件与裁图） |
| POST | `/api/export/paper` | 试卷篮 → A4 PDF（Typst 排版，可附答案解析） |

## 复盘

| 方法 | 路径 | 说明 |
| --- | --- | --- |
| GET | `/api/review/overview` | 累计作答/正确率/连续天数/待复习/错因分布 |
| GET | `/api/review/radar?subject=` | 模块能力雷达（掌握度 + 能力上限） |
| GET | `/api/review/heatmap?days=` | 学习热力图（截止当日 UTC） |
| GET | `/api/review/projection` | 动态估分：各科得分/上限/区间 + 总分 + 排名（不足 750 分制时给 `rank_note`） |
| GET | `/api/review/plan?subject=&top_k=` | 提分方案（按边际提分效率排序，含推荐切片与练习） |
| GET | `/api/review/weekly` | 周报（本周 vs 上周 + 下周重点） |
| GET | `/api/review/full` | 完整复盘报告（概览+估分+雷达+热力图+方案） |
| GET | `/api/review/attempts?limit=&subject=` | 最近作答（自由作答题回退 `stem_preview`） |
| GET | `/api/review/cards?limit=` | 待复习错题卡片 |
| POST | `/api/review/cards/{id}/review` | 复习评分 `{rating:1..4}`（FSRS 决定下次间隔） |

## 看课（B站官方嵌入 + 笔记）

| 方法 | 路径 | 说明 |
| --- | --- | --- |
| GET | `/api/bili/search?q=&page=` | B站课程检索 |
| GET | `/api/bili/video/{bvid}` | 视频详情与分P |
| POST | `/api/bili/clips` | 加入课程（可拉字幕） |
| GET | `/api/bili/clips` · `/api/bili/clips/{id}` · DELETE | 课程列表 / 详情 / 移除 |
| GET | `/api/bili/clips/{id}/locate?q=` | 字幕定位考点 → 返回空降时间 |
| GET | `/api/bili/recommend?q=&knowledge_ids=&limit=` | 按考点推荐切片（`limit` 范围 1–50） |
| GET/POST | `/api/notes` | 时间戳笔记（创建返回完整字段） |
| DELETE | `/api/notes/{id}` | 删除笔记 |

## 伴学问答

| 方法 | 路径 | 说明 |
| --- | --- | --- |
| POST | `/api/ask` | 一次性问答（返回 `engine`、`answer_md`、`context`） |
| POST | `/api/ask/stream` | SSE 流式：`{"engine"}` → `{"delta"}`… → `{"meta":{"context","scene"}}` → `data: [DONE]`（透传 `use_llm` 与 `frame_data_url`） |
| POST | `/api/ask/voice` | 语音提问（需配置 ASR，否则 400 并说明原因） |

## 实时抓取入库

| 方法 | 路径 | 说明 |
| --- | --- | --- |
| GET | `/api/crawl/search?q=&limit=` | 公开网页搜索（未配置搜索服务时返回空结果 + 说明） |
| POST | `/api/crawl/import` | 抓取公开页面并抽题入库 `{url,subject,refresh}`（支持 GB18030 解码、行内选项与填空识别）；付费题库域名直接 400 |
| GET | `/api/crawl/cache` · `/api/crawl/sources` | 抓取缓存 / 已入库的公开来源题目 |
| DELETE | `/api/crawl/sources/{qid}` | 删除公开网页来源题目（拒绝删除种子题/个人上传题，并清理关联复习卡片） |
| GET | `/api/crawl/policy` | 合规策略（robots、User-Agent、缓存天数、拒绝站点） |

## 名校联考雷达（联考日历 + 实时题源）

前端页面：`#/exams`（联考日历 / 题源导航两个 tab）。所有接口与 `frontend/js/api.js` 一一对应，
`tests/test_api_contract.py` 会强制校验两侧的方法与路径完全一致。

| 方法 | 路径 | 说明 |
| --- | --- | --- |
| GET | `/api/exams?q=&exam_type=&status=&followed=&limit=` | 联考列表：`items` + `counts{total,followed,upcoming,live,finished,rolling,updates}` + `today` + `kinds`；内置事件 `builtin=true` |
| POST | `/api/exams` | 新增自建联考：`name,exam_type,region,grade,exam_year,start_date,end_date,date_precision,date_note,tags,subjects,note,source_url` |
| GET | `/api/exams/sources` | 题源渠道目录：23 个渠道 + `categories/kinds/default_subjects/exam_types/date_precisions/search_provider/policy{paid_hosts,note,robots}` |
| GET | `/api/exams/{id}` | 详情：`exam`（含 `status/status_label/days_to_start/coverage/subjects_covered/update_count`）+ `updates` + `kinds` |
| PATCH | `/api/exams/{id}` | 局部更新（含 `followed` 关注开关）；内置联考也可关注，但不能删除 |
| DELETE | `/api/exams/{id}` | 删除自建联考及其资料；内置联考返回 400 |
| GET | `/api/exams/{id}/channels?subject=` | 渠道直达：返回 `query`（检索词）与每个渠道的站内搜索链接；付费题库只给官方入口/站内搜索 |
| POST | `/api/exams/{id}/refresh` | 用已配置的搜索服务刷新公开资料 `{subject,limit}`；未配置 `SEARCH_PROVIDER` 时返回 `provider:"none"` + 明确提示；检索服务调用失败时 `failed:true` + `message`，不伪造结果 |
| GET | `/api/exams/{id}/bili?subject=&limit=` | B站官方搜索实时找解析视频（无需 Key；失败时返回 `items:[]` + `message`） |
| POST | `/api/exams/{id}/updates` | 登记公开链接 `{url,subject,kind,title,source_name,snippet,import_questions}`；重复链接返回 `duplicate:true`；付费页 `paid:true` 且拒绝 `import_questions` |
| POST | `/api/exams/{id}/updates/{uid}/import` | 抓取该公开链接并抽题入库；付费页直接 400；正文抓取遵守 robots.txt 与 7 天缓存 |
| DELETE | `/api/exams/{id}/updates/{uid}` | 删除资料链接（不动已入库题目，来源题目可在 `/api/crawl/sources` 单独删除） |

`date_precision` 取值：`confirmed`（确认日期）/ `window`（预计窗口）/ `rolling`（滚动场次，日期以学校通知为准）。
内置联考日期来自公开报道整理，仅作提醒；`refresh` 结果的 `found/added/updated/blocked/irrelevant` 全部为真实统计。
