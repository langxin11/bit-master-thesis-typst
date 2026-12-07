// 公共排版基础与工具库（对照中文 Word 模板微调时优先改这里）

// 常用中英文字体栈（西文优先 Times New Roman）
#let fonts = (
  songti: ("Times New Roman", "SimSun"),
  heiti: ("Times New Roman", "SimHei"),
  kaiti: ("Times New Roman", "KaiTi"),
  fangsong: ("Times New Roman", "FangSong"),
  mono: ("Consolas", "SimSun"),
)

// Word 标准中文字号对应磅值（pt）
#let zihao = (
  chuhao: 42pt,
  xiaochu: 36pt,
  yihao: 26pt,
  xiaoyi: 24pt,
  erhao: 22pt,
  xiaoer: 18pt,
  sanhao: 16pt,
  xiaosan: 15pt,
  sihao: 14pt,
  xiaosi: 12pt,
  wuhao: 10.5pt,
  xiaowu: 9pt,
  liuhao: 7.5pt,
)

// SimSun 在 Windows 上没有独立粗体字形；描边用于少量强调文字。
#let faux-bold(body) = text(weight: "bold", stroke: 0.025em, body)

// 多行内容的基线可能落在末行。用无括号的单元格把整组公式对齐到数学轴，
// 由外层行间公式统一编号。传入行内内容，例如 MiTeX 的 mi(source)。
#let centered-equation(body) = math.equation(
  block: true,
  number-align: end + horizon,
  math.mat(delim: none, math.display(body)),
)

// 原生中文数字，供成果分组、作者位次等复用。
#let chinese-number(n) = numbering("一", n)

// 预加载内置资源（以 bytes 读取，确保将来抽离为独立 @local 包时零路径依赖问题）
#let bit-logo-bytes = read("assets/bit-logo.svg", encoding: none)
#let bit-wordmark-bytes = read("assets/bit-wordmark.png", encoding: none)
#let bit-csl-bytes = read("assets/beijing-institute-of-technology.csl", encoding: none)
#let proposal-csl-bytes = read("assets/proposal-references.csl", encoding: none)

// Typst 的 leading 和 spacing 按行框边缘计算，行框高度在这里固定为 1em。
#let apply-fixed-line-style(body, baseline: 22pt, paragraph-after: 11pt) = {
  set text(top-edge: 0.8em, bottom-edge: -0.2em)
  set par(leading: baseline - 1em, spacing: baseline - 1em + paragraph-after)
  body
}

// 按 GB/T 7714 规范区分中英文参考文献多作者省略词：英文显示 ", et al."，中文保持 ", 等."
#let apply-bilingual-bibliography(body) = {
  show bibliography: it => {
    show regex("[\p{Latin}],\s*等\."): m => m.text.replace(regex(",\s*等\."), ", et al.")
    it
  }
  body
}

// 通用正文、标题、图表与参考文献基础规则
#let apply-academic-style(
  body,
  body-font: fonts.songti,
  heading-font: fonts.heiti,
  body-size: zihao.xiaosi,
  line-leading: 1.0em,
  par-spacing: 1.0em,
  bibliography-style: bit-csl-bytes,
) = {
  set text(
    font: body-font,
    size: body-size,
    lang: "zh",
    region: "cn",
  )

  set par(
    first-line-indent: (amount: 2em, all: true),
    leading: line-leading,
    spacing: par-spacing,
    justify: true,
  )

  // 各级标题编号与字号（后续可严格对齐学院 Word 模板）
  set heading(numbering: "1.1")
  show heading: it => {
    set text(font: heading-font, weight: "bold")
    if it.level == 1 {
      v(0.8em)
      text(size: zihao.xiaosan, it)
      v(0.4em)
    } else if it.level == 2 {
      v(0.6em)
      text(size: zihao.sihao, it)
      v(0.3em)
    } else {
      v(0.4em)
      text(size: zihao.xiaosi, it)
      v(0.2em)
    }
  }

  // 图题在下、表题在上，默认五号字
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set text(font: body-font, size: zihao.wuhao)

  // 统一参考文献标题与北理工 CSL 格式
  set bibliography(title: "参考文献", style: bibliography-style)
  show: apply-bilingual-bibliography

  body
}

// 学术三线表辅助组件（首行设为 table.header 即可；支持跨页自动重复表头与顶/底三线）
#let three-line-table(columns: auto, align: center + horizon, ..cells) = {
  table(
    columns: columns,
    align: align,
    stroke: (x, y) => if y == 0 { (top: 1.2pt, bottom: 0.6pt) },
    ..cells,
    table.footer(repeat: true, table.hline(stroke: 1.2pt)),
  )
}

// 正文中的紧凑三线表，统一字号、行距与无缩进样式。
#let neat-table(..args) = {
  set text(size: zihao.wuhao)
  set par(
    justify: false,
    first-line-indent: 0pt,
    leading: 0.65em,
    spacing: 0.5em,
  )
  three-line-table(..args)
}
