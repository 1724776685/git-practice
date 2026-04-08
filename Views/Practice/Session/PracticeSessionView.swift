import SwiftUI

/// 做题页。
/// 它是“本地题库练习链路”的终点页面：
/// 登录后进入练习中心 -> 配置练习 -> 进入这里逐题作答。
///
/// 当前版本先支持：
/// - 单选题
/// - 判断题
///
/// 页面目标不是一次做完所有题型，而是先把主流程和状态管理方式搭正确。
struct PracticeSessionView: View {
    let configuration: PracticeConfiguration
    let questions: [QuestionItem]

    /// 当前题目索引。
    @State private var currentIndex = 0

    /// 单选题和多选题的选中 key。
    @State private var selectedOptionKey: String?

    /// 判断题的作答结果。
    @State private var selectedTrueFalseAnswer: Bool?

    /// 是否已经提交当前题目。
    @State private var hasSubmittedAnswer = false

    /// 累计正确题数。
    @State private var correctCount = 0

    var body: some View {
        Group {
            if questions.isEmpty {
                emptyStateView
            } else {
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 20) {
                        headerCard
                        metadataCard
                        questionCard
                        actionSection
                    }
                    .padding(20)
                }
                .navigationTitle("开始练习")
                .navigationBarTitleDisplayMode(.inline)
            }
        }
    }
}

private extension PracticeSessionView {
    /// 无可用题目时的占位视图。
    /// 这里使用普通 SwiftUI 组件组合，而不是较新的系统专用控件，
    /// 这样可以兼容更低版本的 iOS 部署目标。
    var emptyStateView: some View {
        VStack(spacing: 12) {
            Image(systemName: "tray")
                .font(.system(size: 36, weight: .semibold))
                .foregroundStyle(.secondary)

            Text("暂无可练习题目")
                .font(.system(size: 20, weight: .bold, design: .rounded))

            Text("请返回练习配置页，检查题型筛选或题库数据。")
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(24)
    }

    /// 当前题目。
    var currentQuestion: QuestionItem {
        questions[currentIndex]
    }

    /// 是否已经是最后一题。
    var isLastQuestion: Bool {
        currentIndex == questions.count - 1
    }

    /// 当前题目是否作答正确。
    var isCurrentAnswerCorrect: Bool {
        switch currentQuestion.type {
        case .singleChoice:
            return selectedOptionKey != nil && currentQuestion.answer.correctKeys?.contains(selectedOptionKey ?? "") == true
        case .trueFalse:
            return selectedTrueFalseAnswer != nil && currentQuestion.answer.correct == selectedTrueFalseAnswer
        default:
            return false
        }
    }

    /// 顶部概览卡片。
    var headerCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(configuration.mode.title)
                .font(.system(size: 24, weight: .bold, design: .rounded))

            Text("第 \(currentIndex + 1) 题 / 共 \(questions.count) 题")
                .font(.system(size: 15, weight: .medium))
                .foregroundStyle(.secondary)

            ProgressView(value: Double(currentIndex + 1), total: Double(questions.count))
                .tint(.blue)

            Text("当前正确：\(correctCount) 题")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(.blue)
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
    }

