#import "/templates/lib.typ": *

= 具体研究内容 <chap:method>

具体研究内容是学位论文的主要部分，是研究结果及其依据的具体表述，是研究能力的集中体现，一般应包括第2章、第3章至结论前一章。具体研究内容应该结构合理，层次清楚，重点突出，文字简练、通顺。可包括以下各方面：研究对象、研究方法、仪器设备、材料原料、实验和观测结果、理论推导、计算方法和编程原理、数据资料和经过加工整理的图表、理论分析、形成的论点和导出的结论等。具体研究内容各章后可有一节“本章小结”（必要时）。

== 理论推导与公式排版示例

#theorem(title: [留数定理])[
  假设 $U$ 是复平面上的一个单连通开子集，$a_1, dots, a_n$ 是复平面上有限个点，$f$ 是定义在 $U backslash {a_1, dots, a_n}$ 上的全纯函数，如果 $gamma$ 是一条把 $a_1, dots, a_n$ 包围起来的可求长曲线，但不经过任何一个 $a_k$，并且其起点与终点重合，那么：

  $ integral.cont_gamma f(z) dif z = 2 pi bold(i) sum_(k=1)^n op("I")(gamma, a_k) op("Res")(f, a_k) $ <eq:res>

  如果 $gamma$ 是若尔当曲线，那么 $op("I")(gamma, a_k) = 1$，因此：

  $ integral.cont_gamma f(z) dif z = 2 pi bold(i) sum_(k=1)^n op("Res")(f, a_k) $ <eq:resthm>

  在这里，$op("Res")(f, a_k)$ 表示 $f$ 在点 $a_k$ 的留数，$op("I")(gamma, a_k)$ 表示 $gamma$ 关于点 $a_k$ 的卷绕数。卷绕数是一个整数，它描述了曲线 $gamma$ 绕过点 $a_k$ 的次数。如果 $gamma$ 依逆时针方向绕着 $a_k$ 移动，卷绕数就是一个正数，如果 $gamma$ 根本不绕过 $a_k$，卷绕数就是零。
] <thm:res>

#proof[
  首先，由……

  其次，……

  所以，由 @thm:res 及 @eq:res、@eq:resthm 可知……。
]

== 算法流程与组合图示例

#algorithm-box(title: [形状记忆循环测试流程（示例）])[
  + 制备聚氨酯试样并测量初始标距长度 $L_0$。
  + 升温至形变温度 $T_h$，拉伸至预设应变 $epsilon_m$ 并记为 $L_1$。
  + 保持外力冷却至固定温度 $T_l$ 后卸载，记录固定长度 $L_2$。
  + 再次升温至 $T_h$ 令其自由回复，记录回复后长度 $L_3$ 并计算形状固定率与回复率。
] <alg:smpu>

@alg:smpu 展示算法框的使用方式，@fig:comparison 展示双栏子图排版示例。

#draft-note[正式写作时请将定理、算法与示意图替换为本课题的实际研究内容。]

#subfigures(
  columns: 2,
  caption: [形状记忆性能测试与热分析对比（占位）],
  rect(width: 100%, height: 34mm, inset: 10pt)[DSC 热分析曲线占位图],
  rect(width: 100%, height: 34mm, inset: 10pt)[形状固定率与回复率曲线占位图],
) <fig:comparison>
