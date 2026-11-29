# 硕士学位论文工作区

当前阶段目标：**2026-12-18（周五）17:00 前完成开题初评**。日常仅维护 [literature/review.typ](literature/review.typ)（文献综述）与 [proposal/typst/report.typ](proposal/typst/report.typ)（专硕开题报告），共用 [references.bib](references.bib) 与 `figures/`；`thesis/`（2026 新规范硕士论文骨架，接口与注释见 [thesis/main.typ](thesis/main.typ)）暂冻结待正文阶段启用；`proposal/latex/` 已原地封存停更。

## 常用命令（根目录运行）

```powershell
# 开题阶段主工作流：编译 / 实时预览
typst compile --root . literature/review.typ
typst compile --root . proposal/typst/report.typ
typst watch --root . proposal/typst/report.typ

# 大论文骨架（冻结备查）：常规 / 定稿 / 盲审
typst compile --root . thesis/main.typ
typst compile --root . --input draft=false thesis/main.typ thesis/final.pdf
typst compile --root . --input blind=true --input draft=false thesis/main.typ thesis/blind.pdf
```

> **Tinymist 多文件编辑**：开题报告与文献综述为单文件，点开即写；编辑 `thesis/` 下分章文件报红时，在 [thesis/main.typ](thesis/main.typ) 执行 `Typst: Pin the Main File to the Currently Open Document`（切回开题/综述时执行 `Typst: Unpin the main file`）。

## 开题两级评审与专硕提交要求

适用空天科学与技术学院 2025 级全日制硕士（含文献综述），依据[学院两级评审通知](proposal/official/00空天科学与技术学院关于2025级硕士研究生开题环节实行两级评审制的通知.pdf)与[专硕开题模板](proposal/official/【专硕】北京理工大学专业学位硕士论文开题报告模板.docx)：

| 截止时间 | 环节 | 核心要求 |
| --- | --- | --- |
| 2026-12-18（周五）17:00 前 | 导师组织初评 | 完成初评，将[初评小组备案表](<proposal/official/附件1 初评小组备案表.docx>)发至 `tianxue@bit.edu.cn` 并备注末位学生（学硕、专硕分开排序）。 |
| 2027-01-15 前 | 学科复审 | 学科责任教授按一级学科复审各组初评通过末位，报送首次开题不合格名单。 |
| 2027-04-16 前 | 二次开题 | 首次未通过者按意见整改至少 2 个月后由学院统一评审。 |

- **考核小组与学籍**：注册/暂缓注册可申请开题（暂缓注册须补齐注册后方认可结果）。初评每组 ≤ 10 人且须先备案；专硕考核组须含 5 名副高及以上职称专家（至少 1 名校企专家，导师不任组长）。
- **文献综述与材料**：选题前阅读 ≥ 30 篇国内外文献，综述 ≥ 3000 中文字或英文词；开题通过后纸质版交导师留存，并在[研究生系统](https://gms.bit.edu.cn)上传含导师评阅意见与签字的完整电子版，以及报告/评审表签字扫描件（流程见[学生操作指南](<proposal/official/附件4 培养环节申请审核流程及操作指南【学生版】.docx>)与[专硕评审表](proposal/official/【专硕】硕士专业学位研究生论文开题报告评审表.docx)）。
- **开题排版**采用 A4 左侧装订，正文为宋体 / Times New Roman 小四号（12 pt），固定 22 pt 行距、段后 0.5 行。材料仅填非涉密内容。
- **综述排版**采用独立封面和“文献综述报告要求与打印格式说明”页。正文按官方说明采用宋体 / Times New Roman 小四号（12 pt）、固定 26 pt 行距，页眉 2.5 cm、页脚 1.5 cm、左边距 3 cm、右边距 2.4 cm，正文从物理第 3 页起显示右排页码；段落首行缩进、四级黑体标题、图表及五号参考文献样式对齐北理工学位论文规范。说明页照录原文，实际页眉使用原件专硕文案；官方模板未设独立摘要栏，关键词写入 PDF 元数据。[专硕文献综述 Word 模板](proposal/official/硕士专业学位研究生文献综述.docx)
- **综述提交**请填写封面的学科、研究方向、姓名、导师和实际提交日期。文稿末尾启用了可选的指导教师评阅意见与签署区，供导师填写意见、签字和日期。
- **参考文献**沿用北理工国标样式 `beijing-institute-of-technology.csl`，包含 `[J]`、`[C]`、`[D]` 等类型标识。

## 目录速览

- `proposal/typst/report.typ`、`literature/review.typ`、`literature/notes.md`：开题与文献梳理工作文件
- `references.bib`、`figures/`：全阶段共享文献库与矢量插图目录
- `templates/`：自建零外部依赖 Typst 模板（`common.typ`、`lib.typ`、`proposal.typ`、`review.typ`、`thesis.typ`、`thesis-statements.typ`、`assets/`）
- `thesis/`：2026 新规范硕士论文写作骨架（冻结备查）
- `proposal/official/`、`proposal/latex/`：学院官方通知/模板原件，及已封存 LaTeX 旧骨架

## 选题与开题总览

- **拟定题目**：待定
- **研究方向**：待定
- **核心研究问题**：1. 待补充
- **主要创新点（拟定）**：1. 待补充

## 当前待办

- [x] 收集学院通知与专硕模板，对齐开题/综述/大论文 Typst 模板并初始化 Git
- [ ] 梳理 ≥ 30 篇核心文献并充实 `literature/notes.md` 与 `references.bib`
- [ ] 确定研究问题、技术路线与实验验证方案
- [ ] 撰写文献综述（≥ 3000 字）与开题报告初稿，提交导师审阅
- [ ] 准备开题答辩 PPT（放于 `proposal/` 下）

## 导师意见记录

- YYYY-MM-DD：待记录
