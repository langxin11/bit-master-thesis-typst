// 北京理工大学《硕士专业学位研究生文献综述》。
#import "common.typ": (
  apply-bilingual-bibliography, apply-fixed-line-style, bit-csl-bytes,
  bit-wordmark-bytes, fonts, zihao,
)
#import "review-notes.typ": (
  resolve-review-check, resolve-review-mode, review-finalize-check,
  review-foreground, review-sidebar-width,
)

// Word 的页面尺寸与页边距，单位为 1/20 pt。两节均为单栏，左侧装订线为零。
#let paper-size = (width: 595.35pt, height: 842pt)
#let front-margins = (
  top: 70.9pt,
  bottom: 42.55pt,
  left: 85.05pt,
  right: 68.05pt,
)
// 说明页第 6 条：页眉 2.5cm（70.9pt）、页脚 1.5cm（42.55pt）、左 3cm、右 2.4cm。
// Typst 不会像 Word 固定 26pt 行距那样在页首第一行上方保留行框上余白，
// 因此在保持页眉顶边 2.5cm 与页脚底边 1.5cm 不变的前提下，为正文与页眉/页脚留出合理间距。
#let header-top = 70.9pt
#let header-rule-inset = 3pt
#let header-height = zihao.xiaosan + header-rule-inset + 0.75pt
#let header-gap = 18pt
#let footer-height = zihao.xiaowu
#let footer-gap = 10pt
#let body-margins = (
  top: header-top + header-height + header-gap,
  bottom: front-margins.bottom + footer-height + footer-gap,
  left: front-margins.left,
  right: front-margins.right,
)
#let form-rule = 0.5pt + black
#let format-hint(body) = text(
  fill: rgb("#0070c0"),
  weight: "bold",
  stroke: 0.2pt,
  body,
)
#let front-page(body, show-review: false) = page(
  ..if show-review {
    (
      width: paper-size.width + review-sidebar-width,
      height: paper-size.height,
      margin: (
        ..front-margins,
        right: front-margins.right + review-sidebar-width,
      ),
      foreground: review-foreground(
        base-width: paper-size.width,
        sidebar-width: review-sidebar-width,
        body-left-edge: front-margins.left,
        body-right-edge: paper-size.width - front-margins.right,
        top-margin: front-margins.top,
        bottom-margin: front-margins.bottom,
      ),
    )
  } else {
    (..paper-size, margin: front-margins)
  },
  binding: left,
  header: none,
  footer: none,
  numbering: none,
  body,
)

#let review-cover(title, details, date, show-format-hints) = {
  set text(
    font: "SimSun",
    size: zihao.sanhao,
    top-edge: 0.8em,
    bottom-edge: -0.2em,
  )
  set par(first-line-indent: 0pt, justify: false, spacing: 0pt)
  set block(spacing: 0pt)

  // 按 Word 段落和表格的行框估算封面纵坐标，自纸张上缘起算。
  let at(y, body) = place(center + top, dy: y - front-margins.top, body)
  let label(body) = text(font: "SimHei", body)
  let pair(a, b) = label[#a#h(32pt)#b]

  let (
    student-id,
    author,
    supervisor,
    category,
    field,
    school,
  ) = details
  let rows = (
    (
      pair("学", "号"),
      if student-id != none { student-id } else if show-format-hints {
        format-hint[(宋体，三号，30磅)]
      },
    ),
    (pair("姓", "名"), author),
    (pair("导", "师"), supervisor),
    (pair("类", "别"), category),
    (pair("领", "域"), field),
    (label[培养单位], school),
  )

  at(134pt, image(
    bit-wordmark-bytes,
    width: 178.2pt,
    height: 37.5pt,
    fit: "stretch",
  ))
  at(214pt, text(
    size: zihao.xiaochu,
    weight: "bold",
    stroke: 0.6pt,
  )[专业学位硕士])
  // Word 的 fitText 将副标题的六个字分布在 288.4 pt 内。
  at(270.8pt, text(
    size: zihao.xiaochu,
    weight: "bold",
    stroke: 0.6pt,
    tracking: (288.4pt - 6 * zihao.xiaochu) / 5,
  )[文献综述报告])

  at(376pt, grid(
    columns: (92.15pt, 262.2pt),
    align: center + top,
    pad(top: 6.25pt, text(
      size: zihao.xiaoer,
      weight: "bold",
      stroke: 0.35pt,
    )[报告题目]),
    block(width: 100%, height: 61pt)[
      #place(left + top, table(
        columns: (262.2pt,),
        rows: 30.5pt,
        inset: 0pt,
        stroke: none,
        table.hline(y: 1, stroke: form-rule),
        table.hline(y: 2, stroke: form-rule),
        [], [],
      ))
      #pad(x: 5.4pt, top: 7.25pt)[
        #set par(leading: 14.5pt)
        #if title != none { title } else if show-format-hints {
          format-hint[(宋体，三号)]
        }
      ]
    ],
  ))

  at(520pt, table(
    columns: (92.15pt, 233.85pt),
    rows: 30.5pt,
    align: center + horizon,
    inset: (x: 5.4pt, y: 0pt),
    stroke: none,
    ..rows
      .map(((key, value)) => (
        key,
        table.cell(stroke: (bottom: form-rule), value),
      ))
      .flatten(),
  ))
  at(772.8pt, label(date))
}

