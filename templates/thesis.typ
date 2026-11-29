// 北京理工大学研究生学位论文：研函〔2026〕024 号 / BIThesis v3.8.12。
// 仅使用 Typst 原生能力与 templates/ 内置资源。
#import "common.typ": (
  apply-bilingual-bibliography, apply-fixed-line-style, bit-csl-bytes,
  chinese-number, faux-bold, fonts,
)
#import "thesis-statements.typ": checked-box, thesis-statements

#let thesis-options = state("bit-thesis-options", (
  blind: false,
  draft: true,
  twoside: false,
  author: "",
  show-ack-title-in-blind: true,
))
#let appendix-mode = state("bit-thesis-appendix", false)
#let pub-counter = counter("bit-thesis-publications")
#let theorem-kinds = ("定理", "引理", "定义", "命题", "推论", "注")

#let mask(value) = if type(value) == str { "*" * value.clusters().len() } else {
  "***"
}
#let secret(content, masked: auto) = context {
  if thesis-options.get().blind {
    if masked == auto { mask(content) } else { masked }
  } else { content }
}
#let hide-in-blind(body) = context {
  if not thesis-options.get().blind { body }
}
#let draft-note(body) = context {
  let options = thesis-options.get()
  if options.draft and not options.blind {
    box(fill: rgb("fff1c2"), inset: 3pt, radius: 2pt, text(
      fill: rgb("8a4300"),
      size: 10.5pt,
    )[待补：#body])
  }
}
#let todo(body) = draft-note(body)

// pagebreak(to: "odd") 的中间空白页依然具有页眉；记录换页两端以隐藏之。
#let major-break() = {
  // context 使零尺寸结束标记留在换页前，且不把 heading 的定位锚点留在上一页。
  context [#metadata(none) <bit-major-end>]
  context {
    pagebreak(weak: true, to: if thesis-options.get().twoside { "odd" } else {
      none
    })
    [#metadata(none) <bit-major-start>]
  }
}
#let blank-page() = {
  let p = here().page()
  query(<bit-major-end>)
    .zip(query(<bit-major-start>))
    .any(((a, b)) => a.location().page() < p and p < b.location().page())
}
#let reset-objects() = {
  for kind in (image, table, "算法") + theorem-kinds {
    counter(figure.where(kind: kind)).update(0)
  }
  counter(math.equation).update(0)
}
#let chapter-at(loc) = {
  let n = counter(heading).at(loc).at(0)
  if appendix-mode.at(loc) { numbering("A", n) } else { str(n) }
}
#let object-number(n) = context { [#chapter-at(here()).#n] }
#let equation-number(n) = context { [(#chapter-at(here()).#n)] }
#let chapter-number(..nums) = {
  let ns = nums.pos()
  ns.map(str).join(".")
}
#let appendix-number(..nums) = {
  let ns = nums.pos()
  if ns.len() == 1 { [附录 #numbering("A", ns.first())] } else {
    ([#numbering("A", ns.first())], ..ns.slice(1).map(str)).join(".")
  }
}
#let unnumbered(title, body, front: false, outlined: true) = {
  // 前置章采用专用间距；后置无编号章保持居中与 18/31pt 间距。
  if not front {
    show heading.where(level: 1): set block(above: 18pt, below: 31pt)
    heading(level: 1, numbering: none, outlined: outlined, title)
    body
  } else {
    heading(level: 1, numbering: none, outlined: outlined, title)
    body
  }
}
#let conclusion(body) = {
  set heading(numbering: (..ns) => ns.pos().slice(1).map(str).join("."))
  context { counter(heading).update((counter(heading).get().first(), 0)) }
  unnumbered("结　论", body)
}
#let thesis-bibliography(bib) = {
  set text(size: 10.5pt)
  set par(first-line-indent: 0pt, leading: 3pt, spacing: 0pt)
  set bibliography(title: none, style: bit-csl-bytes)
  show: apply-bilingual-bibliography
  unnumbered("参考文献", bib)
}
#let appendices(body) = {
  appendix-mode.update(true)
  counter(heading).update(0)
  set heading(numbering: appendix-number)
  body
  appendix-mode.update(false)
}
#let publications(body, omit-in-blind: false) = context {
  if not (omit-in-blind and thesis-options.get().blind) {
    pub-counter.update(0)
    set text(size: 10.5pt)
    unnumbered("攻读学位期间发表论文与研究成果清单", body)
  }
}
#let pub-section(title) = {
  pub-counter.step()
  block(above: 12pt, below: 6pt, sticky: true)[#faux-bold(
    context [#pub-counter.display("一")、#title],
  )]
}
#let blind-author(rank: 1, name: auto, label: auto) = context {
  if thesis-options.get().blind {
    if label == auto { [第#chinese-number(rank)作者] } else { label }
  } else {
    faux-bold(if name == auto { thesis-options.get().author } else { name })
  }
}
// 兼容旧的正文调用；新文档应将纯正文传给 thesis(acknowledgements: ...)。
#let render-acknowledgements(body) = context {
  let opts = thesis-options.get()
  if not opts.blind or opts.show-ack-title-in-blind {
    {
      set text(font: ("Times New Roman", "FangSong"), size: 12pt)
      show: apply-fixed-line-style.with(baseline: 22pt, paragraph-after: 0pt)
      block(width: 100%, above: 18pt, below: 31pt, align(center, text(
        font: "SimHei",
        size: 16pt,
        weight: "bold",
      )[致　谢]))
      if not opts.blind { body }
    }
  }
}
#let acknowledgements(body) = context {
  if (
    not thesis-options.get().blind
      or thesis-options.get().show-ack-title-in-blind
  ) {
    set page(header: none, footer: none, numbering: none)
    render-acknowledgements(body)
    pagebreak(weak: true)
  }
}
#let author-resume(body) = hide-in-blind(unnumbered("作者简介", body))

