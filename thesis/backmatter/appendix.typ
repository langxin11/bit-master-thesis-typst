#import "/templates/lib.typ": *

#appendices[
  = 费马大定理的证明 <app:fermat>

  关于此，我确信已发现了一种美妙的证法，可惜这里空白的地方太小，写不下。

  = Maxwell Equations <app:maxwell>

  因为在柱坐标系下，$overline(overline(mu))$ 是对角的，所以 Maxwell 方程组中电场 $bold(E)$ 的旋度可展开；从而 $bold(H)$ 的各分量可以写为：

  $ H_r = 1 / (bold(i) omega mu_r) 1 / r (partial E_z) / (partial theta), quad H_theta = - 1 / (bold(i) omega mu_theta) (partial E_z) / (partial r) $ <eq:maxwell-h>

  同样地，在柱坐标系下，$overline(overline(epsilon))$ 是对角的，所以 Maxwell 方程组中磁场 $bold(H)$ 的旋度满足：

  $ nabla times bold(H) = - bold(i) omega bold(D), quad [1 / r partial / (partial r) (r H_theta) - 1 / r (partial H_r) / (partial theta)] hat(bold(z)) = - bold(i) omega epsilon_z E_z hat(bold(z)) $ <eq:maxwell-curl>

  由此我们可以得到关于 $E_z$ 的波函数方程：

  $ 1 / (mu_theta epsilon_z) 1 / r partial / (partial r) (r (partial E_z) / (partial r)) + 1 / (mu_r epsilon_z) 1 / r^2 (partial^2 E_z) / (partial theta^2) + omega^2 E_z = 0 $ <eq:wave>

  如 @eq:maxwell-h 至 @eq:wave 所示，附录公式自动按 `B.1`、`B.2`、`B.3` 编号。

  = 要求 <app:requirements>

  #text(fill: rgb("0055cc"))[有些材料编入文章主体会有损于编排的条理性和逻辑性，或有碍于文章结构的紧凑和突出主题思想等，这些材料可作为附录另页排在参考文献之后，也可以单编成册。下列内容可作为附录：

    + 为了整篇论文材料的完整，但编入正文有损于编排的条理性和逻辑性的材料，这一类材料包括比正文更为详尽的信息、研究方法和技术等更深入的叙述，以及建议可阅读的参考文献题录和对了解正文内容有用的补充信息等；
    + 由于篇幅过大或取材的复制资料不便于编入正文的材料；
    + 不便于编入正文的罕见珍贵资料；
    + 一般读者无须阅读，但对本专业同行有参考价值的资料；
    + 某些重要的原始数据、推导、计算程序、框图、结构图、注释、统计表、计算机打印输出件等。]

  == 一级标题

  === 二级标题

  @fig:appendix 和 @tab:appendix 演示附录图表编号（从 C.1 开始）。

  #figure(
    rect(width: 75%, height: 25mm, inset: 10pt)[补充实验记录占位图],
    caption: [补充实验记录示意],
  ) <fig:appendix>

  #figure(
    three-line-table(
      columns: (1fr, 1fr),
      table.header([参数], [取值与单位]),
      [采样周期],
      [待填写],
      [控制增益],
      [待填写],
    ),
    caption: [补充参数记录表],
  ) <tab:appendix>
]
