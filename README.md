# 溯源伴学 · AI 全链路伴学 APP

面向高中生的 AI 伴学应用（**语文 / 数学 / 英语 / 物理 / 化学 / 生物 / 政治 / 历史 / 地理 九科**）：看课伴学 + 桌宠实时问答、名校题库检索与课程推荐、智能试卷分析、
高考命题逻辑反向拆解（四层）、个人分数动态测算（IRT）、理科动态拆解图（Code-as-Visual）、
自动复盘与提分方案、名校联考雷达（T8 / 九师联盟 / 金太阳等日历 + 公开题源实时入库）、检索试卷 PDF 直出。

交付形态：**可安装 PWA（手机 / iPad / 桌面）+ FastAPI 后端**，单机 4 核 8G 即可跑通完整闭环。

---

## 1. 快速开始

```bash
./start.sh                      # 建 .venv、装依赖、起服务（0.0.0.0:8000）
PORT=9000 ./start.sh            # 换端口
SKIP_INSTALL=1 ./start.sh       # 依赖已装过，跳过 pip
```

或手动：

```bash
python -m venv .venv && source .venv/bin/activate
pip install -r requirements.txt
python -m uvicorn backend.main:app --host 0.0.0.0 --port 8000
```

打开 <http://localhost:8000>；手机 / iPad 用同一局域网地址访问，Safari「添加到主屏幕」或 Chrome「安装应用」即可当 APP 用。

> **跨网给别的设备用**：默认监听 `0.0.0.0`，`./start.sh` 启动时会直接把「同 Wi-Fi 访问」的局域网地址打印出来；
> 不在同一个网络时用 cloudflared / ngrok / frp 开隧道。公网暴露前的安全提醒、HTTPS 与 PWA 安装条件、
> 防火墙排查都写在 [《跨网访问说明.md》](跨网访问说明.md)。只想本机用就 `HOST=127.0.0.1 ./start.sh`。

首次启动会自动建库并灌入种子数据：**9 科 · 140 个考纲知识点 + 161 道原创母题/变式 + 10 个理科动态图场景 + 5 场内置联考**（语文 / 数学 / 英语 / 物理 / 化学 / 生物 / 政治 / 历史 / 地理全覆盖）。
没有配置任何大模型或搜索服务时，全链路仍然可用（走离线规则/检索引擎，界面会明确标注）。

> PDF 直出依赖 Typst 与中文字体：Debian/Ubuntu 装 `fonts-noto-cjk`；其它系统把字体目录写进
> `.env` 的 `TYPST_FONT_DIRS`。

## 2. 功能地图

| 页面 | 做什么 |
| --- | --- |
| 首页 | 学习概览、动态估分与能力上限、本周提分方案（按边际提分效率排序）、五个功能入口 |
| 看课 | B站课程实时检索 → 官方嵌入播放器播放 → 时间戳笔记 → 字幕定位「空降」→ 随时问桌宠；本地视频可截帧提问（指哪问哪） |
| 题库 | BM25 实时检索 + 知识点/难度过滤 → 做题计时 → 判分 → **四层命题拆解** → 错因归类 → 动态图 → 复习卡片；试卷篮一键 **PDF 直出**；考纲知识底座（点「看题」硬过滤到该考点）；公开网页实时抓取入库；10 个理科动态图 |
| 联考 | 联考日历（T8 八省八校 / 九师联盟 / 金太阳 / 省市一模二模，含确认日期、预计窗口、滚动场次三种精度）→ 考后题源直达（高考直通车、微信搜一搜、学科网、组卷网、菁优网、21世纪教育网、教习网、猿题库等 15 个渠道）→ 公开链接登记 → 一键抓题入库；B站解析视频实时检索；付费题库只给官方入口 |
| 阅卷 | 上传试卷 → OCR 切题（保留原题裁图）→ 人工校正 → 入库 → 逐题批改与四层拆解 |
| 复盘 | 学习概览 + 热力图 + 错因分布、能力雷达（实线掌握度 / 虚线能力上限）、估分与提分方案、错题复习（FSRS 间隔重复）、周报、档案与一分一段表导入、完整复盘报告（可复制） |
| 桌宠 | 右下角一键唤醒；结合当前视频字幕 + 考纲知识底座 + 题库母题流式回答；可存为笔记；配置 ASR 后支持语音提问 |

核心闭环（数据飞轮）：**每一次作答**同时更新能力估计（IRT）、错因分布、复习计划（FSRS）、
题库推荐和提分方案；所有数字都来自真实作答记录，没有随机生成的数据。

## 3. 技术栈与目录

