import SwiftUI

/// 练习中心页承接“按什么方式开始做题”。
/// 它与首页的区别是：首页偏总览，练习中心偏配置和入口聚合。
/// 等后面接入真实题库筛选时，这一页最适合继续扩展。
struct PracticeHubView: View {
    /// 题库服务用于读取本地 JSON 题库。
    /// 这里主要用来做页面概览统计，比如当前题库一共有多少题。
    private let questionBankService = QuestionBankService()

    /// 练习模式列表。
    /// 当前只是静态展示，但数据结构已经尽量贴近真实产品设计：
    /// 每种模式都有标题、简述和更细的说明。
    private let modes: [PracticeMode] = [
        PracticeMode(title: "顺序练习", summary: "按课程与章节逐步刷题", detail: "适合系统复习，便于建立知识结构"),
        PracticeMode(title: "随机练习", summary: "从题库中随机抽题", detail: "适合查漏补缺，快速检测掌握情况"),
        PracticeMode(title: "专项练习", summary: "按题型、难度、标签筛选", detail: "适合集中突破单选、多选、判断等题型"),
        PracticeMode(title: "模拟考试", summary: "按固定题量和时间组卷", detail: "适合考前训练节奏和临场状态")
    ]

    /// 当前已加载的题库数据。
    @State private var questions: [QuestionItem] = []

    /// 加载失败时的提示语。
    @State private var errorMessage = ""

    /// 当前先使用 `List` 来承载练习中心内容。
    /// 好处是系统会自动处理滚动、分组间距和列表样式，
    /// 适合第一版快速搭出稳定结构。
    var body: some View {
        NavigationStack {
            List {
                summarySection

                Section("练习模式") {
                    /// `ForEach` 会根据 `PracticeMode.id` 渲染多个模式卡片。
                    ForEach(modes) { mode in
                        VStack(alignment: .leading, spacing: 8) {
                            Text(mode.title)
                                .font(.system(size: 18, weight: .semibold))

                            Text(mode.summary)
                                .font(.system(size: 14, weight: .medium))

                            Text(mode.detail)
                                .font(.system(size: 13, weight: .medium))
                                .foregroundStyle(.secondary)
                        }
                        .padding(.vertical, 6)
                    }
                }

                Section("后续筛选维度") {
                    /// 这里是和题库 JSON 模型直接相关的筛选维度。
                    /// 后面可以逐步替换成真正的筛选控件，比如下拉、标签、多选面板。
                    practiceTag("课程 course")
                    practiceTag("章节 chapter")
                    practiceTag("题型 type")
                    practiceTag("难度 difficulty")
                    practiceTag("标签 tags")
                }

                Section {
                    NavigationLink("进入练习配置") {
                        PracticeSetupView()
                    }
                    .font(.system(size: 17, weight: .semibold))
                }
            }
            .navigationTitle("练习")
            .task {
                loadQuestions()
            }
        }
    }
}

private extension PracticeHubView {
    /// 概览区先告诉用户当前题库状态，减少点击后的不确定感。
    var summarySection: some View {
        Section("题库状态") {
            LabeledContent("当前题数", value: "\(questions.count)")
            LabeledContent("已支持题型", value: "单选题、判断题")

            if !errorMessage.isEmpty {
                Text(errorMessage)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(.red)
            }
        }
    }

    /// 统一的筛选项占位样式。
    func practiceTag(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 14, weight: .medium))
            .padding(.vertical, 4)
    }

    /// 加载本地题库，供概览区显示。
    func loadQuestions() {
        do {
            errorMessage = ""
            questions = try questionBankService.loadQuestions()
        } catch {
            questions = []
            errorMessage = "题库加载失败：\(error.localizedDescription)"
        }
    }
}

#Preview {
    PracticeHubView()
}
