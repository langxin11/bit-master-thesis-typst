// 三类文档共享元数据：仅保留模板占位，填写一次即可同步封面。
// 文档独有内容（摘要、关键词、符号表等）保留在各自入口文件。
#let title = "论文题目（待定）"
#let title-en = "Thesis Title (To Be Determined)"
#let author = "作者姓名"
#let author-en = "Author Name" // 姓前名后。
#let student-id = "31XXXXXXXX"
#let supervisor = "导师姓名"
#let supervisor-en = "Supervisor Name"
#let school = "培养单位"
#let school-en = "School Name"

// 开题类别、领域与综述封面字段；none 表示留空，填写后综述同步显示。
#let category = "专业学位类别"
#let field = "专业领域"
#let discipline = none
#let research-direction = none

// 大论文扩展字段。可选项用 none 省略，用空字符串保留空下划线。
// 长值可写 "第一行\n第二行" 或 [第一行 #linebreak() 第二行]。
#let classification = "分类号"
#let udc = "UDC"
#let university-code = "10007"
#let institute = "北京理工大学"
#let institute-en = "Beijing Institute of Technology"
#let industrial-mentor = none
#let industrial-mentor-en = none
#let chairman = none
#let chairman-en = none
#let degree-type = "professional" // 学术型改为 "academic"，并填写对应学位与学科。
#let degree = "申请学位名称"
#let degree-en = "Degree Name"
#let major = field // 学术型请改填一级学科。
#let major-en = "Major Name"
#let submission-date = "年　月"
#let submission-date-en = "Month, Year"
#let cover-date = submission-date
