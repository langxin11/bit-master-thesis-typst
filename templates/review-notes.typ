// 双图层审阅批注系统（零外部 Typst 包依赖）。
// 设计原则：
// 1. 正文流仅注入零占位 #metadata(...) <bit-review-note> 锚点，不改变任何行距、断行或分页；
// 2. 开启审阅视图时，仅向右外扩独立批注栏宽度并同步增加右边距，保持左侧原纸宽与版心宽度恒定；
// 3. 批注卡片与指引线统一在 page(foreground: ...) 独立图层绘制，并具备短卡片截断与溢出保护；
// 4. 残留未闭环批注检查（--input review-check=1 或 typst query）独立于审阅显示开关。

#import "common.typ": fonts

#let review-sidebar-width = 196pt
#let review-card-max-body = 42.5pt

#let parse-bool-input(key, default: none) = {
  let raw = sys.inputs.at(key, default: none)
  if raw == none {
    default
  } else if raw in ("1", "true", "TRUE", "yes", "on") {
    true
  } else if raw in ("0", "false", "FALSE", "no", "off") {
    false
  } else {
    panic("无效的 --input " + key + " 值：" + repr(raw) + "，请使用 0 或 1。")
  }
}

// 优先读取命令行 --input review=0/1，未传时回退文档顶部单行开关默认值。
#let resolve-review-mode(default: false) = parse-bool-input(
  "review",
  default: default,
)

// 正式导出前的未闭环批注门禁开关：独立于显示开关（--input review-check=1）。
#let resolve-review-check(default: false) = parse-bool-input(
  "review-check",
  default: default,
)

// 供 proposal.typ 的 measure(...) 路径隔离批注收集与计数副作用。
#let suppress-review-notes(body) = {
  show <bit-review-note>: none
  show <bit-review-end>: none
  body
}

#let content-to-plain(value) = {
  if value == none {
    ""
  } else if type(value) == str {
    value
  } else if type(value) == content {
    if value.has("text") {
      str(value.text)
    } else if value.has("children") {
      let joined = value.children.map(content-to-plain).join("")
      if joined == none { "" } else { joined }
    } else if value.has("body") {
      content-to-plain(value.body)
    } else if value.func() == [ ].func() {
      " "
    } else if value.func() == linebreak {
      " "
    } else if value.func() == parbreak {
      " "
    } else {
      ""
    }
  } else {
    str(value)
  }
}

#let kind-prefix(kind) = {
  if kind == "fix" { "F" } else if kind == "keep" { "K" } else if (
    kind == "ask"
  ) { "A" } else if kind == "lock" { "L" } else if kind == "done" { "D" } else {
    "N"
  }
}

#let note-style(kind, status) = {
  if kind == "fix" and status == "deferred" {
    (
      tag: "FIX·暂缓",
      accent: rgb("#6d28d9"),
      bg: rgb("#f5f3ff"),
      border: rgb("#ddd6fe"),
      ink: rgb("#4c1d95"),
    )
  } else if kind == "fix" and status == "cancelled" {
    (
      tag: "FIX·撤销",
      accent: rgb("#64748b"),
      bg: rgb("#f8fafc"),
      border: rgb("#cbd5e1"),
      ink: rgb("#475569"),
    )
  } else if kind == "fix" {
    (
      tag: "FIX",
      accent: rgb("#c81e1e"),
      bg: rgb("#fef2f2"),
      border: rgb("#fecaca"),
      ink: rgb("#7f1d1d"),
    )
  } else if kind == "keep" {
    (
      tag: "KEEP",
      accent: rgb("#1d4ed8"),
      bg: rgb("#eff6ff"),
      border: rgb("#bfdbfe"),
      ink: rgb("#1e3a8a"),
    )
  } else if kind == "ask" and status == "answered" {
    (
      tag: "ASK·已答",
      accent: rgb("#0f766e"),
      bg: rgb("#f0fdfa"),
      border: rgb("#99f6e4"),
      ink: rgb("#134e4a"),
    )
  } else if kind == "ask" and status == "closed" {
    (
      tag: "ASK·已关",
      accent: rgb("#64748b"),
      bg: rgb("#f8fafc"),
      border: rgb("#cbd5e1"),
      ink: rgb("#475569"),
    )
  } else if kind == "ask" {
    (
      tag: "ASK",
      accent: rgb("#b45309"),
      bg: rgb("#fffbeb"),
      border: rgb("#fde68a"),
      ink: rgb("#78350f"),
    )
  } else if kind == "lock" {
    (
      tag: "LOCK",
      accent: rgb("#475569"),
      bg: rgb("#f1f5f9"),
      border: rgb("#cbd5e1"),
      ink: rgb("#1e293b"),
    )
  } else if kind == "done" and status == "accepted" {
    (
      tag: "DONE·已验",
      accent: rgb("#475569"),
      bg: rgb("#f8fafc"),
      border: rgb("#cbd5e1"),
      ink: rgb("#334155"),
    )
  } else {
    (
      tag: "DONE·待验",
      accent: rgb("#15803d"),
      bg: rgb("#f0fdf4"),
      border: rgb("#bbf7d0"),
      ink: rgb("#14532d"),
    )
  }
}