#let subfigures(columns: 2, caption: none, ..items) = {
  let panels = items
    .pos()
    .enumerate()
    .map(((i, body)) => align(center)[
      #body
      #v(5pt)
      #text(size: 10.5pt)[(#numbering("a", i + 1))]
    ])
  figure(
    grid(columns: (1fr,) * columns, gutter: 12pt, ..panels),
    kind: image,
    caption: caption,
  )
}
#let algorithm-box(body, title: []) = figure(
  block(width: 100%, stroke: (bottom: 1pt), inset: (y: 6pt))[
    #set align(left)
    #set text(size: 10.5pt)
    #set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt)
    #body
  ],
  kind: "算法",
  supplement: [算法],
  caption: title,
)
#let statement(kind, body, title: none) = figure(
  block(width: 100%)[
    #set align(left)
    #context faux-bold(
      [#kind #counter(figure.where(kind: kind)).display(object-number)#if title != none [（#title）]。],
    )
    #body
  ],
  kind: kind,
  supplement: kind,
  caption: none,
)
#let theorem(body, title: none) = statement("定理", body, title: title)
#let lemma(body, title: none) = statement("引理", body, title: title)
#let definition(body, title: none) = statement("定义", body, title: title)
#let proposition(body, title: none) = statement("命题", body, title: title)
#let corollary(body, title: none) = statement("推论", body, title: title)
#let remark(body, title: none) = statement("注", body, title: title)
#let proof(body) = block(width: 100%)[#faux-bold[证明。]#body#h(1fr)■]