- 后端：FastAPI + SQLAlchemy 2.0（默认 SQLite，可换 PostgreSQL）+ 自研 BM25 检索 + PyMuPDF + RapidOCR + Typst + sympy + numpy + httpx
- 前端：原生 ES Modules + KaTeX（已内置在 `frontend/vendor`）+ Canvas 动态图 + Service Worker，**无构建步骤**
- 没有 Celery / Redis / 向量库：MVP 阶段题库千级以内，BM25 + 标签过滤足够且零运维

```
backend/
  main.py            入口：建表 + 幂等灌种子 + 挂载前端
  models.py          数据模型（题目/知识点/作答/复习卡片/试卷/切片/笔记/档案/联考事件/联考资料）
  routers/           system · bank · papers · review · watch · crawl · exams
  services/          grading 判分 · diagnosis 四层拆解 · irt 估分 · fsrs 复习 · retrieval 检索
                     visual 动态图 · ocr 切题 · pdf_export 排版 · ask 伴学问答 · crawler 抓取
                     review 复盘 · practice 做题闭环 · exams 联考雷达 · seed 种子
  seed_data/         knowledge 考纲 · questions 题库 · exams 联考日历与题源渠道
                     knowledge_<学科>.py / questions_<学科>.py：其余 7 科的考纲与题库（按学科拆文件，结构同数学/物理）
frontend/            index.html · css · js（app/api/ui/subjects/components/scenes/pet/home/watch/bank/exams/grade/review）· sw.js · manifest
scripts/             validate_seed.py 种子自检 · net_info.py 局域网地址 · SEED_SPEC.md 补学科契约
tests/               test_api.py · test_seed_bank.py · test_seed_coverage.py · test_exams.py · test_api_contract.py · e2e.py（Playwright 全流程验收）
docs/                API.md · screenshots/ · sample_paper.pdf
```

### 3.1 九科知识底座与题库（可扩展）

学科口径固定为一套：`语文 · 数学 · 英语 · 物理 · 化学 · 生物 · 政治 · 历史 · 地理`（是「英语」，不是「外语」）。
后端种子、判分满分表、档案、题库筛选、看课、联考全部走同一套名字。

| 学科 | 知识点 | 模块 | 种子题 | 知识底座文件 |
| --- | --- | --- | --- | --- |
| 语文 | 15 | 7 | 16 | `knowledge_zh.py` / `questions_zh.py` |
| 数学 | 20 | 10 | 33 | `knowledge.py` / `questions.py` |
| 英语 | 14 | 7 | 16 | `knowledge_en.py` / `questions_en.py` |
| 物理 | 13 | 5 | 16 | `knowledge.py` / `questions.py` |
| 化学 | 16 | 8 | 16 | `knowledge_chem.py` / `questions_chem.py` |
| 生物 | 16 | 6 | 16 | `knowledge_bio.py` / `questions_bio.py` |
| 政治 | 16 | 6 | 16 | `knowledge_pol.py` / `questions_pol.py` |
| 历史 | 15 | 6 | 16 | `knowledge_hist.py` / `questions_hist.py` |
| 地理 | 15 | 6 | 16 | `knowledge_geo.py` / `questions_geo.py` |

每个知识点都带：模块、相对权重、核心思想、常见陷阱、常见设问、检索关键词；**每个考点都至少被 1 道题命中**，
所以雷达不会出现「未测知识点」，提分方案也不会推荐空模块。

**再加一门学科（或替换某科内容）只需 4 步**：

1. 在 `backend/seed_data/` 新建 `knowledge_<slug>.py`（导出 `NODES`）与 `questions_<slug>.py`（导出 `QUESTIONS`），
   结构照抄数学/物理；字段、体量、answer_key 口径见 [`scripts/SEED_SPEC.md`](scripts/SEED_SPEC.md)。
2. 在 `knowledge.py` / `questions.py` 末尾的导入清单里登记这两个模块。
3. 前端只改一处：`frontend/js/subjects.js` 的 `ALL_SUBJECTS`（题库/阅卷/复盘/看课/联考的学科下拉都读它）。
4. 跑自检：`.venv/bin/python scripts/validate_seed.py` —— schema、key 唯一、考点命中、选择题选项、
   母题-变式链路、`answer_key` 与标准答案自洽、`$` 成对、考点覆盖率，一次全查；再接
   `pytest tests/test_seed_coverage.py -q`。

## 4. 可选配置（`.env`）

复制 `.env.example` 为 `.env` 后按需填写，**全部可留空**：

