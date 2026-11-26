// 北京理工大学专业学位硕士学位论文开题报告模板

#import "common.typ": (
  apply-academic-style, apply-fixed-line-style, bit-wordmark-bytes, fonts,
  proposal-csl-bytes, zihao,
)

// Word 的 w:pgMar，以 1/20 pt 为单位。装订线为 0。
#let margins = (top: 56.7pt, bottom: 35.45pt, left: 63.8pt, right: 56.7pt)
#let form-rule = 0.5pt + black
#let guidance-blue = rgb("#0070c0")

#let cover(
  title,
  student-id,
  author,
  supervisor,
  category,
  field,
  school,
  date,
) = {
  set par(first-line-indent: 0pt, justify: false, spacing: 0pt)
  set text(
    font: fonts.songti,
    size: zihao.sanhao,
    top-edge: 0.86em,
    bottom-edge: -0.14em,
  )
  set block(spacing: 0pt)

  // 按 Word 封面版心定位，坐标自纸张上缘起算。
  let at(y, body) = place(center + top, dy: y - margins.top, body)
  let label(body) = text(font: "SimHei", body)
  let pair(a, b) = label[#a#h(32pt)#b]
  let hint(body) = text(fill: guidance-blue, weight: "bold", body)

  block(width: 100%, height: 735pt, breakable: false)[
    #at(119.5pt, image(
      bit-wordmark-bytes,
      width: 200.2pt,
      height: 42.4pt,
      fit: "stretch",
    ))

    #at(
      194.3pt,
      text(
        size: zihao.xiaochu,
        weight: "bold",
        stroke: 0.6pt,
        tracking: 10pt,
      )[专业学位硕士],
    )
    #at(257.1pt, text(size: zihao.xiaochu, weight: "bold", stroke: 0.6pt)[
      #text(tracking: 10pt)[学位论文]#h(10pt)#text(tracking: 8pt)[开题报告]
    ])

    #at(362.2pt, grid(
      columns: (92.15pt, 262.2pt),
      align: center + top,
      pad(top: 10.5pt, label[选题名称]),
      block(width: 100%, height: 61pt)[
        #place(left + top, table(
          columns: (262.2pt,),
          rows: (30.5pt, 30.5pt),
          inset: 0pt,
          stroke: none,
          table.cell(stroke: (bottom: form-rule), []),
          table.cell(stroke: (bottom: form-rule), []),
        ))
        #v(10.5pt)
        #set par(leading: 14.5pt)
        #if title == none { hint[(宋体，三号)] } else { title }
      ],
    ))

    #at(506pt, table(
      columns: (92.15pt, 233.85pt),
      rows: 30.5pt,
      align: center + horizon,
      inset: (x: 5.4pt, top: 11.7pt),
      stroke: none,
      ..(
        (
          pair("学", "号"),
          if student-id == none { hint[(宋体，三号，30磅)] } else {
            student-id
          },
        ),
        (pair("姓", "名"), author),
        (pair("导", "师"), supervisor),
        (pair("类", "别"), category),
        (pair("领", "域"), field),
        (label[培养单位], school),
      )
        .map(((key, value)) => (
          key,
          table.cell(stroke: (bottom: form-rule), value),
        ))
        .flatten(),
    ))

    #at(758.8pt, label(date))
  ]
}

#let instructions() = {
  set par(first-line-indent: (amount: 2em, all: true), justify: true)
  set text(font: "FangSong", size: zihao.sihao)
  show: apply-fixed-line-style.with(baseline: 28pt, paragraph-after: 6pt)

  v(38.1pt, weak: false)
  block(width: 100%, above: 0pt, below: 0pt)[
    #set par(first-line-indent: 0pt)
    #align(center, text(
      font: fonts.songti,
      size: zihao.erhao,
      weight: "bold",
      stroke: 0.45pt,
      tracking: 18pt,
    )[填表说明])
  ]
  v(40.5pt, weak: false)

  [1．只有学籍状态为注册或暂缓注册的研究生才允许开题。但学籍状态为暂缓注册的研究生只有在完成注册手续之后，开题报告及其评审结果才能被认可。

    2．开题报告为A4大小，于左侧装订成册。硕士研究生应逐项认真填写，各栏空格不够时请自行加页。

    3．开题报告经指导教师审阅通过后，由硕士研究生公开宣读，并接受专家组质疑、评议。考核小组由5名副高级职称及以上专家（至少包含名1名校企专家）导师可为考核小组成员，但不得担任考核小组组长。评审合格后，将开题报告电子版及审批表上传研究生管理系统。

    4．硕士研究生应在选题前阅读至少30篇本研究领域及方向的国内外文献，了解、学习本领域的前沿和研究进展，并写出不少于3000字（中文）/词（英文）的文献综述报告。文献综述报告应反映国际和国内本领域的研究历史、现状和发展趋势。文献综述报告是开题报告的必要附件，开题报告通过后，由研究生装订后交指导教师留存备查，同时把含签字和评阅意见的完整文献综述电子版上传研究生管理系统。

    5．“参考文献”著录按照GB/T 7713.2—2022文参考文献著录规则执行。书写顺序为：序号·作者·论文名或著作名·杂志或会议名·卷号、期号或会议地点·出版社·页号·年。

    6\. 本件只接受非涉密内容]
}

