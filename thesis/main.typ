// 在项目根目录编译：typst compile --root . thesis/main.typ
// 定稿：typst compile --root . --input draft=false thesis/main.typ thesis/final.pdf
// 盲审：typst compile --root . --input blind=true --input draft=false thesis/main.typ thesis/blind.pdf
// 对照研函〔2026〕024 号《北京理工大学研究生学位论文撰写规范》
// 及 BIThesis v3.8.12（2026-05-28）研究生模板：
// https://github.com/BITNP/BIThesis/blob/v3.8.12/templates/graduate-thesis/main.tex
// 日常写作建议 draft=true；纸质双面定稿可开启 twoside，盲审自动使用单面。
// 电子版通常保持 twoside=false；twoside=true 为主要部分补齐奇数页起始。
// blind=true 自动隐藏身份信息和致谢正文；提交前用 draft=false 隐藏待补提示。
#import "/templates/lib.typ": *
#import "/meta.typ"

#let blind-mode = sys.inputs.at("blind", default: "false") == "true"
#let draft-mode = sys.inputs.at("draft", default: "true") == "true"

#show: thesis.with(
  title: meta.title,
  title-en: meta.title-en,
  classification: meta.classification,
  udc: meta.udc,
  university-code: meta.university-code,
  author: meta.author,
  author-en: meta.author-en,
  student-id: meta.student-id,
  // 可选项以 none 省略；空字符串保留空下划线。长值可写 "第一行\n第二行"
  // 或 [第一行 #linebreak() 第二行]，中英文分别填写，不自动翻译。
  school: meta.school,
  school-en: meta.school-en,
  supervisor: meta.supervisor,
  supervisor-en: meta.supervisor-en,
  institute: meta.institute,
  institute-en: meta.institute-en,
  industrial-mentor: meta.industrial-mentor,
  industrial-mentor-en: meta.industrial-mentor-en,
  chairman: meta.chairman,
  chairman-en: meta.chairman-en,
  degree-type: meta.degree-type,
  degree: meta.degree,
  degree-en: meta.degree-en,
  major: meta.major,
  major-en: meta.major-en,
  // 学术型在 /meta.typ 中设置 degree-type: "academic"，并填写对应学位与一级学科。
  submission-date: meta.submission-date,
  submission-date-en: meta.submission-date-en,
  // 封面日期可填提交日期、答辩日期或终版提交日期，以下采用提交日期。
  cover-date: meta.cover-date,
  abstract: include "abstract.typ",
  abstract-en: include "abstract-en.typ",
  // 硕士选 3～6 个单词或专业术语，且中英文须逐项对应，不与专业名称一致或相近。
  keywords: ("关键词一", "关键词二", "关键词三"),
  keywords-en: ("Keyword One", "Keyword Two", "Keyword Three"),
  acknowledgements: include "acknowledgements.typ",
  engineering-special-plan: false, // 学生类型：工程硕博士专项
  cross-research: false, // 学生类型：交叉研究方向，一般不勾选
  international-student-ugp: false, // 学生类型：政府项目留学生
  show-special-type: true, // 默认显示学生类型方框，false 可整框隐藏
  classified-level: none, // 必要时填写密级与保密期限，一般无需设置
  vertical-title: auto, // 书脊用题目，必要时自定义竖排题目
  show-spine: false, // 是否生成书脊页
  twoside: false, // 电子稿保持 false；纸质双面打印可开启
  show-lof: false, // 插图清单
  show-lot: false, // 附表清单
  toc-abstract: false, // 中文摘要是否入目次
  toc-abstract-en: false, // 英文摘要是否入目次
  toc-symbols: false, // 主要符号对照表是否入目次
  show-originality: true, // 两页声明；插入签名版时可关闭
  show-ack-title-in-blind: true, // 盲审仅留致谢标题，false 则整页隐藏
  header-text: "北京理工大学硕士学位论文", // none 或 "" 同时隐藏文字和横线
  blind: blind-mode,
  draft: draft-mode,
  symbols: (
    ([BIT], [北京理工大学的英文缩写]),
    ([Typst], [新一代现代学术排版系统]),
    ($e^(pi i) + 1 = 0$, [集自然界五大常数于一体的欧拉恒等式]),
  ),
)

#include "chapters/01-intro.typ"
#include "chapters/02-methodology.typ"
#include "chapters/03-experiments.typ"
#include "chapters/04-conclusion.typ"

#thesis-bibliography(bibliography("/references.bib"))

#include "backmatter/appendix.typ"
#include "backmatter/publications.typ"