#let review-instructions() = {
  set text(font: "FangSong", size: zihao.xiaosan, lang: "zh")
  set par(first-line-indent: 0pt, justify: true)
  show: apply-fixed-line-style.with(baseline: 26pt, paragraph-after: 0pt)

  v(23.5pt)
  align(center, text(
    font: "SimSun",
    size: zihao.xiaoer,
    weight: "bold",
    stroke: 0.35pt,
  )[文献综述报告要求与打印格式说明])
  v(37.5pt)

  // 单级 1.–6. 编号。Word 净缩进 601 twip，正文从 960 twip 制表位开始。
  let instructions = (
    [文献综述报告应符合专业学位硕士研究生所在专业领域培养方案的要求。],
    [文献综述报告的内容不再在开题报告中重复，需单独在必修环节中上传。],
    [文献综述报告必须对相关领域已取得之成果进行归纳总结，结合学位论文选题对相关领域未来的发展和研究提出自己的观点，字数不少于3000字（中文）/词（英文），所列参考文献不少于30篇。],
    [打印用纸：A4；装订后，经指导教师签署评阅意见后交由指导教师留存备查，同时把签署意见后完整的文献综述报告电子版上传研究生管理系统备查。],
    [页眉为“北京理工大学专业学位硕士文献综述报告”； 加黑宋体，小三号，居中。页码居右排版；],
    [页面设计：页眉2.5cm，页脚1.5cm，左边距3cm，右边距2.4cm，正文用宋体，小四号，行间距26磅。],
  )

  for (index, instruction) in instructions.enumerate() {
    block(width: 100%, spacing: 0pt)[
      #pad(left: 30.05pt, grid(
        columns: (17.95pt, 1fr),
        [#(index + 1).], instruction,
      ))
    ]
    // 前三项为连续的 1.5 倍行距，后三项的段后另加 0.5 行。
    v(if index < 3 { 11pt } else { 24pt })
  }
}

#let review-header() = {
  set text(
    font: "SimSun",
    size: zihao.xiaosan,
    top-edge: 0.8em,
    bottom-edge: -0.2em,
  )
  set par(first-line-indent: 0pt, spacing: 0pt)
  // 页眉顶边从 70.9 pt（2.5cm）起，底线间距 3 pt、线宽 0.75 pt。
  block(
    width: 100%,
    inset: (bottom: header-rule-inset),
    stroke: (bottom: 0.75pt),
    align(center, text(
      weight: "bold",
      stroke: 0.3pt,
    )[北京理工大学专业学位硕士文献综述报告]),
  )
}

#let review-body(body) = {
  // 正文严格保留官方说明要求：宋体 / Times New Roman、小四号（12pt）、固定行距 26 磅；
  // 段落缩进、对齐、各级标题、图表及参考文献样式对齐北理工学位论文规范（templates/thesis.typ）。
  set text(font: fonts.songti, size: zihao.xiaosi, lang: "zh", region: "cn")
  set par(first-line-indent: (amount: 2em, all: true), justify: true)
  show: apply-fixed-line-style.with(baseline: 26pt, paragraph-after: 0pt)

  set enum(indent: 2em, body-indent: 0.5em)
  set list(indent: 2em, body-indent: 0.5em)
  show enum: set par(first-line-indent: 0pt)
  show list: set par(first-line-indent: 0pt)

  set heading(numbering: "1.1")
  show heading.where(level: 1): set block(above: 26pt, below: 24.5pt)
  show heading.where(level: 2): set block(above: 26pt, below: 18pt)
  show heading.where(level: 3): set block(above: 17pt, below: 17pt)
  show heading.where(level: 4): set block(above: 14pt, below: 14pt)
  show heading: it => {
    block(width: 100%, sticky: true)[
      #set text(
        font: fonts.heiti,
        size: if it.level == 1 { zihao.sanhao } else if it.level == 2 {
          zihao.sihao
        } else { zihao.xiaosi },
        weight: if it.level == 4 { "regular" } else { "bold" },
      )
      #set par(first-line-indent: 0pt, justify: false, leading: 6pt)
      #set align(if it.level == 1 and it.numbering == none { center } else {
        left
      })
      #if it.numbering != none {
        context counter(heading).display(it.numbering)
        h(if it.level == 1 { 9pt } else if it.level == 2 { 8pt } else { 7pt })
      }#it.body
    ]
  }

  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: table): set figure.caption(position: top)
  show figure: set par(first-line-indent: 0pt)
  show figure.caption: it => {
    set text(font: fonts.songti, size: zihao.wuhao)
    set par(first-line-indent: 0pt, leading: 3pt, spacing: 0pt)
    align(center)[#it.supplement #context it.counter.display(it.numbering)#h(
        1em,
      )#it.body]
  }
  show table: set text(size: zihao.wuhao)
  show table: set par(leading: 3pt, spacing: 0pt, first-line-indent: 0pt)
  set math.equation(numbering: "(1)")
  show math.equation.where(block: true): set block(above: 10pt, below: 10pt)

  set bibliography(title: "参考文献", style: bit-csl-bytes)
  show: apply-bilingual-bibliography

  body
}

