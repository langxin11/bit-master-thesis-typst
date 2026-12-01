// 专业学位硕士开题报告正文。在根目录运行 typst compile --root . proposal/report.typ。
#import "/templates/lib.typ": body-par, neat-table, proposal, subhead, subsub
#import "/meta.typ"

#proposal(
  title: meta.title,
  student-id: meta.student-id,
  author: meta.author,
  supervisor: meta.supervisor,
  category: meta.category,
  field: meta.field,
  school: meta.school,
  // date: [YYYY年MM月DD日], // 填写实际报告日期。
  rationale: [
    #subhead[1. 实践背景与研究意义]
    #body-par[从实践背景、工程需求与研究意义引出选题。]

    #subhead[2. 国内外研究概况与发展趋势]
    #body-par[梳理国内外代表性工作及发展趋势，归纳现有方法的不足@Jiang2005Size @Takahashi1996Structure。]
  ],
  research-content: [
    #body-par[说明课题总体思路、拟开展的主要研究内容及各部分之间的关系。]
  ],
  approach: [
    #subhead[1. 研究方法]
    #subsub[1.1 技术路线与验证方案]
    #body-par[说明研究方法、技术路线、仿真和实验方案、评价指标及可行性。插图统一放入 /figures/。]
  ],
  schedule: [
    #figure(
      neat-table(
        columns: (3.2cm, 1fr),
        align: (center, left),
        table.header([*时间阶段*], [*主要工作内容*]),
        [前期准备],
        [文献调研、方案论证与开题报告撰写],
        [中期阶段],
        [核心方法实现、仿真与实验验证],
        [后期总结],
        [实验完善、论文撰写、盲审修改与答辩],
      ),
      caption: [硕士学位论文研究进度安排],
    )
  ],
  expected-results: [
    #body-par[列出预期的理论、方法、技术或系统成果，以及拟完成的论文等。]
  ],
  innovations: [
    #body-par[结合现有工作的局限，逐项说明本课题拟提出的创新。]
  ],
  foundation: (
    prior-work: body-par[补充与课题有关的前期研究与已取得成果。],
    conditions: body-par[列出已具备条件、尚缺条件及解决途径。],
    funding: body-par[填写经费预算及落实情况。],
  ),
  bib: bibliography("/references.bib"),
)
