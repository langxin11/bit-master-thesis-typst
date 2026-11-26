// 专业学位硕士开题报告正文。在根目录运行 typst compile --root . proposal/typst/report.typ。
#import "/templates/lib.typ": proposal, three-line-table

#proposal(
  title: "硕士学位论文开题报告题目（待定）",
  student-id: "3120XXXXXX",
  author: "姓名",
  supervisor: "导师姓名",
  category: "专业学位类别",
  field: "专业领域",
  school: "空天科学与技术学院",
  // date: [2026年12月18日], // 填写实际报告日期。
  rationale: [
    从实践背景、工程需求与研究意义引出选题。梳理国内外代表性工作及发展趋势，归纳现有方法的不足@Jiang2005Size @Takahashi1996Structure。
  ],
  research-content: [
    说明课题总体思路、拟开展的主要研究内容及各部分之间的关系。
  ],
  approach: [
    说明研究方法、技术路线、仿真和实验方案、评价指标及可行性。插图统一放入 /figures/。
  ],
  schedule: [
    #figure(
      three-line-table(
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
    列出预期的理论、方法、技术或系统成果，以及拟完成的论文等。
  ],
  innovations: [
    结合现有工作的局限，逐项说明本课题拟提出的创新。
  ],
  foundation: (
    prior-work: [补充与课题有关的前期研究与已取得成果。],
    conditions: [列出已具备条件、尚缺条件及解决途径。],
    funding: [填写经费预算及落实情况。],
  ),
  bib: bibliography("/references.bib"),
)
