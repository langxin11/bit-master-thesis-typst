// Graduate statement layout: BIThesis 3.8.12 (2026).
// The enclosing template supplies its page-break policy without a circular import.

#let checked-box() = box(
  width: 9pt,
  height: 9pt,
  baseline: 1pt,
  stroke: 0.55pt,
  [
    #place(top + left, line(
      stroke: 0.8pt,
      start: (1.3pt, 4.8pt),
      end: (3.6pt, 7.1pt),
    ))
    #place(top + left, line(
      stroke: 0.8pt,
      start: (3.6pt, 7.1pt),
      end: (8pt, 1.5pt),
    ))
  ],
)

#let statement-title(body) = block(
  width: 100%,
  above: 0pt,
  below: 30pt,
  {
    set par(justify: false)
    align(center, text(font: "SimHei", size: 18pt, weight: "bold", body))
  },
)

#let statement-signature(supervisor: false) = block(
  width: 100%,
  above: 0pt,
  below: 0pt,
)[
  #set par(justify: false)
  #align(right)[
    #if supervisor [导师签名：] else [签#h(2em)名：]
    #h(36mm)日#h(2.5mm)期：#h(30mm)
  ]
]

#let thesis-statements(break-page: pagebreak) = {
  // 调用方在无页眉、页脚和页码的前置部分调用；避免局部 page 恢复制造空白页。
  set text(
    font: "SimSun",
    size: 16pt,
    lang: "zh",
    region: "cn",
    top-edge: 0.8em,
    bottom-edge: -0.2em,
  )
  set par(first-line-indent: 0pt, justify: true, leading: 12pt, spacing: 12pt)
  set block(above: 0pt, below: 0pt)

  block(breakable: false)[
    #statement-title[研究成果声明]

    #h(2em)本人郑重声明：所提交的学位论文是我本人在指导教师的指导下独立完成的研究成果。文中所撰写内容符合以下学术规范（请勾选）：

    #checked-box()#h(0.5em)论文综述遵循“适当引用”的规范，全部引用的内容不超过50%。

    #checked-box()#h(0.5em)论文中的研究数据及结果不存在篡改、剽窃、抄袭、伪造等学术不端行为，并愿意承担因学术不端行为所带来的一切后果和法律责任。

    #checked-box()#h(0.5em)文中依法引用他人的成果，均已做出明确标注或得到许可。

    #checked-box()#h(0.5em)论文内容未包含法律意义上已属于他人的任何形式的研究成果，也不包含本人已用于其他学位申请的论文或成果。

    #checked-box()#h(0.5em)与本人一同工作的合作者对此研究工作所做的任何贡献均已在学位论文中作了明确的说明并表示了谢意。

    #h(2em)特此声明。
    #v(84pt)
    #statement-signature()
  ]

  break-page()

  block(breakable: false)[
    #statement-title[关于学位论文使用权的说明]

    #h(2em)本人完全了解北京理工大学有关保管、使用学位论文的规定，其中包括：

    ①#h(0.5em)学校有权保管、并向有关部门送交学位论文的原件与复印件；

    ②#h(0.5em)学校可以采用影印、缩印或其它复制手段复制并保存学位论文；

    ③#h(0.5em)学校可允许学位论文被查阅或借阅；

    ④#h(0.5em)学校可以学术交流为目的，复制赠送和交换学位论文；

    ⑤#h(0.5em)学校可以公布学位论文的全部或部分内容（保密学位论文在解密后遵守此规定）。

    #v(84pt)
    #statement-signature()
    #statement-signature(supervisor: true)
  ]
}
