import Foundation

/// 这个文件定义本地题库功能使用的数据模型。
/// 当前模型是基于 `readme/data_model.md` 里的“简化版 JSON”设计的，
/// 这样在没有服务端的阶段，也能先把前端做题链路完整跑起来。
///
/// 这套模型解决的是两个问题：
/// 1. 如何把 JSON 题库解析成 Swift 对象
/// 2. 如何让做题页面以统一方式读取题型、选项、答案和解析

/// 题型枚举。
/// 这里先完整收录文档里定义过的题型名称，
/// 即使第一版只支持单选和判断，也能为后续扩展留出稳定的数据结构。
enum QuestionType: String, Decodable, CaseIterable {
    case singleChoice = "single_choice"
    case multipleChoice = "multiple_choice"
    case trueFalse = "true_false"
    case fillBlank = "fill_blank"
    case shortAnswer = "short_answer"
    case ordering = "ordering"
    case matching = "matching"
    case caseAnalysis = "case_analysis"

    /// 题型的中文显示名。
    /// 页面层不需要关心原始 JSON 字符串，只要读这个属性就能展示给用户。
    var displayName: String {
        switch self {
        case .singleChoice:
            return "单选题"
        case .multipleChoice:
            return "多选题"
        case .trueFalse:
            return "判断题"
        case .fillBlank:
            return "填空题"
        case .shortAnswer:
            return "简答题"
        case .ordering:
            return "排序题"
        case .matching:
            return "匹配题"
        case .caseAnalysis:
            return "材料题"
        }
    }

    /// 当前版本已支持交互的题型。
    /// 这可以帮助练习配置页提前过滤掉还没有页面实现的题型。
    var isSupportedInCurrentVersion: Bool {
        self == .singleChoice || self == .trueFalse
    }
}

/// 单个选项模型。
/// 主要用于单选题和多选题。
struct QuestionOption: Decodable, Hashable {
    let key: String
    let text: String
}

/// 题目内容区。
/// 不同题型在 `content` 里的字段不一样，所以这里先把常用字段做成可选值。
struct QuestionContent: Decodable {
    let options: [QuestionOption]?
}

/// 题目答案区。
/// 当前先覆盖：
/// - 单选/多选：`correct_keys`
/// - 判断：`correct`
struct QuestionAnswer: Decodable {
    let correctKeys: [String]?
    let correct: Bool?

    private enum CodingKeys: String, CodingKey {
        case correctKeys = "correct_keys"
        case correct
    }
}

/// 简化版题目模型。
/// 它直接对应当前阶段最适合落地的 JSON 结构。
struct QuestionItem: Decodable, Identifiable {
    let id: String
    let course: String
    let chapter: String
    let type: QuestionType
    let difficulty: Int
    let stem: String
    let content: QuestionContent
    let answer: QuestionAnswer
    let explanation: String
}

/// 做题模式。
/// 这是界面层和做题流程共享的一个小模型，用来描述当前题目顺序如何生成。
enum PracticeSessionMode: String, CaseIterable, Identifiable {
    case sequential
    case random

    var id: String { rawValue }

    var title: String {
        switch self {
        case .sequential:
            return "顺序练习"
        case .random:
            return "随机练习"
        }
    }

    var summary: String {
        switch self {
        case .sequential:
            return "按题库中的原始顺序出题，适合系统复习。"
        case .random:
            return "打乱题目顺序出题，适合快速查漏补缺。"
        }
    }
}

/// 练习配置。
/// 这个结构体把“当前准备怎么练”聚合成一个值，方便从配置页传给做题页。
struct PracticeConfiguration {
    let mode: PracticeSessionMode
    let selectedTypes: [QuestionType]
}