// 将字符串中的换行也转换为显式 linebreak；内容值可直接传 [甲 #linebreak() 乙]。
#let title-lines(value) = {
  if type(value) == str {
    value.split("\n").map(line => [#line])
  } else if value.func() == linebreak { ([], []) } else if (
    value.func() == text
  ) {
    title-lines(value.text)
  } else if value.has("children") {
    let lines = ([],)
    for child in value.children {
      let next = title-lines(child)
      lines.at(lines.len() - 1) += next.first()
      lines += next.slice(1)
    }
    lines
  } else { (value,) }
}
// include 产生的 sequence 可能以空行开头；移除边缘的空白/段落符，
// 保留内部 parbreak，使摘要引导词与第一句同段，后续段落仍按 2em 缩进。
#let trim-abstract(body) = {
  let parts = if body.has("children") { body.children } else { (body,) }
  let blank(it) = (
    it.func() == parbreak
      or (it.func() == text and it.text.trim() == "")
      or it == [ ]
  )
  while parts.len() > 0 and blank(parts.first()) { let _ = parts.remove(0) }
  while parts.len() > 0 and blank(parts.last()) { let _ = parts.pop() }
  parts.join()
}
#let abstract-body(body, prefix) = {
  let clean = trim-abstract(body)
  let parts = if clean.has("children") { clean.children } else { (clean,) }
  let split = parts.position(it => it.func() == parbreak)
  if split == none { split = parts.len() }
  par(first-line-indent: 0pt, prefix + parts.slice(0, split).join())
  if split < parts.len() {
    set par(first-line-indent: (amount: 2em, all: true))
    parts.slice(split + 1).join()
    parbreak()
  }
}
#let title-entries(entries, english: false) = {
  set text(font: if english { "Times New Roman" } else { "SimHei" }, size: 15pt)
  set par(first-line-indent: 0pt, leading: 5pt, spacing: 0pt, justify: false)
  align(center, grid(
    columns: if english { (76mm, 1fr) } else { (47mm, 83mm) },
    column-gutter: 4mm, row-gutter: 9pt, align: (
      left + horizon,
      center + horizon,
    ),
    ..entries
      .map(((key, value)) => (
        [#key#if english [:]],
        stack(
          dir: ttb,
          spacing: 5pt,
          ..title-lines(value).map(line => block(
            width: 100%,
            breakable: false,
            stroke: (bottom: 1pt),
            inset: (bottom: 4pt),
            align(center, line),
          )),
        ),
      ))
      .flatten(),
  ))
}

