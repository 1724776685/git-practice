import SwiftUI

/// 练习配置页负责在真正开始答题前收集用户的练习意图。
/// 当前版本先支持两个维度：
/// 1. 练习模式：顺序 / 随机
/// 2. 题型筛选：单选 / 判断
///
/// 这样做的好处是：
/// - 先把“题库 -> 配置 -> 做题”的真实流程搭出来
/// - 不需要等后端，也不需要一口气把所有题型全部实现
struct PracticeSetupView: View {
    private let questionBankService = QuestionBankService()

    /// 当前题库中的所有题目。
    @State private var questions: [QuestionItem] = []

    /// 当前选择的练习模式。
    @State private var selectedMode: PracticeSessionMode = .sequential

    /// 当前勾选的题型。
    @State private var selectedTypes: Set<QuestionType> = [.singleChoice, .trueFalse]

    /// 资源读取失败时给用户展示的错误。
    @State private var errorMessage = ""

    var body: some View {
        List {
            summarySection
            modeSection
            typeSection
            startSection
        }
        .navigationTitle("练习配置")
        .task {
            loadQuestions()
        }
    }
}

private extension PracticeSetupView {
    /// 概览区展示当前可用题量和题型支持情况。
    var summarySection: some View {
        Section("题库概览") {
            LabeledContent("总题数", value: "\(questions.count)")
            LabeledContent("当前支持", value: "单选题、判断题")

            if !errorMessage.isEmpty {
                Text(errorMessage)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(.red)
            }
        }
    }

    /// 练习模式选择区。
    var modeSection: some View {
        Section("练习模式") {
            ForEach(PracticeSessionMode.allCases) { mode in
                Button {
                    selectedMode = mode
                } label: {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(mode.title)
                                .foregroundStyle(.primary)
                            Text(mode.summary)
                                .font(.system(size: 13, weight: .medium))
                                .foregroundStyle(.secondary)
                        }

                        Spacer()

                        if selectedMode == mode {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundStyle(.blue)
                        }
                    }
                }
            }
        }
    }

    /// 题型筛选区。
    /// 当前只展示已经具备交互页面的题型。
    var typeSection: some View {
        Section("题型筛选") {
            ForEach(QuestionType.allCases.filter(\.isSupportedInCurrentVersion), id: \.self) { type in
                Button {
                    toggleType(type)
                } label: {
                    HStack {
                        Text(type.displayName)
                            .foregroundStyle(.primary)
                        Spacer()
                        Image(systemName: selectedTypes.contains(type) ? "checkmark.square.fill" : "square")
                            .foregroundStyle(selectedTypes.contains(type) ? .blue : .secondary)
                    }
                }
            }
        }
    }

    /// 开始按钮区。
    var startSection: some View {
        Section {
            NavigationLink {
                PracticeSessionView(
                    configuration: PracticeConfiguration(
                        mode: selectedMode,
                        selectedTypes: Array(selectedTypes)
                    ),
                    questions: preparedQuestions
                )
            } label: {
                Text("开始练习")
                    .font(.system(size: 17, weight: .semibold))
                    .frame(maxWidth: .infinity, alignment: .center)
            }
            .disabled(preparedQuestions.isEmpty)
        }
    }

    /// 根据配置筛选并排序题目。
    var preparedQuestions: [QuestionItem] {
        let filteredQuestions = questions.filter { selectedTypes.contains($0.type) }

        switch selectedMode {
        case .sequential:
            return filteredQuestions
        case .random:
            return filteredQuestions.shuffled()
        }
    }

    /// 切换题型选择。
    /// 为了避免把所有题型都取消掉，这里保留至少一个题型被选中。
    func toggleType(_ type: QuestionType) {
        if selectedTypes.contains(type), selectedTypes.count == 1 {
            return
        }

        if selectedTypes.contains(type) {
            selectedTypes.remove(type)
        } else {
            selectedTypes.insert(type)
        }
    }

    /// 加载本地题库。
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
    NavigationStack {
        PracticeSetupView()
    }
}
