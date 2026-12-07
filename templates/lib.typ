// 模板统一导出入口
// 后续将 templates/ 抽离为独立 Typst 包时，可在同级新建 typst.toml 并设置 entrypoint = "lib.typ"

#import "common.typ": (
  apply-academic-style, centered-equation, chinese-number, faux-bold, fonts,
  neat-table, three-line-table, zihao,
)
#import "proposal.typ": body-par, proposal, subhead, subsub
#import "review-notes.typ": ask, defer, done, fix, keep, lock
#import "review.typ": literature-review
#import "thesis.typ": (
  acknowledgements, algorithm-box, appendices, author-resume, blind-author,
  conclusion, corollary, definition, draft-note, hide-in-blind, lemma, proof,
  proposition, pub-section, publications, remark, secret, subfigures, theorem,
  thesis, thesis-bibliography, todo,
)