| 变量 | 作用 | 不填时的行为 |
| --- | --- | --- |
| `LLM_API_KEY` / `LLM_BASE_URL` / `LLM_MODEL` | 命题拆解、伴学问答、错因归类、切题抽取 | 走离线规则/检索引擎，界面标注「未配置大模型」 |
| `ASR_API_KEY` | 语音提问转写 | 语音按钮置灰，文字提问可用 |
| `BILI_SESSDATA` | 拉取 B站 CC 字幕 | 只能拿标题/简介/分P，字幕定位不可用 |
| `SEARCH_PROVIDER` + `SERPER_API_KEY` / `TAVILY_API_KEY` / `BING_API_KEY` | 公开网页搜索（题库抓取 + 联考资料实时刷新） | 「实时抓取」与联考「实时刷新」只提示未配置，仍可粘贴公开链接直连抓取；B站解析视频搜索不受影响 |
| `PROVINCE` | 估分排名口径 | 使用「示例省」+ 示例一分一段表 |
| `HOST` / `PORT` | 监听地址与端口 | `0.0.0.0:8000`（同 Wi-Fi 可访问）；改 `HOST=127.0.0.1` 只留本机 |

## 5. 诚实标注与合规底线

- **不冒充真题**：内置题库是原创母题 + 原创变式，题目上直接标注来源；抓取入库的每道题都记录 `source_url`，可追溯、可删除。
- **不抓付费题库**：抓取器遵守 `robots.txt`、带固定 User-Agent、默认缓存 7 天；付费题库域名直接 400 拒绝（不触网）。联考雷达对学科网、组卷网、菁优网、21世纪教育网、教习网等同样只提供官方入口 / 站内搜索跳转，不抓取、不代下载。
- **联考日期不冒充官方**：内置日历来自公开报道整理，标注「确认日期 / 预计窗口 / 滚动场次」，页面明确提示「以学校通知为准」；实时刷新结果只存标题、链接与摘要，未配置搜索服务时如实提示“未配置”，不伪造“已更新”。
- **不盗链视频**：只用 B站官方嵌入播放器，不下载视频流；本地视频只在浏览器里播放，截帧只随提问发给模型（不落盘）。
- **不做跨应用悬浮窗**：桌宠只在本 APP 内（iOS 限制），桌面端面板打开时正文自动让位。
- **一分一段表是示例数据**：界面上明确标注，可在「复盘 → 档案」导入本省当年真实数据；只有 6 科满分合计 750 时才换算省排名。

## 6. 能力边界（先看这个再验收）

- OCR 切题只支持**单栏**版式；公式会丢结构（保留原题裁图，可交多模态模型看图批改）；切题结果必须人工核对后再入库。
- B站官方嵌入播放器**不回传播放进度**，所以伴学时间戳用「计时 + 手动同步」维护；字幕定位可以直接空降。
- 判分口径：选择题按字母；填空/解答题只校验 `answer_key` 里的最终结果——多个小问/多个得分点用 `;` 分隔（命中几个给几成的分，全中才算对），同一个空的多种写法用 `|` 分隔；语文/英语/历史/政治的简答题按「关键得分点关键词」判分，措辞差异较大，过程分仍需 AI 阅卷或自查；错因可手动修正。
- 动态图是 Code-as-Visual：模型只能实例化已注册的场景并赋值参数（带物理/数学约束校验），参数由公式实时计算，不允许生成任意代码，更不生成视频。
- 估分是「模块权重 × 期望得分率（IRT）」，能力上限 = 把运算/审题/时间类失分视为「会做」重算；没测过的模块标「未测」，不会凭空补曲线。

## 7. 测试与验收

```bash
python -m pytest -q                                               # 后端全链路：67 passed（缺 OCR 依赖时 1 项跳过）
python scripts/validate_seed.py                                   # 种子数据自检：9 科 140 考点 / 161 题
pip install playwright && playwright install chromium
python tests/e2e.py                                               # 浏览器全流程：36 项检查
```

`tests/test_seed_coverage.py` 把「9 科都有知识底座与题库、每个考点都有题命中、选择题 4 选项且答案自洽、
学科名只有标准 9 科」固化成回归测试；`scripts/validate_seed.py` 是补内容时的逐项自检器（含母题-变式链与
`answer_key` 自洽回放）。

`tests/test_api_contract.py` 会解析 `frontend/js/api.js` 与 FastAPI OpenAPI，强制两边的方法与路径
双向完全一致（当前 54 个路径 / 63 个方法+路径组合），防止“前端一套、后端一套”。

`tests/e2e.py` 会自己起一个临时实例（独立数据目录），把 6 个页面、所有 tab、做题→四层拆解、
试卷篮→PDF、OCR 上传→校正→入库→批改、复盘 6 个 tab、联考日历→详情→渠道→刷新→登记/删除、
桌宠流式问答、B站检索加课与笔记、深色主题、手机视口全部点一遍，并收集 console error / pageerror / HTTP>=400。