#let thesis(
  title: "论文题目",
  title-en: "Thesis Title",
  author: "作者姓名",
  author-en: "Candidate",
  student-id: "",
  school: "空天科学与技术学院",
  school-en: "School of Aerospace Science and Technology",
  supervisor: "导师姓名",
  supervisor-en: "Supervisor",
  external-supervisor: none,
  external-supervisor-en: none,
  industrial-mentor: auto,
  industrial-mentor-en: auto,
  chairman: none,
  chairman-en: none,
  degree-type: "professional",
  degree: "工程硕士",
  degree-en: "Master of Engineering",
  major: "专业类别",
  major-en: "Major",
  institute: "北京理工大学",
  institute-en: "Beijing Institute of Technology",
  defence-date: "年　月　日",
  defence-date-en: "Month, Year",
  submission-date: auto,
  submission-date-en: auto,
  cover-date: "年　月",
  classification: "",
  udc: "",
  university-code: "10007",
  classified-level: none,
  show-spine: false,
  vertical-title: auto,
  show-special-type: true,
  engineering-special-plan: false,
  cross-research: false,
  international-student-ugp: false,
  show-originality: true,
  acknowledgements: none,
  show-ack-title-in-blind: true,
  twoside: false,
  blind: false,
  draft: true,
  heading-sans: false,
  header-text: "北京理工大学硕士学位论文",
  abstract: [],
  abstract-en: [],
  keywords: (),
  keywords-en: (),
  toc-abstract: false,
  toc-abstract-en: false,
  toc-symbols: false,
  show-lof: false,
  show-lot: false,
  symbols: (),
  body,
) = {
  assert(
    degree-type in ("professional", "academic"),
    message: "degree-type 必须为 professional 或 academic",
  )
  // auto 表示未提供新参数；显式 none 可禁用旧参数对应的可选条目。
  let industrial-mentor = if industrial-mentor == auto {
    external-supervisor
  } else { industrial-mentor }
  let industrial-mentor-en = if industrial-mentor-en == auto {
    external-supervisor-en
  } else { industrial-mentor-en }
  let submission-date = if submission-date == auto { defence-date } else {
    submission-date
  }
  let submission-date-en = if submission-date-en == auto {
    defence-date-en
  } else { submission-date-en }
  set document(title: title, author: if blind { () } else { (author,) })
  set text(font: fonts.songti, size: 12pt, lang: "zh", region: "cn")
  set par(first-line-indent: (amount: 2em, all: true), justify: true)
  show: apply-fixed-line-style.with(baseline: 22pt, paragraph-after: 0pt)
  set page(
    paper: "a4",
    margin: (left: 2.7cm, right: 2.7cm, top: 3.5cm + 7pt, bottom: 2.5cm + 7pt),
    header: none,
    footer: none,
    numbering: none,
    header-ascent: 0.65cm + 7pt,
    footer-descent: 0.7cm + 7pt,
  )
  thesis-options.update((
    blind: blind,
    draft: draft,
    twoside: twoside and not blind,
    author: author,
    show-ack-title-in-blind: show-ack-title-in-blind,
  ))
  let heading-font = if heading-sans { ("Arial", "SimHei") } else {
    fonts.heiti
  }
  set heading(numbering: chapter-number)
  show heading.where(level: 1): set block(above: 13pt, below: 24.5pt)
  show heading.where(level: 2): set block(above: 26pt, below: 18pt)
  show heading.where(level: 3): set block(above: 17pt, below: 17pt)
  show heading.where(level: 4): set block(above: 14pt, below: 14pt)
  show heading: it => {
    let zh-abstract = it.body == [摘要]
    let en-abstract = it.body == [Abstract]
    if it.level == 1 {
      // 零尺寸标记保留正确的 heading 锚点，并识别双面补齐的空白页。
      major-break()
      reset-objects()
    }
    block(width: 100%, sticky: true)[
      #set text(
        font: if zh-abstract { "SimHei" } else if en-abstract {
          "Times New Roman"
        } else { heading-font },
        size: if it.level == 1 { 16pt } else if it.level == 2 { 14pt } else {
          12pt
        },
        weight: if it.level == 4 { "regular" } else { "bold" },
      )
      #set par(first-line-indent: 0pt, justify: false)
      #set align(if it.level == 1 and it.numbering == none { center } else {
        left
      })
      #if it.numbering != none {
        context counter(heading).display(it.numbering)
        h(if it.level == 1 { 9pt } else if it.level == 2 { 8pt } else { 7pt })
      }#if zh-abstract { title } else if en-abstract { title-en } else {
        it.body
      }
    ]
  }
  set figure(numbering: object-number)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: "算法"): set figure.caption(position: top)
  show figure: set par(first-line-indent: 0pt)
  show figure.where(kind: "算法"): set figure(placement: none)
  for kind in theorem-kinds {
    show figure.where(kind: kind): set figure(placement: none)
  }
  show figure.caption: it => {
    set text(font: fonts.songti, size: 10.5pt)
    set par(first-line-indent: 0pt, leading: 3pt, spacing: 0pt)
    align(center)[#it.supplement #context it.counter.display(it.numbering)#h(
        1em,
      )#it.body]
  }
  show figure.caption.where(kind: "算法"): it => {
    set text(font: fonts.songti, size: 10.5pt)
    set par(first-line-indent: 0pt, leading: 3pt, spacing: 0pt)
    block(width: 100%, stroke: (top: 1pt, bottom: 0.5pt), inset: (y: 6pt))[
      #align(left)[#it.supplement #context it.counter.display(it.numbering)#h(
          1em,
        )#it.body]
    ]
  }
  show table: set text(size: 10.5pt)
  show table: set par(leading: 3pt, spacing: 0pt, first-line-indent: 0pt)
  set math.equation(
    numbering: equation-number,
    supplement: [式],
    number-align: right,
  )
  show math.equation.where(block: true): set block(above: 10pt, below: 10pt)
  // 在目标位置读取章状态和局部计数，跨章/跨附录的引用也保持正确。
  show ref: it => context {
    let target = it.element
    if (
      it.form == "normal"
        and target != none
        and (target.func() == figure or target.func() == math.equation)
    ) {
      let loc = target.location()
      let eq = target.func() == math.equation
      let n = if eq { counter(math.equation).at(loc).first() } else {
        target.counter.at(loc).first()
      }
      let supplement = if it.supplement == auto { target.supplement } else {
        it.supplement
      }
      link(loc)[#supplement #if eq [(]#chapter-at(loc).#n#if eq [)]]
    } else if (
      it.form == "normal" and target != none and target.func() == heading
    ) {
      link(target.location(), if target.numbering == none { target.body } else {
        numbering(target.numbering, ..counter(heading).at(target.location()))
      })
    } else { it }
  }
  set outline(depth: 3, indent: 28pt)
  show outline.entry: it => {
    set text(font: fonts.songti, size: if it.element.func() == heading
      and it.level == 1 { 14pt } else { 12pt })
    set par(first-line-indent: 0pt, justify: false)
    let el = it.element
    let prefix = if el.func() == figure {
      [#el.supplement #chapter-at(el.location()).#el.counter.at(el.location()).first()]
    } else { it.prefix() }
    link(el.location(), it.indented(prefix, [#it.body()#h(0.5em)#box(
        width: 1fr,
        repeat[.],
      )#h(0.5em)#text(size: 12pt, it.page())]))
  }
  // 未编号、独立封面：90mm 相对于版心顶部，与 cls 的 vspace* 一致。
  {
    set par(first-line-indent: 0pt, justify: false)
    if classified-level != none {
      place(top + right, text(
        font: "SimHei",
        size: 10.5pt,
      )[密级：#classified-level])
    }
    v(90mm)
    align(center, text(font: "SimHei", size: 18pt, title))
    v(50mm)
    {
      set text(font: "SimHei", size: 15pt)
      align(center, grid(
        columns: (16mm, 60mm),
        row-gutter: 15pt,
        align: (left, center),
        [姓名：],
        block(
          width: 100%,
          stroke: (bottom: 1pt),
          inset: (bottom: 3pt),
          if blind { "***" } else { author },
        ),

        [学号：],
        block(
          width: 100%,
          stroke: (bottom: 1pt),
          inset: (bottom: 3pt),
          if blind { mask(student-id) } else { student-id },
        ),

        [学院：],
        block(width: 100%, stroke: (bottom: 1pt), inset: (bottom: 3pt), school),
      ))
    }
    v(10mm)
    align(center, text(font: "SimHei", size: 15pt, cover-date))
  }
  if show-spine {
    major-break()
    page(
      margin: (y: 5cm, x: 2.7cm),
      header: none,
      footer: none,
      numbering: none,
    )[
      #set text(font: "SimHei", size: 16pt)
      #set par(
        first-line-indent: 0pt,
        leading: 1.6pt,
        spacing: 0pt,
        justify: false,
      )
      #let vertical(s) = s.clusters().map(c => [#c#linebreak()]).join()
      #align(center, block(width: 2em, height: 19.7cm)[
        #align(center, vertical(if vertical-title == auto { title } else {
          vertical-title
        }))
        #v(1fr)
        #align(center, vertical(if blind { "***" } else { author }))
        #v(1fr)
        #align(center, vertical("北京理工大学"))
      ])
    ]
  }
  if show-spine {
    pagebreak(weak: true, to: if twoside and not blind { "odd" } else { none })
  } else { major-break() }
  {
    set par(first-line-indent: 0pt, justify: false)
    text(size: 10.5pt)[#text(
        font: "SimHei",
      )[中图分类号：]#classification#linebreak()#text(
        font: "SimHei",
      )[UDC分类号：]#udc#linebreak()#text(
        font: "SimHei",
      )[学校代码：]#university-code]
    if show-special-type {
      place(top + right, block(stroke: 1pt, inset: 8pt)[
        #set text(font: "SimHei", size: 10.5pt)
        ★ 学生类型#linebreak()
        #if engineering-special-plan { checked-box() } else { box(width: 9pt, height: 9pt, stroke: 0.55pt) } 工程硕博士专项#linebreak()
        #if cross-research { checked-box() } else { box(width: 9pt, height: 9pt, stroke: 0.55pt) } 交叉研究方向#linebreak()
        #if international-student-ugp { checked-box() } else { box(width: 9pt, height: 9pt, stroke: 0.55pt) } 政府项目留学生
      ])
    }
    v(1fr)
    align(center, text(font: "SimHei", size: 18pt, title))
    v(1fr)
    let entries = (
      ("作　者　姓　名", if blind { "***" } else { author }),
      ("二 级 培 养 单 位", school),
      ("指　导　教　师", if blind { "*****" } else { supervisor }),
    )
    if industrial-mentor != none {
      entries.push((
        "行 业 合 作 导 师",
        if blind { "*****" } else { industrial-mentor },
      ))
    }
    if chairman != none {
      entries.push((
        "答辩委员会主席",
        if blind { "*****" } else { chairman },
      ))
    }
    entries += (
      (
        if degree-type == "professional" { "申　请　类　别" } else {
          "申　请　学　位"
        },
        degree,
      ),
      (
        if degree-type == "professional" { "学　位　领　域" } else {
          "一　级　学　科"
        },
        major,
      ),
      ("学 位 授 予 单 位", institute),
      ("论 文 提 交 日 期", submission-date),
    )
    title-entries(entries)
    v(0.5fr)
  }
  major-break()
  {
    set text(font: "Times New Roman")
    set par(first-line-indent: 0pt, justify: false)
    v(40mm)
    align(center, text(size: 18pt, weight: "bold", title-en))
    v(1fr)
    let entries = (
      ("Candidate Name", if blind { "*********" } else { author-en }),
      ("School or Department", school-en),
      ("Faculty Advisor", if blind { "************" } else { supervisor-en }),
    )
    if industrial-mentor-en != none {
      entries.push((
        "Industry Collaboration Mentor",
        if blind { "************" } else { industrial-mentor-en },
      ))
    }
    if chairman-en != none {
      entries.push((
        "Chair of the Defense Committee",
        if blind { "************" } else { chairman-en },
      ))
    }
    entries += (
      ("Degree", degree-en),
      ("Major", major-en),
      ("Degree by", institute-en),
      ("Submission date", submission-date-en),
    )
    title-entries(entries, english: true)
    v(0.5fr)
  }
  if show-originality {
    major-break()
    thesis-statements(break-page: major-break)
  }
  if acknowledgements != none and (not blind or show-ack-title-in-blind) {
    major-break()
    render-acknowledgements(acknowledgements)
  }
  major-break()
  set page(
    numbering: "I",
    header: context {
      if not blank-page() and header-text != none and header-text != "" {
        set par(first-line-indent: 0pt, leading: 0pt, spacing: 0pt)
        block(width: 100%, stroke: (bottom: 0.6pt), inset: (bottom: 5pt), align(
          center,
          text(font: "SimSun", size: 10.5pt, tracking: 0.08em, header-text),
        ))
      }
    },
    footer: context {
      if not blank-page() {
        align(center, text(
          font: "SimSun",
          size: 10.5pt,
          counter(page).display(page.numbering),
        ))
      }
    },
  )
  counter(page).update(1)
  {
    show heading.where(level: 1): set block(above: 13pt, below: 24pt)
    // 统一 heading 渲染器只替换可视题目；目次条目仍为“摘要”。
    unnumbered(
      "摘要",
      [
        #abstract-body(abstract, faux-bold[摘要：])
        #v(22pt)
        #block[#set par(first-line-indent: 0pt)
          #faux-bold[关键词：]#keywords.join("；")]
      ],
      front: true,
      outlined: toc-abstract,
    )
  }
  {
    set text(font: "Times New Roman")
    show heading.where(level: 1): set block(above: 19pt, below: 35pt)
    unnumbered(
      "Abstract",
      [#abstract-body(abstract-en, strong[Abstract: ])#v(22pt)#block[#set par(
            first-line-indent: 0pt,
          )
          #strong[Key Words: ]#keywords-en.join("; ")]],
      front: true,
      outlined: toc-abstract-en,
    )
  }
  unnumbered("目次", outline(title: none), front: true, outlined: false)
  if show-lof {
    unnumbered(
      "插　图",
      outline(title: none, target: figure.where(kind: image)),
      front: true,
    )
  }
  if show-lot {
    unnumbered(
      "表　格",
      outline(title: none, target: figure.where(kind: table)),
      front: true,
    )
  }
  if symbols.len() > 0 {
    unnumbered(
      "主要符号对照表",
      {
        set text(size: 12pt)
        grid(columns: (
            2.5cm,
            1fr,
          ), column-gutter: 0.5cm, row-gutter: 8pt, ..symbols.flatten())
      },
      front: true,
      outlined: toc-symbols,
    )
  }
  major-break()
  set page(numbering: "1")
  counter(page).update(1)
  counter(heading).update(0)
  body
}
