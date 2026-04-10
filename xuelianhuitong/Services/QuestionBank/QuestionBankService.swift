import Foundation

/// 题库服务负责加载本地 JSON 题库。
/// 在还没有后端接口时，本地题库服务很有价值，因为它可以让前端先把：
/// 1. 数据模型
/// 2. 筛选流程
/// 3. 做题交互
/// 4. 结果统计
/// 全部提前打通。
struct QuestionBankService {
    /// 当前题库文件名。
    /// 抽成常量后，后续更换资源文件时只需要改一处。
    private let resourceName = "question_answer"

    /// 加载题库。
    /// 方法会优先尝试从应用资源中读取 JSON；
    /// 如果资源还没正式接入打包流程，则回退到内置示例 JSON，保证开发阶段可用。
    func loadQuestions() throws -> [QuestionItem] {
        let data = try loadQuestionData()
        return try JSONDecoder().decode([QuestionItem].self, from: data)
    }
}

private extension QuestionBankService {
    /// 读取原始 JSON 数据。
    func loadQuestionData() throws -> Data {
        if let resourceURL = Bundle.main.url(forResource: resourceName, withExtension: "json", subdirectory: "data") {
            return try Data(contentsOf: resourceURL)
        }

        /// SwiftPM 或预览环境下，资源有时还没被打进 Bundle。
        /// 这里回退到内置示例数据，避免前端开发被资源打包问题卡住。
        guard let fallbackData = fallbackJSON.data(using: .utf8) else {
            throw CocoaError(.fileReadCorruptFile)
        }

        return fallbackData
    }

    /// 内置示例题库。
    /// 结构完全遵循 `data_model.md` 里的简化版格式，方便后续替换为真实题库文件。
    var fallbackJSON: String {
        """
        [
          {
            "id": "q_1001",
            "course": "计算机网络",
            "chapter": "应用层",
            "type": "single_choice",
            "difficulty": 1,
            "stem": "HTTP 默认端口是哪个？",
            "content": {
              "options": [
                { "key": "A", "text": "21" },
                { "key": "B", "text": "80" },
                { "key": "C", "text": "443" },
                { "key": "D", "text": "25" }
              ]
            },
            "answer": {
              "correct_keys": ["B"]
            },
            "explanation": "HTTP 默认端口通常是 80。"
          },
          {
            "id": "q_1002",
            "course": "计算机网络",
            "chapter": "传输层",
            "type": "true_false",
            "difficulty": 1,
            "stem": "UDP 是面向连接的协议。",
            "content": {},
            "answer": {
              "correct": false
            },
            "explanation": "UDP 是无连接协议。"
          },
          {
            "id": "q_1003",
            "course": "操作系统",
            "chapter": "进程管理",
            "type": "single_choice",
            "difficulty": 2,
            "stem": "进程从运行态切换到阻塞态，最常见的原因是什么？",
            "content": {
              "options": [
                { "key": "A", "text": "时间片用完" },
                { "key": "B", "text": "等待 I/O 完成" },
                { "key": "C", "text": "获得 CPU" },
                { "key": "D", "text": "创建新进程" }
              ]
            },
            "answer": {
              "correct_keys": ["B"]
            },
            "explanation": "等待 I/O 等外部事件时，进程通常会进入阻塞态。"
          }
        ]
        """
    }
}