#let is-blocking-note(note) = {
  if note.kind == "fix" {
    note.status in ("open", "deferred")
  } else if note.kind == "ask" {
    note.status in ("open", "answered")
  } else if note.kind == "done" {
    note.status == "pending-accept"
  } else {
    false
  }
}

#let emit-note(
  kind,
  id: none,
  scope: none,
  summary: none,
  note: none,
  status: "open",
  on: none,
  body: [],
) = {
  let payload = (
    kind: kind,
    id: id,
    scope: scope,
    summary: if summary != none { content-to-plain(summary) } else { none },
    note: if note != none { content-to-plain(note) } else { none },
    status: status,
    text: content-to-plain(body).trim(),
    has-on: on != none,
    rich-summary: summary,
    rich-note: note,
    rich-body: body,
  )
  let marker = [#metadata(payload)<bit-review-note>]
  if on == none {
    marker
  } else {
    // 严格零占位：不在正文流插入 context/underline/box，仅以起止 metadata 锚点供前景图层绘制下划线。
    [#marker#on#metadata((kind: kind, status: status))<bit-review-end>]
  }
}

// 统一解析位置参数：
// - 1 个位置参数：[意见]
// - 2 个位置参数："F01", [意见]
// - 0 个位置参数：仅用于 #lock() 等无正文标记
#let unpack-id-body(args, allow-empty: false) = {
  let pos = args.pos()
  if pos.len() == 0 {
    if allow-empty { (none, []) } else {
      panic("批注至少需要提供批注内容，例如 #fix(\"F01\", scope: \"本段\")[意见]。")
    }
  } else if pos.len() == 1 {
    let first = pos.at(0)
    if allow-empty and type(first) == str {
      (first, [])
    } else {
      (none, first)
    }
  } else if pos.len() == 2 {
    (str(pos.at(0)), pos.at(1))
  } else {
    panic("批注最多接受 2 个位置参数（ID 与批注正文），其余请使用命名参数（scope/summary/status/on）。")
  }
}

// 1) 修改指令（默认 open；支持 status: "deferred" 暂缓 / "cancelled" 撤销）
#let fix(
  id: none,
  scope: none,
  summary: none,
  note: none,
  status: "open",
  on: none,
  ..args,
) = {
  if status not in ("open", "deferred", "cancelled") {
    panic("#fix 仅支持 status 为 open / deferred / cancelled，收到：" + repr(status))
  }
  let (pos-id, body) = unpack-id-body(args)
  emit-note(
    "fix",
    id: if id != none { str(id) } else { pos-id },
    scope: scope,
    summary: summary,
    note: note,
    status: status,
    on: on,
    body: body,
  )
}

// #fix 暂缓简写
#let defer(
  id: none,
  scope: none,
  summary: none,
  note: none,
  on: none,
  ..args,
) = {
  let (pos-id, body) = unpack-id-body(args)
  emit-note(
    "fix",
    id: if id != none { str(id) } else { pos-id },
    scope: scope,
    summary: summary,
    note: note,
    status: "deferred",
    on: on,
    body: body,
  )
}

// 2) 保护约束（修改邻近内容时严禁弱化或删除）
#let keep(
  id: none,
  scope: none,
  summary: none,
  on: none,
  ..args,
) = {
  let (pos-id, body) = unpack-id-body(args)
  emit-note(
    "keep",
    id: if id != none { str(id) } else { pos-id },
    scope: scope,
    summary: summary,
    status: "active",
    on: on,
    body: body,
  )
}

