# 硕士学位论文 Typst 模板

本仓库提供北京理工大学硕士开题报告、文献综述与大论文的纯模板骨架。题目、身份信息和研究内容均需按实际情况填写；现有示范正文与参考文献仅用于展示排版。

## 目录结构

```text
meta.typ                  # 三类文档共享元数据
references.bib            # 共享参考文献库（现为示范条目）
figures/                  # 共享插图
templates/                # 排版模板与组件
  lib.typ                 # 统一导出入口
  common.typ              # 字体、字号、三线表等公共组件
  proposal.typ            # 开题封面、正文框与框内参考文献
  review.typ              # 综述封面、正文与导师评阅区
  review-notes.typ        # 双图层审阅批注与未闭环检查
  thesis.typ              # 大论文排版
  thesis-statements.typ   # 大论文声明页
  assets/                 # 校标、CSL 等内置资源
proposal/
  report.typ              # 开题报告入口
  official/               # 官方通知、Word 模板及评审材料原件
literature/
  review.typ              # 文献综述入口
  notes.md                # 文献梳理记录
thesis/
  main.typ                # 大论文入口
  chapters/               # 分章正文
  backmatter/             # 附录与成果
  abstract.typ            # 中文摘要
  abstract-en.typ         # 英文摘要
  acknowledgements.typ    # 致谢
docs/                     # 过程调研、设计蓝图与导师意见
```

## 元数据与正文

先编辑 [meta.typ](meta.typ)：题目、中英文姓名、学号、导师、培养单位等由三个入口通过 `#import "/meta.typ"` 读取。开题与综述共用的专业学位类别与领域，以及大论文的学位、分类号、日期等扩展字段也集中于此。

在 [proposal/report.typ](proposal/report.typ)、[literature/review.typ](literature/review.typ) 和 [thesis/main.typ](thesis/main.typ) 填写各文档正文。文档独有或可选覆写的字段留在各入口，例如综述题目、关键词和签署日期，大论文中英文摘要、关键词及符号表。可选元数据使用 `none` 省略；大论文部分封面字段可用空字符串保留空下划线。

排版组件统一从 [templates/lib.typ](templates/lib.typ) 导入：`neat-table` 提供五号字紧凑三线表；`subhead`、`subsub`、`body-par` 用于开题框内标题与首行缩进正文。开题的 `bib` 紧跟 `rationale`，与正文共用“选题依据”的可跨页边框；带参考文献的框使用自然高度，其他框按模板最小高度补白。参考文献保留北理工 CSL 格式与英文 `et al.` / 中文 `等.` 规则。此外，[templates/lib.typ](templates/lib.typ) 还导出双图层审阅批注标记 `fix`、`keep`、`ask`、`lock`、`done`、`defer`，`proposal` 与 `literature-review` 均支持通过 `review-mode: true/false` 控制是否渲染右侧批注栏。

综述保留官方封面与说明页版式，并修正了原件封面“学科/研究方向”与说明页“学术型硕士”笔误，统一为“类别/领域”与“专业学位硕士”；不设置独立摘要栏，关键词写入 PDF 元数据，默认显示指导教师评阅意见与签署区。开题和综述的具体填写、评审与提交要求请对照 [proposal/official/](proposal/official/) 中的原件及适用通知。

## 编译与预览

安装 Typst，并在项目根目录运行（中文字体使用 Windows 宋体、黑体等，西文使用 Times New Roman）：

```powershell
typst compile --root . literature/review.typ
typst compile --root . proposal/report.typ
typst compile --root . thesis/main.typ

# 实时预览
typst watch --root . proposal/report.typ

# 大论文定稿与盲审
typst compile --root . --input draft=false thesis/main.typ thesis/final.pdf
typst compile --root . --input blind=true --input draft=false thesis/main.typ thesis/blind.pdf
```

默认编译产物分别位于 `literature/review.pdf`、`proposal/report.pdf`、`thesis/main.pdf`；这些文件以及定稿、盲审输出均由 `.gitignore` 忽略。

使用 Tinymist 编辑分章文件时，在 `thesis/main.typ` 执行 `Typst: Pin the Main File to the Currently Open Document`；切回开题或综述时执行 `Typst: Unpin the main file`。

## 双图层审阅批注

开题报告（`proposal`）与文献综述（`literature-review`）内置零外部包依赖的双图层审阅批注系统：正文流仅注入零占位锚点，开启审阅模式时向右外扩独立批注栏并同步增大右边距，确保开关批注栏前后左侧正文版心与分页完全一致。

- 常用批注标签：`#fix[意见]`（修改指令，可用 `#defer[原因]` 暂缓）、`#keep[要点]`（保护约束）、`#ask[问题]`（核查讨论）、`#lock[说明]`（定稿锁定）、`#done("ID", note: "改动简述")[原意见]`（已改待验收）；默认零占位锚点，需要框定具体词句时可传入 `on: [...]`。

```powershell
# 开启 / 关闭右侧批注栏（命令行参数优先于文档内 review-mode 开关）
typst compile --root . --input review=1 proposal/report.typ
typst compile --root . --input review=0 proposal/report.typ
typst compile --root . --input review=1 literature/review.typ

# 正式导出前检查是否存在未闭环批注（含 open 的 #fix/#ask 与待验收的 #done）
typst compile --root . --input review=0 --input review-check=1 proposal/report.typ
typst compile --root . --input review=0 --input review-check=1 literature/review.typ

# 导出文档中的全部批注清单
typst eval --root . 'query(<bit-review-note>)' --in proposal/report.typ
```

AI 辅助审阅修改的批注状态流转与防越界协作规范见 [AGENTS.md](AGENTS.md)。
