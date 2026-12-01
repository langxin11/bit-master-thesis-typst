// 专业学位硕士开题报告必备附件。选题前至少阅读 30 篇本方向的国内外文献。
// 综述正文至少 3000 中文字或 3000 英文词，覆盖国内外研究历史、现状和发展趋势。
// 填表说明第 5 项列明参考文献著录规则。提交前以真实引文替换 references.bib 中的示例。
// 在项目根目录编译：typst compile --root . literature/review.typ

#import "/templates/lib.typ": literature-review, neat-table
#import "/meta.typ"

#show: literature-review.with(
  title: meta.title, // 可在此覆写为独立的综述题目。
  author: meta.author,
  student-id: meta.student-id,
  school: meta.school,
  supervisor: meta.supervisor,
  discipline: meta.discipline, // 默认为 none，封面留空。
  research-direction: meta.research-direction, // 默认为 none，封面留空。
  // date: [YYYY年MM月DD日], // 填写实际提交日期。
  keywords: ("关键词一", "关键词二", "关键词三"),
  bib: bibliography("/references.bib"),
  show-advisor-review: true,
  advisor-opinion: none, // 由导师填写评阅意见。none 留出手写空间。
  advisor-signature: [], // 留空供导师签字。
  // advisor-date: [YYYY年MM月DD日], // 留空供导师填写实际签字日期。
)

= 引言

交代研究范围、所处领域的演进脉络及综述切入点@Jiang2005Size。

= 国内外研究现状

== 研究方向一

梳理国内外代表性工作的历史、核心方法及实验表现@Takahashi1996Structure。

== 研究方向二

在此对比不同技术路线的优缺点与适用边界。

= 发展趋势、研究不足与课题切入点

结合代表性工作讨论国内外发展趋势，总结尚未解决的核心瓶颈，给出本课题的研究目标与切入点。