// 3) 核查/讨论（AI 禁止改正文；默认 open；AI 回答后可标记 answered，人工确认后可删或改 closed）
#let ask(
  id: none,
  scope: none,
  summary: none,
  note: none,
  status: "open",
  on: none,
  ..args,
) = {
  if status not in ("open", "answered", "closed") {
    panic("#ask 仅支持 status 为 open / answered / closed，收到：" + repr(status))
  }
  let (pos-id, body) = unpack-id-body(args)
  emit-note(
    "ask",
    id: if id != none { str(id) } else { pos-id },
    scope: scope,
    summary: summary,
    note: note,
    status: status,
    on: on,
    body: body,
  )
}

// 4) 定稿锁定（AI 严禁触碰）
#let lock(
  id: none,
  scope: none,
  summary: none,
  on: none,
  ..args,
) = {
  let (pos-id, body) = unpack-id-body(args, allow-empty: true)
  emit-note(
    "lock",
    id: if id != none { str(id) } else { pos-id },
    scope: scope,
    summary: summary,
    status: "active",
    on: on,
    body: body,
  )
}

// 5) AI 已改待用户验收态（默认 pending-accept；不等于人工最终关闭）
// 支持 #done("F01", scope: "本段", note: "改动简述")[原意见]
// 或   #done("F01")[原意见][改动简述]
#let done(
  id: none,
  scope: none,
  summary: none,
  note: none,
  status: "pending-accept",
  on: none,
  ..args,
) = {
  if status not in ("pending-accept", "accepted") {
    panic("#done 仅支持 status 为 pending-accept / accepted，收到：" + repr(status))
  }
  let pos = args.pos()
  let (resolved-id, body, resolved-note) = if pos.len() == 1 {
    (id, pos.at(0), note)
  } else if pos.len() == 2 {
    if id == none and type(pos.at(0)) == str {
      (pos.at(0), pos.at(1), note)
    } else {
      (id, pos.at(0), if note != none { note } else { pos.at(1) })
    }
  } else if pos.len() == 3 {
    (
      if id != none { str(id) } else { str(pos.at(0)) },
      pos.at(1),
      if note != none { note } else { pos.at(2) },
    )
  } else {
    panic("#done 需要 1–3 个位置参数，例如 #done(\"F01\", note: \"改动简述\")[原意见]。")
  }
  emit-note(
    "done",
    id: if resolved-id != none { str(resolved-id) } else { none },
    scope: scope,
    summary: summary,
    note: resolved-note,
    status: status,
    on: on,
    body: body,
  )
}

#let render-card(entry, card-width) = {
  let data = entry.data
  let style = note-style(data.kind, data.status)
  let display-body = if data.rich-summary != none {
    data.rich-summary
  } else if data.text != "" {
    data.rich-body
  } else if data.kind == "lock" {
    [已定稿锁定（AI 禁止改动）]
  } else {
    none
  }

  let inner-width = card-width - 13.5pt
  let body-block = if display-body != none {
    let styled = {
      set text(font: fonts.songti, size: 7.5pt, fill: rgb("#1f2937"))
      set par(
        first-line-indent: 0pt,
        leading: 3.5pt,
        spacing: 2pt,
        justify: false,
      )
      display-body
    }
    let measured = measure(width: inner-width, styled)
    if measured.height > review-card-max-body {
      block(width: 100%, above: 2.5pt, below: 0pt)[
        #block(
          width: 100%,
          height: review-card-max-body,
          clip: true,
          above: 0pt,
          below: 0pt,
          styled,
        )
        #block(above: 1.5pt, below: 0pt)[
          #text(
            font: fonts.songti,
            size: 6.5pt,
            fill: style.accent,
          )[…（批注较长，详见源码）]
        ]
      ]
    } else {
      block(width: 100%, above: 2.5pt, below: 0pt, styled)
    }
  } else {
    none
  }

  let note-block = if data.rich-note != none {
    let prefix = if data.kind == "done" { "改动：" } else if (
      data.kind == "ask"
    ) { "回复：" } else { "备注：" }
    let styled-note = {
      set text(font: fonts.songti, size: 7pt, fill: style.ink)
      set par(
        first-line-indent: 0pt,
        leading: 3pt,
        spacing: 1.5pt,
        justify: false,
      )
      [#text(font: fonts.heiti, weight: "bold", prefix)#data.rich-note]
    }
    let m-note = measure(width: inner-width, styled-note)
    block(
      width: 100%,
      above: 2.5pt,
      below: 0pt,
      inset: (top: 2pt),
      stroke: (top: 0.4pt + style.border),
    )[
      #if m-note.height > 26pt {
        block(width: 100%, height: 26pt, clip: true, styled-note)
      } else {
        styled-note
      }
    ]
  } else {
    none
  }

  block(
    width: card-width,
    above: 0pt,
    below: 0pt,
    fill: style.bg,
    stroke: (
      left: 2.5pt + style.accent,
      top: 0.5pt + style.border,
      right: 0.5pt + style.border,
      bottom: 0.5pt + style.border,
    ),
    radius: (right: 2.5pt),
    inset: (left: 6pt, right: 5pt, top: 4pt, bottom: 4pt),
  )[
    #set par(first-line-indent: 0pt, leading: 3pt, spacing: 0pt, justify: false)
    #text(font: fonts.heiti, size: 7.5pt, weight: "bold", fill: style.accent)[
      #entry.display-id
    ]
    #h(4pt)
    #box(
      fill: style.accent,
      inset: (x: 3pt, y: 1pt),
      radius: 1.5pt,
      text(font: fonts.heiti, size: 6.2pt, weight: "bold", fill: white)[
        #style.tag
      ],
    )
    #if data.scope != none [
      #h(4pt)
      #text(font: fonts.songti, size: 6.8pt, fill: rgb("#475569"))[
        · #data.scope
      ]
    ]
    #if entry.dup-id [
      #h(3pt)
      #text(font: fonts.heiti, size: 6.2pt, fill: rgb("#dc2626"))[!重复ID]
    ]
    #body-block
    #note-block
  ]
}

