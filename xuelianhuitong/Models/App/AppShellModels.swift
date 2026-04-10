import Foundation

/// 这个文件放的是“应用主框架层”用到的小型模型。
/// 它们不是后端接口模型，而是为了让界面代码更清晰而定义的本地结构。
///
/// 这类模型通常有两个作用：
/// 1. 把静态配置数据结构化，避免页面里写很多重复字符串
/// 2. 让 `ForEach` 这类列表渲染有明确的数据来源

/// 应用主框架的底部标签枚举。
/// 使用枚举而不是直接写字符串，可以避免标签标识拼写错误，
/// 也便于后续根据标签做页面切换和统计。
enum AppTab: Hashable {
    case home
    case discover
    case profile
}

/// 首页快捷入口的目标页面类型。
/// 这样首页卡片不只是展示文案，还能明确知道点击后要进入哪种功能。
enum HomeShortcutDestination {
    case practiceSetup
    case review
}

/// 首页中的快捷入口模型。
/// 它不是后端模型，而是纯界面层模型，用于描述首页卡片该显示什么。
struct HomeShortcut: Identifiable {
    /// `Identifiable` 要求每个元素有唯一标识。
    /// 这样 SwiftUI 在做列表 diff 时，才能知道哪个元素对应哪张卡片。
    let id = UUID()
    let title: String
    let subtitle: String
    let symbolName: String
    let destination: HomeShortcutDestination
}

/// 练习中心里展示的练习模式。
/// 把模式单独抽成模型后，页面可以通过数组统一渲染，而不是一块块手写。
struct PracticeMode: Identifiable {
    /// 这里同样使用 `UUID()` 作为临时唯一标识。
    /// 以后如果这些模式来自后端，也可以改成服务端给出的固定 id。
    let id = UUID()
    let title: String
    let summary: String
    let detail: String
}

/// “我的”页面中的功能条目。
/// 当前先用于静态展示，后续接导航时可以继续补充目标页面信息。
struct ProfileMenuItem: Identifiable {
    let id = UUID()
    let title: String
    let subtitle: String
    let symbolName: String
}
