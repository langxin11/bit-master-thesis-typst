# BIT Master Thesis Template Guardrails

本文件适用于基于北京理工大学专业学位硕士论文 Typst 模板开展的写作、排版与审阅协作会话（覆盖 `proposal/report.typ`、`literature/review.typ`、`thesis/main.typ` 及 `templates/`）。

## 1. 北理工专硕模板与文档职责约定
- 元数据唯一来源为 `meta.typ`，严禁在多个文档硬编码个人信息或题目；修改题目后必须检查 `proposal/report.typ` 与 `literature/review.typ` 封面两行折行是否劈断关键词（必要时使用显式换行）。
- 封面与说明页严格保持“专业学位硕士”“类别/领域”，不得回退为“学术型硕士”“学科/研究方向”。
- 遵循学院要求“文献综述报告的内容不再在开题报告中重复”：开题报告“国内外研究概况”应高度凝练，避免与 `literature/review.typ` 逐节同构复述。
- 正文排版组件与双图层审阅批注标记统一从 `/templates/lib.typ` 导入（`neat-table`、`subhead`、`subsub`、`body-par`、`faux-bold` 以及 `fix`、`keep`、`ask`、`lock`、`done`、`defer`）；`templates/` 目录保持零外部 Typst 包依赖。
- 仓库默认使用 Windows `CRLF` 换行，编辑现有文件时保持原换行风格。

## 2. Typst 版式与参考文献通用约定
- “小节标题 + 整幅大图”可包裹在 `breakable: false` 块中防止标题孤悬页底。
- 表格列宽与跨页断行须结合编译结果检查：避免日期列或首列维度名被迫折成单字孤行，跨页长表不得在页首劈出残缺孤行；优先使用 Typst `@label` 交叉引用，避免手写编号错指。
- 新增或修订 `references.bib` 时核查 BIT CSL 渲染结果，避免把预印本误标为期刊 `[J]`；确保中英文双语省略词正常（英文 `, et al.` / 中文 `, 等.`）。

## 3. 双图层审阅批注与防“大动干戈”协作约定
- **开关与独立门禁**：在 `proposal/report.typ`、`literature/review.typ` 顶部用 `review-mode: true/false` 开关右侧批注层，命令行 `--input review=0/1` 可随时覆盖（开/关必须保证左侧正文版心与分页零偏移）。正式导出前须独立运行未闭环检查：`typst compile --root . --input review=0 --input review-check=1 <目标.typ>`（排查清单可用 `typst eval --root . 'query(<bit-review-note>)' --in <目标.typ>`），确认无阻断项和重复 ID。
- **4 类标签与极简写法**：默认零占位锚点，仅框定词句时用 `on: [...]`。人工手写**可省略 ID 与 `scope`**，按位置自然区分范围：**放标题下 = 本节，放段落里 = 本段/紧邻句，放图表旁 = 该图表**（有歧义再手写 `scope` 或在文字中写明）；由 AI 在处理该轮批注时按节回填稳定 ID（如 `R2-F01`）以防换页串号。
  - `#fix[意见]`：修改指令（默认 `open`）；可改 `status: "deferred"` / `#defer[原因]` 暂缓，或改 `status: "cancelled"` / 直接删除撤销。
  - `#keep[要点]`：保护约束（`active`），改邻近内容时严禁删除、弱化或偷换。
  - `#ask[问题]`：核查/讨论（默认 `open`），**AI 严禁借此改正文**，仅在对话答复并可标为 `status: "answered", note: "..."`；待人工确认后删除或改 `status: "closed"` 关闭。
  - `#lock[说明]`：定稿锁定（`active`，可省略说明如 `#lock()`），未显式解锁前一个标点都不能动（AI 仅可补 ID，严禁改锁定正文与原意）。
- **待验收与最终关闭分离**：AI 改完 `#fix` 后**不得删原批注**，须转为 `#done("ID", note: "改动简述")[原意见]`（`pending-accept`）。`#done` 仅代表“AI 已改、待人验收”，在 `--input review-check=1` 下仍会阻断；仅人工删除或改 `status: "accepted"` 才算最终关闭。
- **AI 执行红线（省 token、不越界）**：
  - **无 `#fix` 即只读**：未标批注的段落严禁顺手润色、改衔接或扩写；处理时优先按批注索引局部切片读源码，非排版改动不喂整篇图片。
  - **大改先过方案**：涉及跨节重组、删减核心内容、改公式/符号口径、调实验矩阵或文献定位的 `#fix`，先给草案与影响范围，用户确认后再落盘。
  - **遇 `#lock` 冲突即停**：若改动与 `#lock` 区冲突，立即暂停并标明冲突 ID 与段落，等用户裁决。
  - **跨文件只查不擅改**：允许跨文件核查一致性，但**未获当前批注或用户明确授权的跨文件改动，只列清单报备（文件、位置、建议改法），严禁擅自动刀**。
  - **逐条回执**：每轮改完按稳定 ID 汇报“ID / 原批注 → 改动位置 → 实际改动 → 状态变更 → 跨文件报备清单”，不静默跳过任何一条。