// 在独立 foreground 图层绘制：右侧审阅区底纹、原 A4 边界虚线、锚点小标、on 范围下划线、指引线与防溢出短卡片。
#let review-foreground(
  base-width: 210mm,
  sidebar-width: review-sidebar-width,
  body-left-edge: 63.8pt,
  body-right-edge: 210mm - 56.7pt,
  rail-edge: auto,
  top-margin: 40pt,
  bottom-margin: 35pt,
) = context {
  let page-num = here().page()
  let all-notes = query(<bit-review-note>)
  let all-ends = query(<bit-review-end>)

  // 将带 on: [...] 的批注与对应 <bit-review-end> 锚点按全局顺序一对一配对。
  let end-by-note-idx = (:)
  let end-cursor = 0
  for (idx, elem) in all-notes.enumerate() {
    if elem.value.has-on and end-cursor < all-ends.len() {
      end-by-note-idx.insert(str(idx), all-ends.at(end-cursor).location())
      end-cursor += 1
    }
  }

  // 统计显式 ID 频次用于检测重复 ID。
  let id-counts = (:)
  for elem in all-notes {
    let raw-id = elem.value.id
    if raw-id != none {
      id-counts.insert(raw-id, id-counts.at(raw-id, default: 0) + 1)
    }
  }

  let page-notes = all-notes
    .enumerate()
    .filter(((_, elem)) => elem.location().page() == page-num)
    .map(((idx, elem)) => {
      let pos = elem.location().position()
      (
        idx: idx,
        x: pos.x,
        y: pos.y,
        end-loc: end-by-note-idx.at(str(idx), default: none),
        data: elem.value,
      )
    })
    .sorted(key: it => (it.y.pt(), it.x.pt(), it.idx))

  // 右侧外扩批注栏背景与原纸张右缘虚线（完全不触碰左侧正文区域）。
  place(
    top + left,
    dx: base-width,
    dy: 0pt,
    rect(
      width: sidebar-width,
      height: 100%,
      fill: rgb("#f8fafc"),
      stroke: none,
    ),
  )
  place(
    top + left,
    dx: base-width,
    dy: 0pt,
    line(
      angle: 90deg,
      length: page.height,
      stroke: (paint: rgb("#cbd5e1"), thickness: 0.6pt, dash: "dashed"),
    ),
  )

  if page-notes.len() == 0 {
    return
  }

  let card-left = base-width + 10pt
  let card-width = sidebar-width - 18pt
  let rail-x = (if rail-edge == auto { body-right-edge } else { rail-edge }) + 5pt
  let min-y = calc.max(26pt, top-margin - 12pt)
  let max-y = page.height - calc.max(24pt, bottom-margin - 8pt)
  let gap = 5pt

  // 页眉角标（位于右侧批注栏顶部）
  place(
    top + left,
    dx: card-left,
    dy: 10pt,
    text(font: fonts.heiti, size: 7pt, fill: rgb("#64748b"))[
      审阅批注层 · 第 #page-num 页（共 #page-notes.len() 条）
    ],
  )

  // 为当前页批注分配显示 ID 并预量卡片高度。
  let entries = ()
  for (i, item) in page-notes.enumerate() {
    let raw-id = item.data.id
    let display-id = if raw-id != none {
      raw-id
    } else {
      kind-prefix(item.data.kind) + "-p" + str(page-num) + "-" + str(i + 1)
    }
    let dup-id = raw-id != none and id-counts.at(raw-id, default: 0) > 1
    let entry = (
      x: item.x,
      y: item.y,
      end-loc: item.end-loc,
      data: item.data,
      display-id: display-id,
      dup-id: dup-id,
    )
    let card = render-card(entry, card-width)
    let h = measure(width: card-width, card).height
    entries.push((..entry, card: card, height: h))
  }

  // 第一遍：按锚点 y 贪心向下排布防重叠。
  let ys = ()
  let cursor = min-y
  for entry in entries {
    let target = calc.max(entry.y - 8pt, cursor)
    ys.push(target)
    cursor = target + entry.height + gap
  }

  // 第二遍：若底部超出安全下界，自底向上温和回推。
  let overflow-bottom = if entries.len() > 0 {
    ys.last() + entries.last().height - max-y
  } else { 0pt }
  if overflow-bottom > 0pt {
    let rev-ys = ys
    let limit = max-y
    for k in range(entries.len() - 1, -1, step: -1) {
      let h = entries.at(k).height
      let clamped = calc.min(rev-ys.at(k), limit - h)
      rev-ys.at(k) = clamped
      limit = clamped - gap
    }
    // 防止顶出 min-y，再自顶向下夹紧一次。
    let top-cursor = min-y
    for k in range(0, entries.len()) {
      let yk = calc.max(rev-ys.at(k), top-cursor)
      rev-ys.at(k) = yk
      top-cursor = yk + entries.at(k).height + gap
    }
    ys = rev-ys
  }

  // 检查是否仍有极端溢出（单页批注过多超过整页高度）。
  let visible-count = entries.len()
  let overflow-entries = ()
  if entries.len() > 0 and ys.last() + entries.last().height > max-y {
    let reserve-y = max-y - 24pt
    visible-count = 0
    for k in range(0, entries.len()) {
      if ys.at(k) + entries.at(k).height <= reserve-y {
        visible-count = k + 1
      } else {
        overflow-entries.push(entries.at(k))
      }
    }
  }

  // 绘制锚点微标、右边界指引线与可见卡片。
  for k in range(0, entries.len()) {
    let entry = entries.at(k)
    let style = note-style(entry.data.kind, entry.data.status)
    let ay = calc.max(12pt, calc.min(page.height - 12pt, entry.y))
    let ax = calc.max(8pt, calc.min(body-right-edge, entry.x))

    // 若指定了 on: [...]，在独立前景图层绘制零占位下划线（单行或双行跨行）。
    if entry.end-loc != none and entry.end-loc.page() == page-num {
      let epos = entry.end-loc.position()
      let span-stroke = 1.1pt + style.accent.transparentize(30%)
      if calc.abs(epos.y - entry.y) < 3pt {
        let x0 = calc.min(entry.x, epos.x)
        let x1 = calc.max(entry.x, epos.x)
        if x1 - x0 > 1pt {
          place(
            top + left,
            dx: x0,
            dy: entry.y + 2pt,
            line(length: x1 - x0, stroke: span-stroke),
          )
        }
      } else {
        let len1 = calc.max(0pt, body-right-edge - entry.x)
        if len1 > 1pt {
          place(
            top + left,
            dx: entry.x,
            dy: entry.y + 2pt,
            line(length: len1, stroke: span-stroke),
          )
        }
        let len2 = calc.max(0pt, epos.x - body-left-edge)
        if len2 > 1pt {
          place(
            top + left,
            dx: body-left-edge,
            dy: epos.y + 2pt,
            line(length: len2, stroke: span-stroke),
          )
        }
      }
    }

    // 正文锚点处极小上标胶囊（置于行间空白处上方，不遮挡正文字形）与定位竖标。
    place(
      top + left,
      dx: ax,
      dy: calc.max(4pt, ay - 15.2pt),
      box(
        fill: style.bg.transparentize(8%),
        stroke: 0.45pt + style.accent,
        radius: 1.5pt,
        inset: (x: 2pt, y: 0.6pt),
        text(font: fonts.heiti, size: 5.4pt, weight: "bold", fill: style.accent)[
          #entry.display-id
        ],
      ),
    )
    place(
      top + left,
      dx: ax,
      dy: calc.max(10pt, ay - 9.2pt),
      line(angle: 90deg, length: 9.5pt, stroke: 0.6pt + style.accent.transparentize(35%)),
    )

    // 原版心右缘外部锚点圆点（不穿越正文区）。
    place(
      top + left,
      dx: rail-x - 1.5pt,
      dy: ay - 3.5pt,
      circle(radius: 1.5pt, fill: style.accent),
    )

    if k < visible-count {
      let cy = ys.at(k)
      let y1 = ay - 2pt
      let y2 = cy + calc.min(9pt, entry.height / 2)
      let mid-x = base-width + 3pt
      let guide-stroke = 0.5pt + style.accent.transparentize(40%)
      place(
        top + left,
        dx: rail-x,
        dy: y1,
        line(length: mid-x - rail-x, stroke: guide-stroke),
      )
      if calc.abs(y2 - y1) > 0.1pt {
        place(
          top + left,
          dx: mid-x,
          dy: calc.min(y1, y2),
          line(angle: 90deg, length: calc.abs(y2 - y1), stroke: guide-stroke),
        )
      }
      place(
        top + left,
        dx: mid-x,
        dy: y2,
        line(length: card-left - mid-x, stroke: guide-stroke),
      )
      place(top + left, dx: card-left, dy: cy, entry.card)
    }
  }

  // 极端溢出提示卡片
  if overflow-entries.len() > 0 {
    let ids = overflow-entries.map(it => it.display-id).join("、")
    place(
      top + left,
      dx: card-left,
      dy: max-y - 22pt,
      block(
        width: card-width,
        fill: rgb("#fef2f2"),
        stroke: 0.6pt + rgb("#dc2626"),
        radius: 2pt,
        inset: (x: 6pt, y: 3.5pt),
      )[
        #set par(first-line-indent: 0pt, leading: 3pt, spacing: 0pt)
        #text(font: fonts.heiti, size: 6.8pt, weight: "bold", fill: rgb("#b91c1c"))[
          +#overflow-entries.len() 条超出本页栏高（见源码）：#ids
        ]
      ],
    )
  }
}

