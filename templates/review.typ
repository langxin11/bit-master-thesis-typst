// 北京理工大学专业学位硕士开题附件：文献综述。
// 官方开题模板要求综述保留导师评阅意见和签字，评阅栏版式在此定义。

#import "common.typ": (
  apply-academic-style, apply-fixed-line-style, fonts, proposal-csl-bytes,
  zihao,
)

#let advisor-review(opinion, signature, signed-on) = {
  block(above: 18pt, below: 6pt, sticky: true)[
    #set par(first-line-indent: 0pt)
    #text(
      font: fonts.heiti,
      size: zihao.sihao,
      weight: "bold",
    )[导师评阅意见与签字栏]
  ]
  block(width: 100%, breakable: true, stroke: 0.5pt, inset: 10pt)[
    #set par(first-line-indent: 0pt)
    #block(below: 6pt, sticky: true)[*导师评阅意见*]
    #if opinion == none {
      block(height: 80pt, breakable: false, spacing: 0pt, [])
    } else {
      apply-fixed-line-style(opinion)
    }
    #block(width: 100%, above: 12pt, breakable: false)[
      #align(right)[
        导师签字：#box(
          width: 75pt,
          stroke: (bottom: 0.5pt),
          inset: (bottom: 2pt),
          align(center, signature),
        )
        #h(12pt)
        日期：#signed-on
      ]
    ]
  ]
}

#let literature-review(
  title: "研究方向文献综述",
  author: "姓名",
  student-id: none,
  school: none,
  supervisor: "导师姓名",
  date: datetime.today().display("[year]年[month]月[day]日"),
  header-text: "北京理工大学专业学位硕士学位论文文献综述",
  abstract: none,
  keywords: (),
  bib: none,
  advisor-opinion: none,
  advisor-signature: [],
  advisor-date: [#h(20pt)年#h(14pt)月#h(14pt)日],
  body,
) = {
  set document(title: title, author: author)

  set page(
    paper: "a4",
    margin: (top: 2.5cm, bottom: 2.5cm, left: 2.8cm, right: 2.6cm),
    header: align(
      right,
      box(
        width: 100%,
        inset: (bottom: 4pt),
        stroke: (bottom: 0.5pt + luma(140)),
        align(right, text(size: zihao.xiaowu, fill: luma(80))[#header-text]),
      ),
    ),
    numbering: "1",
  )

  show: apply-academic-style.with(bibliography-style: proposal-csl-bytes)

  // ==================== 标题与元信息区 ====================
  {
    set par(first-line-indent: 0pt)
    align(center)[
      #text(font: fonts.heiti, size: zihao.xiaoer, weight: "bold")[#title]
      #v(0.5em)
      #set text(size: zihao.wuhao, fill: luma(70))
      #let meta = (
        if school != none { [学院：#school] },
        if student-id != none { [学号：#student-id] },
        [作者：#author],
        [指导教师：#supervisor],
        [日期：#date],
      ).filter(it => it != none)
      #meta.map(box).join([ #h(1em) ])
    ]
  }

  // 可选摘要与关键词
  if abstract != none {
    v(0.8em)
    block(
      width: 100%,
      inset: (x: 1em, y: 0.6em),
      stroke: 0.5pt + luma(180),
      radius: 2pt,
    )[
      #set text(size: zihao.wuhao)
      #set par(first-line-indent: 0pt, leading: 0.85em)
      *摘　要：*#abstract
      #if keywords.len() > 0 [
        #linebreak()
        *关键词：*#keywords.join("；")
      ]
    ]
  }

  v(0.8em)

  apply-fixed-line-style(body)

  if bib != none {
    v(1.2em)
    bib
  }

  advisor-review(advisor-opinion, advisor-signature, advisor-date)
}