// 参考文献样式对齐学位论文：无编号一级标题居中、条目五号字紧凑行距。
#let review-bibliography(bib) = {
  pagebreak(weak: true)
  {
    show heading.where(level: 1): set block(above: 18pt, below: 20pt)
    heading(level: 1, numbering: none)[参考文献]
  }
  set text(size: zihao.wuhao)
  set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 3pt, justify: true)
  set bibliography(title: none, style: bit-csl-bytes)
  show: apply-bilingual-bibliography
  bib
}

// 说明页要求导师签署。原件未预设表格，按需在文末提供纯文本签署区。
#let advisor-review(opinion, signature, signed-on) = {
  block(above: 24pt, below: 10pt, sticky: true)[
    #set par(first-line-indent: 0pt)
    #text(
      font: fonts.heiti,
      size: zihao.sihao,
      weight: "bold",
    )[指导教师评阅意见]
  ]

  if opinion != none { opinion }
  block(width: 100%, above: 6pt, breakable: false)[
    #set par(first-line-indent: 0pt)
    #if opinion == none { v(80pt) }
    #align(right)[
      指导教师签字：#box(
        width: 75pt,
        stroke: (bottom: form-rule),
        inset: (bottom: 2pt),
        align(center, signature),
      )
      #h(16pt)
      #signed-on
    ]
  ]
}

#let literature-review(
  title: none,
  author: "",
  student-id: none,
  supervisor: none,
  category: none,
  field: none,
  discipline: none, // 向后兼容旧参数名；未传 category 时回退使用。
  research-direction: none, // 向后兼容旧参数名；未传 field 时回退使用。
  school: none,
  date: [年#h(32pt)月#h(32pt)日#h(8pt)],
  abstract: none, // 官方模板未设独立摘要栏，保留此参数仅作向后兼容。
  keywords: (),
  show-cover: true,
  show-instructions: true,
  show-format-hints: false,
  review-mode: false,
  bib: none,
  show-advisor-review: false,
  advisor-opinion: none,
  advisor-signature: [],
  advisor-date: [#h(20pt)年#h(14pt)月#h(14pt)日],
  body,
) = {
  let show-review = resolve-review-mode(default: review-mode)
  let check-bg = if resolve-review-check() { review-finalize-check() } else {
    none
  }

  set document(title: title, author: author, keywords: keywords)

  let resolved-category = if category != none { category } else { discipline }
  let resolved-field = if field != none { field } else { research-direction }

  if show-cover {
    front-page(
      review-cover(
        title,
        (student-id, author, supervisor, resolved-category, resolved-field, school),
        date,
        show-format-hints,
      ),
      show-review: show-review,
    )
  }
  if show-instructions {
    front-page(review-instructions(), show-review: show-review)
  }

  // 正文页码沿用物理页序，按说明页右排。Word 缓存的正文页码为 3。
  // 审阅模式下沿用原纸宽（595.35pt × 842pt）向右外扩批注栏并同步增大右边距，保持版心恒定。
  set page(
    ..if show-review {
      (
        width: paper-size.width + review-sidebar-width,
        height: paper-size.height,
        margin: (
          ..body-margins,
          right: body-margins.right + review-sidebar-width,
        ),
        foreground: review-foreground(
          base-width: paper-size.width,
          sidebar-width: review-sidebar-width,
          body-left-edge: body-margins.left,
          body-right-edge: paper-size.width - body-margins.right,
          top-margin: body-margins.top,
          bottom-margin: body-margins.bottom,
        ),
      )
    } else {
      (..paper-size, margin: body-margins)
    },
    background: check-bg,
    binding: left,
    header-ascent: header-gap,
    header: review-header(),
    footer-descent: footer-gap,
    footer: align(right, text(
      font: "Times New Roman",
      size: footer-height,
      top-edge: 0.8em,
      bottom-edge: -0.2em,
      context counter(page).display("1"),
    )),
    numbering: none,
  )

  show: review-body
  if show-format-hints {
    par(first-line-indent: 0pt, format-hint(text(
      font: "FangSong",
      size: zihao.xiaosan,
    )[正文用宋体，小四号，行间距26磅]))
  }
  body

  if bib != none { review-bibliography(bib) }
  if show-advisor-review {
    advisor-review(advisor-opinion, advisor-signature, advisor-date)
  }
}