// 填写提示沿用 Word 原文。正文实际用 Times New Roman。
#let format-note = [(中文宋体/英文Timies New Roman,小四、行间距22磅、段后0.5行)]

#let frame(title, minimum, body, first: false) = {
  block(
    above: 16.2pt,
    below: if first { 24.8pt } else { 10.5pt },
    inset: (top: 7.8pt),
    sticky: true,
  )[
    #let (number, name) = title.split(" ")
    #let heading = [#number#h(9pt)#name]
    #text(size: zihao.xiaoer, weight: "bold", stroke: 0.4pt, heading)
  ]
  // 零宽内容为创作区提供 Word 的最小行高。文字所在的自动行可随正文增长及跨页。
  let top-inset = if first { 11.8pt } else { 7pt }
  pad(left: -5.4pt, table(
    columns: (1fr,),
    inset: (x: 5.4pt, top: top-inset, bottom: 5pt),
    stroke: form-rule,
    table.cell(
      breakable: true,
      grid(
        columns: (1fr, 0pt),
        grid.cell(breakable: true, body),
        grid.cell(breakable: true, block(
          height: minimum - top-inset - 5pt,
          [],
        )),
      ),
    ),
  ))
}

#let prompted(prompt, body, blue: false) = {
  block(above: 0pt, below: if blue { 16pt } else { 12pt })[
    #set par(leading: if blue { 10pt } else { 9pt })
    #if blue {
      text(fill: guidance-blue, weight: "bold", stroke: 0.2pt, prompt)
    } else { prompt }
  ]
  block(above: 0pt, below: 21pt)[
    #text(fill: guidance-blue, weight: "bold", stroke: 0.2pt, format-note)
  ]
  body
}

#let foundation-entry(prompt, body, space-after: 0pt) = [
  #prompt

  #if body == none {
    if space-after > 0pt { block(height: space-after, spacing: 0pt, []) }
  } else { body }
]

#let proposal(
  title: none,
  student-id: none,
  author: none,
  supervisor: none,
  category: none,
  field: none,
  school: none,
  date: [年#h(32pt)月#h(32pt)日],
  rationale: [],
  research-content: [],
  approach: [],
  schedule: [],
  expected-results: [],
  innovations: [],
  foundation: (:),
  bib: none,
) = {
  set document(
    title: if title == none { "专业学位硕士学位论文开题报告" } else { title },
    author: if author == none { () } else { author },
  )

  // Word 的默认页脚为空，偶数页的 PAGE 域随未启用的奇偶页设置而隐藏。
  set page(
    paper: "a4",
    margin: margins,
    header: none,
    footer: none,
    numbering: none,
  )

  cover(title, student-id, author, supervisor, category, field, school, date)
  pagebreak()
  instructions()
  pagebreak()

  {
    show: apply-academic-style.with(bibliography-style: proposal-csl-bytes)
    show: apply-fixed-line-style
    set par(first-line-indent: 0pt)

    frame(
      "一 选题依据",
      665.75pt,
      prompted(
        [简述该选题的实践背景与研究意义、国内外研究概况和发展趋势。],
        rationale,
      ),
      first: true,
    )

    frame("二 研究内容", 331.6pt, prompted(
      [论证提出课题研究的总体思路，拟开展的主要研究内容及内涵，说明各部分研究内容之间的相关关系。],
      research-content,
    ))

    frame("三 研究方案", 321pt, prompted(
      [拟采用的研究方法、技术路线、实验方案及可行性分析。],
      approach,
    ))

    frame("四 研究工作进度安排", 239.45pt, prompted(
      [理论研究：应包括文献调研，理论推导，数值计算，理论分析，撰写论文等；实验研究和工程技术研究：应包括文献调研，理论分析，实验设计，仪器设备的研制和调试，实验操作，实验数据的分析处理，撰写论文等。],
      schedule,
    ))

    frame("五 预期研究成果", 179.1pt, prompted(
      [详细说明预期研究取得的成果，包括但不限于新理论、新方法、新技术以及新装置、新方案等,以及预期发表的论文、申请的专利、参加的学术会议等。],
      expected-results,
    ))

    frame("六 本课题创新之处", 169.6pt, prompted(
      [论证说明研究内容、拟采用的研究方法、技术路线或预期成果中有哪些创新之处。],
      innovations,
      blue: true,
    ))

    frame("七 研究基础", 693.05pt)[
      #foundation-entry(
        [1.与本项目有关的研究工作积累和已取得的研究工作成绩。],
        foundation.at("prior-work", default: none),
        space-after: 210pt,
      )

      #foundation-entry(
        [2.已具备的实验条件，尚缺少的实验条件和解决的途径（包括利用国家重点实验室和部门开放实验室的计划与落实情况）。],
        foundation.at("conditions", default: none),
        space-after: 190pt,
      )

      #foundation-entry([3. 研究经费预算计划和落实情况。], foundation.at(
        "funding",
        default: none,
      ))
    ]

    if bib != none {
      pagebreak(weak: true)
      bib
    }
  }
}