// 正式导出前的未闭环批注与重复 ID 门禁（独立于审阅显示开关）。
// 用法：typst compile --root . --input review=0 --input review-check=1 proposal/report.typ
#let review-finalize-check(strict: false) = {
  let active = resolve-review-check(default: strict)
  if not active {
    return
  }
  context {
    let all-notes = query(<bit-review-note>)
    let id-counts = (:)
    for elem in all-notes {
      let raw-id = elem.value.id
      if raw-id != none {
        id-counts.insert(raw-id, id-counts.at(raw-id, default: 0) + 1)
      }
    }
    let dup-ids = id-counts
      .pairs()
      .filter(((_, c)) => c > 1)
      .map(((k, c)) => k + "×" + str(c))

    let blocking = all-notes
      .filter(elem => is-blocking-note(elem.value))
      .map(elem => {
        let v = elem.value
        let pg = elem.location().page()
        let label-id = if v.id != none { v.id } else { "(无ID)" }
        let sc = if v.scope != none { " [" + str(v.scope) + "]" } else { "" }
        "p." + str(pg) + " " + label-id + " (" + v.kind + ":" + v.status + ")" + sc
      })

    if dup-ids.len() > 0 or blocking.len() > 0 {
      let parts = ()
      if blocking.len() > 0 {
        parts.push(
          "存在 " + str(blocking.len()) + " 条未闭环批注：" + blocking.join("；"),
        )
      }
      if dup-ids.len() > 0 {
        parts.push("存在重复批注 ID：" + dup-ids.join("、"))
      }
      panic("正式导出批注门禁未通过（--input review-check=1）：" + parts.join(" | "))
    }
  }
}