交付前在本机实测结果：**pytest 67 项全过（缺 OCR 依赖时 1 项跳过）；E2E 32/32 通过、应用侧 0 条报错**
（OCR 全链路 4 项在未安装 `rapidocr-onnxruntime` 的机器上自动记为 SKIP；仅 B站官方播放器 iframe 自身的
412/CORS 噪声，已单独归类不计入）。

### 本轮「9 科补全」的验收与顺手修掉的问题

补内容时逐题回放暴露了 4 个真实缺陷，全部已修并补了回归测试：

1. **乘方结果永远判错**：`_clean_expr` 先 `normalize` 再转 `**`，而 `normalize` 会把 `^` 剥掉，
   导致 `2^n-1`、`3*2^(2/3)` 这类 `answer_key` 一律解析失败 → 改为先转乘方再归一化。
2. **不等式判分在 Python 3.13+ 直接抛异常**：`any(_num_close(v, un) …)` 用了推导式里泄漏的变量 `v`，
   新版本解释器不再泄漏 → 显式遍历 `vals`。
3. **`sympify` 把括号答案解析成 list**：`(1,2)` 这类坐标/区间答案会返回 list，`.free_symbols` 直接 AttributeError
   → `_parse_expr` 只接受 `sympy.Basic`。
4. **9 科主观题判分口径不统一**：政治/历史的解答题把「多个得分点」写成 `a|b|c`（任一命中即满分），
   与其他学科把 `|` 当「同一空的备选写法」冲突 → 统一为「得分点用 `;`、同空备选写法用 `|`」，
   这样能按命中比例给部分分（`score_gained = 满分 × 命中比例`）。

另外顺手改掉的体验问题：

5. 学科口径统一：`外语` → `英语`（联考默认科目、种子联考、前端兜底全部对齐），并把 5 处前端硬编码科目列表
   收拢到 `frontend/js/subjects.js` 一处。
6. 雷达图轴标签在 6~8 个模块、长模块名时会截成「化学反应速率…」→ 改为自动换行 + 按轴数缩字号；
   语文两个阅读模块名去掉括注，图上直接可读。
7. 新档案默认选科改为「语数英 + 物化生」（满分 750），首页估分不再因为只有数学物理而无法换算省排名。
8. 测试与 E2E 的中文字体写死 Linux 路径、OCR 依赖缺失时整段失败 → 字体改为跨平台候选，
   缺 `rapidocr-onnxruntime` 或字体时自动 SKIP 并说明原因。

### 前几轮验收发现并已修复的问题

1. 题库首次进入是空列表（没有触发首屏检索）→ 改为默认浏览全库。
2. 「看题」知识点过滤只做加权、不过滤，会把全库都返回 → 接口改为硬过滤，并补了回归测试。
3. 题干截断会把公式切成半截（如 `$\dfrac{1`），前端漏出原始 TeX → 新增 `clip_md` 安全截断，复盘/推荐/抓取来源全部改用。
4. 试卷人工校正保存时 `answer` 为 `null` 触发 422；`PUT /items` 会丢掉 OCR 的 `score_detected/section/y_top/...` → 加 `answer_key` 字段 + None 归一化校验器，保存改为按 index 合并。
5. OCR 把同一行的 `A. 1/2  B. 1/3` 合并成一个选项 → 行内二次切分（只接受字母严格递增的标签）。
6. 板块模型动态图在大画布上缩成左下角一小块、`f=` 标注与物块标签重叠 → 按画布等比放大 + 标注移到物块上方。
7. 桌宠面板打开时会盖住卡片右侧按钮（点不到）→ 桌面端正文自动让出面板宽度。
8. 联考详情切换科目后，渠道区“检索词 / 复制”仍为空 → 后端 `channels.query` 回填到前端状态，并在关闭详情、删除联考时清空。
9. 联考新增弹窗依赖的 `default_subjects/exam_types/date_precisions` 后端未返回，前端只能硬编码兜底 → `/api/exams/sources` 补齐三个字段，新增真实契约测试防回归。

## 8. 演示材料

- `docs/sample_paper.pdf`：试卷篮导出的 A4 试卷（Typst 排版，含公式与答案解析）
- `docs/screenshots/`：E2E 跑出来的 28 张真实截图（桌面 / 深色 / 手机 / 联考）
- `docs/API.md`：接口清单（含联考雷达 12 个接口）
- `跨网访问说明.md`：同 Wi-Fi 直连 / 公网隧道 / HTTPS 与 PWA 安装 / 防火墙排查 / 暴露前的安全提醒