    /// 题目信息卡片。
    var metadataCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            metadataRow(label: "课程", value: currentQuestion.course)
            metadataRow(label: "章节", value: currentQuestion.chapter)
            metadataRow(label: "题型", value: currentQuestion.type.displayName)
            metadataRow(label: "难度", value: "Lv.\(currentQuestion.difficulty)")
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
    }

    /// 题目主体卡片。
    var questionCard: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text(currentQuestion.stem)
                .font(.system(size: 22, weight: .bold))

            switch currentQuestion.type {
            case .singleChoice:
                singleChoiceOptions
            case .trueFalse:
                trueFalseOptions
            default:
                Text("当前版本暂未支持该题型。")
                    .foregroundStyle(.secondary)
            }

            if hasSubmittedAnswer {
                explanationCard
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        .shadow(color: .black.opacity(0.05), radius: 10, x: 0, y: 6)
    }

    /// 单选题选项区。
    var singleChoiceOptions: some View {
        VStack(spacing: 12) {
            ForEach(currentQuestion.content.options ?? [], id: \.key) { option in
                Button {
                    guard !hasSubmittedAnswer else { return }
                    selectedOptionKey = option.key
                } label: {
                    HStack(alignment: .top, spacing: 12) {
                        Text(option.key)
                            .font(.system(size: 16, weight: .bold))
                            .frame(width: 28, height: 28)
                            .background(optionCircleBackground(for: option.key), in: Circle())
                            .foregroundStyle(optionCircleForeground(for: option.key))

                        Text(option.text)
                            .font(.system(size: 16, weight: .medium))
                            .foregroundStyle(.primary)

                        Spacer()
                    }
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(optionBackground(for: option.key), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                }
                .buttonStyle(.plain)
            }
        }
    }

    /// 判断题作答区。
    var trueFalseOptions: some View {
        VStack(spacing: 12) {
            trueFalseButton(title: "正确", value: true)
            trueFalseButton(title: "错误", value: false)
        }
    }

    /// 解析卡片。
    var explanationCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(isCurrentAnswerCorrect ? "回答正确" : "回答错误")
                .font(.system(size: 16, weight: .bold))
                .foregroundStyle(isCurrentAnswerCorrect ? .green : .red)

            Text(currentQuestion.explanation)
                .font(.system(size: 15, weight: .medium))
                .foregroundStyle(.secondary)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    /// 底部操作区。
    var actionSection: some View {
        VStack(spacing: 12) {
            Button(hasSubmittedAnswer ? (isLastQuestion ? "完成本轮练习" : "下一题") : "提交答案") {
                handlePrimaryAction()
            }
            .font(.system(size: 17, weight: .semibold))
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(primaryButtonColor, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            .disabled(!hasSubmittedAnswer && !canSubmitCurrentQuestion)

            if hasSubmittedAnswer && !isLastQuestion {
                Text("提交后会显示解析，再进入下一题。")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(.secondary)
            }
        }
    }

    /// 当前题是否已具备提交条件。
    var canSubmitCurrentQuestion: Bool {
        switch currentQuestion.type {
        case .singleChoice:
            return selectedOptionKey != nil
        case .trueFalse:
            return selectedTrueFalseAnswer != nil
        default:
            return false
        }
    }

    /// 主按钮颜色。
    var primaryButtonColor: Color {
        if !hasSubmittedAnswer {
            return .blue
        }

        return isLastQuestion ? .green : .indigo
    }

    /// 处理主按钮点击。
    func handlePrimaryAction() {
        if hasSubmittedAnswer {
            moveToNextQuestion()
            return
        }

        hasSubmittedAnswer = true

        if isCurrentAnswerCorrect {
            correctCount += 1
        }
    }

    /// 切换到下一题。
    func moveToNextQuestion() {
        guard !isLastQuestion else { return }

        currentIndex += 1
        selectedOptionKey = nil
        selectedTrueFalseAnswer = nil
        hasSubmittedAnswer = false
    }

    /// 元信息行。
    func metadataRow(label: String, value: String) -> some View {
        HStack {
            Text(label)
                .foregroundStyle(.secondary)
            Spacer()
            Text(value)
                .font(.system(size: 15, weight: .semibold))
        }
    }

    /// 判断题按钮。
    func trueFalseButton(title: String, value: Bool) -> some View {
        Button {
            guard !hasSubmittedAnswer else { return }
            selectedTrueFalseAnswer = value
        } label: {
            HStack {
                Text(title)
                    .font(.system(size: 17, weight: .semibold))
                Spacer()
                if selectedTrueFalseAnswer == value {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(.blue)
                }
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(trueFalseBackground(for: value), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    /// 单选题圆圈背景色。
    func optionCircleBackground(for key: String) -> Color {
        if hasSubmittedAnswer, currentQuestion.answer.correctKeys?.contains(key) == true {
            return Color.green.opacity(0.18)
        }

        if selectedOptionKey == key {
            return Color.blue.opacity(0.18)
        }

        return Color(.systemGray6)
    }

    /// 单选题圆圈文字颜色。
    func optionCircleForeground(for key: String) -> Color {
        if hasSubmittedAnswer, currentQuestion.answer.correctKeys?.contains(key) == true {
            return .green
        }

        if selectedOptionKey == key {
            return .blue
        }

        return .secondary
    }

    /// 单选题选项卡片背景色。
    func optionBackground(for key: String) -> Color {
        if hasSubmittedAnswer, currentQuestion.answer.correctKeys?.contains(key) == true {
            return Color.green.opacity(0.10)
        }

        if hasSubmittedAnswer, selectedOptionKey == key, currentQuestion.answer.correctKeys?.contains(key) == false {
            return Color.red.opacity(0.10)
        }

        if selectedOptionKey == key {
            return Color.blue.opacity(0.08)
        }

        return Color(.secondarySystemBackground)
    }

    /// 判断题背景色。
    func trueFalseBackground(for value: Bool) -> Color {
        if hasSubmittedAnswer, currentQuestion.answer.correct == value {
            return Color.green.opacity(0.10)
        }

        if hasSubmittedAnswer, selectedTrueFalseAnswer == value, currentQuestion.answer.correct != value {
            return Color.red.opacity(0.10)
        }

        if selectedTrueFalseAnswer == value {
            return Color.blue.opacity(0.08)
        }

        return Color(.secondarySystemBackground)
    }
}

#Preview {
    NavigationStack {
        PracticeSessionView(
            configuration: PracticeConfiguration(
                mode: .sequential,
                selectedTypes: [.singleChoice, .trueFalse]
            ),
            questions: [
                QuestionItem(
                    id: "q_preview_1",
                    course: "计算机网络",
                    chapter: "应用层",
                    type: .singleChoice,
                    difficulty: 1,
                    stem: "HTTP 默认端口是哪个？",
                    content: QuestionContent(options: [
                        QuestionOption(key: "A", text: "21"),
                        QuestionOption(key: "B", text: "80"),
                        QuestionOption(key: "C", text: "443"),
                        QuestionOption(key: "D", text: "25")
                    ]),
                    answer: QuestionAnswer(correctKeys: ["B"], correct: nil),
                    explanation: "HTTP 默认端口通常是 80。"
                )
            ]
        )
    }
}
