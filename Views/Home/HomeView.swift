import SwiftUI

/// 首页负责承接“登录成功后的第一屏”。
/// 它不直接进入题目，而是先让用户看到学习状态、快捷入口和继续练习入口。
/// 这种结构比“登录后直接跳单题页”更适合题型丰富的做题应用。
///
/// 从信息架构角度看，这个页面承担的是“学习控制台”的角色：
/// 1. 先告诉用户现在是谁、学得怎么样
/// 2. 再提供进入不同练习模式的快捷入口
/// 3. 再展示课程进度和继续学习入口
///
/// 这种先总览、再行动的结构，比一上来直接塞题目更适合长期使用。
struct HomeView: View {
    /// 当前已登录用户。
    /// 首页之所以需要它，是因为欢迎语和个人学习空间都依赖用户身份。
    /// 现在只用了 `nickname`，后面也可以扩展头像、打卡天数、学习等级等字段。
    let currentUser: LoginUser

    /// 题库服务用于在首页直接展示练习相关概览数据。
    /// 这样练习能力即使不单独放一个 tab，也能在首页完整承接。
    private let questionBankService = QuestionBankService()

    /// 首页的快捷入口数据。
    /// 当前先写成本地静态数组，主要目的是先把信息结构和布局搭起来。
    /// 等后面接真实用户数据或配置接口时，可以把这里替换成动态数据源。
    private let shortcuts: [HomeShortcut] = [
        HomeShortcut(title: "开始练习", subtitle: "进入练习配置，选择顺序或随机模式", symbolName: "list.number", destination: .practiceSetup),
        HomeShortcut(title: "随机检测", subtitle: "快速抽题，检查近期掌握情况", symbolName: "shuffle", destination: .practiceSetup),
        HomeShortcut(title: "模拟测试", subtitle: "按考试节奏持续训练答题状态", symbolName: "timer", destination: .practiceSetup),
        HomeShortcut(title: "错题复习", subtitle: "进入错题、收藏和解析回顾区域", symbolName: "arrow.counterclockwise", destination: .review)
    ]

    /// 当前已加载题库。
    /// 这里的数据来自本地 JSON 题库服务。
    /// 首页本身不直接解析 JSON，而是只接收已经整理好的题目数组，
    /// 这样页面职责会更单一。
    @State private var questions: [QuestionItem] = []

    /// 题库加载失败时的提示。
    /// 如果本地文件丢失、结构不匹配、解析失败，都统一走这个提示。
    @State private var questionLoadError = ""

    /// 首页主体使用 `NavigationStack + ScrollView`。
    /// 这是因为首页内容较多，未来还可能继续增加模块，
    /// 用滚动布局比硬塞进一个固定屏幕更稳妥。
    ///
    /// 这里的组合可以这样理解：
    /// - `NavigationStack`：负责页面标题和未来的页面跳转能力
    /// - `ScrollView`：负责让整页内容可以滚动
    /// - `VStack`：负责把多个区块按从上到下的顺序排起来
    var body: some View {
        NavigationStack {
            /// `NavigationStack` 是 SwiftUI 里比较新的导航容器。
            /// 如果后面首页的“继续答题”或“快捷入口”要进入二级页面，
            /// 通常都会依赖它来管理导航路径。
            ScrollView(showsIndicators: false) {
                /// `VStack` 是垂直布局容器。
                /// 首页现在有 4 个主要区块，所以非常适合使用垂直堆叠来组织。
                ///
                /// 这里现在其实已经不止 4 个区块了：
                /// - 自定义顶部栏
                /// - 欢迎卡片
                /// - 练习概览
                /// - 快捷入口
                /// - 学习进度
                /// - 继续练习
                ///
                /// 但它们仍然都属于“从上到下的信息区块”，因此 `VStack` 仍然是最自然的容器。
                ///
                topBar
                VStack(alignment: .leading, spacing: 20) {
                    welcomeCard
                    practiceSummarySection
                    shortcutGrid
                    progressSection
                    continueSection
                }
                /// 给整页内容统一增加内边距，避免贴边。
                .padding(20)
                /// 紫色调试边框用于观察“整个首页内容栈”的实际边界。
                /// 当你在调试滚动内容和外层安全区关系时，这一层最值得先看。
                .debugBorder(.purple, lineWidth: 2)
            }
            /// 首页顶部已经改成自定义头部栏，因此隐藏系统导航栏。
            /// 这样图标、应用名和功能按钮都由我们自己控制。
            .toolbar(.hidden, for: .navigationBar)
            /// `.task` 会在视图出现时触发异步或初始化任务。
            /// 这里不需要用户手动点按钮，首页一出现就应该尝试把题库概览加载出来。
            .task {
                loadQuestions()
            }
        }
    }
}

private extension HomeView {
    /// 自定义顶部栏。
    /// 这块替代系统导航栏，专门承载首页需要的品牌信息和快捷操作。
    ///
    /// 按你当前的要求，这里不放中间欢迎语，只采用：
    /// - 左边：应用图标 + 应用名
    /// - 右边：搜索、签到、更多功能
    var topBar: some View {
        HStack(alignment: .center, spacing: 16) {
            HStack(spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [Color.blue, Color.cyan],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )

                    Image(systemName: "book.pages.fill")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundStyle(.white)
                }
                .frame(width: 44, height: 44)

                VStack(alignment: .leading, spacing: 2) {
                    Text("学练汇通")
                        .font(.system(size: 24, weight: .bold, design: .rounded))

                    Text("学习 · 练习 · 交流")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(.secondary)
                }
            }

            Spacer()

            HStack(spacing: 10) {
                topBarAction(icon: "magnifyingglass")
                topBarAction(icon: "checkmark.seal.fill", accent: .orange)
                topBarAction(icon: "slider.horizontal.3")
            }
        }
        .debugBorder(.indigo, lineWidth: 2)
    }

    /// 欢迎卡片承担两件事：
    /// 1. 告诉用户“你已进入个人学习空间”
    /// 2. 用几个快速数字展示学习概览
    ///
    /// 这一块放在首页最上方，是因为它既有欢迎感，又能快速建立页面主视觉。
    var welcomeCard: some View {
        /// `VStack(alignment: .leading)` 让里面的文本和统计卡片整体左对齐，
        /// 更符合阅读习惯，也更适合信息型界面。
        VStack(alignment: .leading, spacing: 12) {
            /// 动态插入当前登录用户的昵称。
            /// `\(currentUser.nickname)` 是 Swift 字符串插值的写法。
            Text("你好，\(currentUser.nickname)")
                .font(.system(size: 28, weight: .bold, design: .rounded))

            /// 次级说明文字用于告诉用户当前建议行为。
            /// 这种“下一步建议”对学习类应用很重要，可以减少用户犹豫。
            Text("今天继续把计算机知识点练扎实。建议先做 20 题，再回顾错题。")
                .font(.system(size: 15, weight: .medium))
                .foregroundStyle(.secondary)

            /// `HStack` 用来横向摆放 3 个统计胶囊卡。
            /// 这样用户一眼就能看到几个关键指标。
            HStack(spacing: 12) {
                statBadge(title: "今日目标", value: "20 题")
                statBadge(title: "已完成", value: "8 题")
                statBadge(title: "正确率", value: "87%")
            }
        }
        .padding(20)
        /// `frame(maxWidth: .infinity, alignment: .leading)` 的作用是：
        /// 让卡片尽量占满横向空间，同时内部内容仍保持左对齐。
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            /// 这里用渐变背景而不是纯色，是为了让首页首卡更有层次。
            LinearGradient(
                colors: [Color.blue.opacity(0.30), Color.cyan.opacity(0.12)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            ),
            /// `in:` 表示把背景裁切到一个指定形状里。
            /// 这里使用圆角矩形，让卡片看起来更像常见的移动端信息卡片。
            in: RoundedRectangle(cornerRadius: 24, style: .continuous)
        )
        .debugBorder(.orange, lineWidth: 2)
    }

    /// 首页中的练习概览区。
    /// 原本“练习 tab”中的题库状态信息被迁移到这里，让首页同时承担学习总览和练习入口中心。
    ///
    /// 这个区块的产品作用是：
    /// 1. 告诉用户当前题库是否已经准备好
    /// 2. 告诉用户当前版本到底支持哪些题型
    /// 3. 在出错时，第一时间给出反馈
    var practiceSummarySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionTitle("练习中心")

            /// `LabeledContent` 很适合这种“左标签、右内容”的信息展示。
            /// 它比手写 `HStack + Spacer` 更语义化。
            VStack(alignment: .leading, spacing: 10) {
                LabeledContent("当前题数", value: "\(questions.count)")
                LabeledContent("已支持题型", value: "单选题、判断题")

                /// 当题库加载失败时，只在这里显示错误。
                /// 这样页面其他区块不会被错误状态打乱。
                if !questionLoadError.isEmpty {
                    Text(questionLoadError)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(.red)
                }
            }
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        }
        /// 蓝色调试边框用于观察“练习中心区块”本身的边界。
        .debugBorder(.blue, lineWidth: 2)
    }

    /// 快捷入口区。
    /// 使用 `LazyVGrid` 是为了让卡片布局更容易适配不同屏幕宽度。
    ///
    /// 与 `VStack` 不同，网格更适合这种“多个入口、彼此权重接近”的场景。
    /// `Lazy` 的意思是按需创建内容，理论上对大数据量更友好。
    var shortcutGrid: some View {
        /// `GridItem(.adaptive(minimum: 150))` 的意思是：
        /// 每个网格项最小宽度 150，系统会根据可用宽度自动决定一行放几个。
        /// 这样 iPhone 和 iPad 上都能比较自然地适配。
        let columns = [GridItem(.adaptive(minimum: 150), spacing: 12)]

        return VStack(alignment: .leading, spacing: 12) {
            sectionTitle("快捷入口")

            /// `LazyVGrid` 会按照上面定义的列规则来摆放子视图。
            LazyVGrid(columns: columns, spacing: 12) {
                /// `ForEach(shortcuts)` 表示根据数据数组动态生成多张入口卡片。
                /// 这就是典型的数据驱动 UI：不是手写 4 张卡，而是让数据决定卡片数量和内容。
                ForEach(shortcuts) { shortcut in
                    shortcutDestinationView(for: shortcut)
                }
            }
        }
        /// 绿色调试边框用于观察“整个快捷入口区块”的边界，
        /// 而不是某一张卡片自己的边界。
        .debugBorder(.green, lineWidth: 2)
    }

    /// 学习进度区用于展示不同课程或章节的完成情况。
    /// 未来如果接入真实题库统计，这里很适合展示按课程聚合后的进度。
    ///
    /// 现在这部分先用静态数据，目的是先把“学习进度应该如何展示”这件事确定下来。
    var progressSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionTitle("学习进度")

            /// 这里继续用 `VStack` 纵向堆叠多条课程进度。
            /// 每一条都由统一的 `progressRow(...)` 渲染，方便后续复用。
            VStack(spacing: 12) {
                progressRow(title: "计算机网络", detail: "应用层 · 已完成 32/80 题", value: 0.40)
                progressRow(title: "操作系统", detail: "进程管理 · 已完成 14/60 题", value: 0.23)
                progressRow(title: "数据结构", detail: "线性表 · 已完成 21/40 题", value: 0.52)
            }
        }
        /// 黄色调试边框帮助你观察整个进度区是否和上下区块保持一致间距。
        .debugBorder(.yellow, lineWidth: 2)
    }

    /// 继续练习区让用户快速回到上次中断的位置。
    /// 做题类应用里，这类“恢复上下文”的入口非常重要。
    ///
    /// 用户很多时候并不是每次都从头开始，所以这个模块能明显减少重复操作成本。
    var continueSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionTitle("继续上次练习")

            /// 这里的内部卡片结构很简单：
            /// 上面两行说明当前进度，下面一个主按钮负责恢复练习。
            VStack(alignment: .leading, spacing: 10) {
                Text("上次做到：计算机网络 / 应用层 / 单选题")
                    .font(.system(size: 17, weight: .semibold))

                Text("当前进度：第 12 题，共 30 题")
                    .foregroundStyle(.secondary)

                /// 当前先做一个静态按钮占位。
                /// 后面接练习详情页时，可以在这里导航到指定题目索引。
                NavigationLink("继续答题") {
                    /// 当前先跳到练习配置页，目的是先把导航链路打通。
                    /// 以后如果有“继续上次做到第 N 题”的真实能力，
                    /// 这里可以改成直接跳到具体的练习会话页面。
                    PracticeSetupView()
                }
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(.white)
                .padding(.horizontal, 18)
                .padding(.vertical, 12)
                /// `Capsule()` 是胶囊形按钮底。
                /// 它比普通圆角矩形更像一个强调型主操作按钮。
                .background(Color.blue, in: Capsule())
            }
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        }
        /// 粉色调试边框用于观察“继续练习”这块卡片和其它模块之间的垂直关系。
        .debugBorder(.pink, lineWidth: 2)
    }

    /// 小型统计胶囊卡。
    /// 把它提成方法后，欢迎卡里的三个指标就能复用同一套样式。
    ///
    /// 这种提炼方式的好处是：
    /// 1. 结构更清晰
    /// 2. 样式更统一
    /// 3. 后面如果要加第四个指标，几乎不需要复制代码
    func statBadge(title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(.secondary)

            Text(value)
                .font(.system(size: 18, weight: .bold))
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background(Color.white.opacity(0.75), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        /// 红色调试边框针对的是每一个小统计胶囊卡。
        /// 这样你可以单独看它们的实际占位，而不是只看欢迎卡片整体。
        .debugBorder(.red, lineWidth: 2)
    }

    /// 顶部栏右侧的小按钮。
    /// 当前先提供视觉与点击区域，后续可以分别接入搜索、签到和更多功能。
    func topBarAction(icon: String, accent: Color = .blue) -> some View {
        Button {
        } label: {
            ZStack {
                Circle()
                    .fill(accent.opacity(0.12))

                Image(systemName: icon)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(accent)
            }
            .frame(width: 40, height: 40)
        }
        .buttonStyle(.plain)
    }

    /// 通用分区标题样式。
    /// 首页里“快捷入口”“学习进度”“继续上次练习”都用同一套标题样式。
    func sectionTitle(_ title: String) -> some View {
        Text(title)
            .font(.system(size: 22, weight: .bold, design: .rounded))
    }

    /// 单行进度组件。
    /// 参数化后可以用同一个组件渲染不同学科或章节的学习进度。
    ///
    /// 这里把 `title`、`detail`、`value` 作为参数传入，说明这个组件是“可配置的”：
    /// - `title`：主标题，比如课程名
    /// - `detail`：补充说明，比如章节和完成数量
    /// - `value`：进度值，范围通常在 0 到 1 之间
    func progressRow(title: String, detail: String, value: Double) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            /// 上面这一行用 `HStack` 做“左标题 + 右百分比”的常见信息布局。
            HStack {
                Text(title)
                    .font(.system(size: 17, weight: .semibold))
                Spacer()

                /// `Int(value * 100)` 是把 0.40 这种进度值转成 40%。
                Text("\(Int(value * 100))%")
                    .foregroundStyle(.secondary)
            }

            Text(detail)
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(.secondary)

            /// `ProgressView(value:)` 是系统自带进度条控件。
            /// 当传入 0 到 1 的值时，会自动用线性进度条显示完成比例。
            ProgressView(value: value)
                .tint(.blue)
        }
        .padding(16)
        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        /// 青色调试边框只包住单条进度行。
        /// 当你觉得某一行高度不一致时，就可以直接看这一层。
        .debugBorder(.teal, lineWidth: 2)
    }

    /// 根据入口目标生成对应导航。
    /// 这样首页卡片既能保留数据驱动结构，又能导航到不同的二级页面。
    ///
    /// 这里使用 `@ViewBuilder` 的原因是：
    /// 我们希望同一个函数里，根据不同的目标类型返回不同的 `NavigationLink`。
    @ViewBuilder
    func shortcutDestinationView(for shortcut: HomeShortcut) -> some View {
        switch shortcut.destination {
        case .practiceSetup:
            /// 进入练习配置页。
            NavigationLink {
                PracticeSetupView()
            } label: {
                shortcutCard(for: shortcut)
            }
            .buttonStyle(.plain)
        case .review:
            /// 进入复习页。
            NavigationLink {
                ReviewView()
            } label: {
                shortcutCard(for: shortcut)
            }
            .buttonStyle(.plain)
        }
    }

    /// 单张首页快捷卡片。
    /// 这个函数只负责“卡片长什么样”，不负责“点击后去哪”。
    /// 跳转逻辑放在 `shortcutDestinationView(for:)` 中，能让职责更清楚。
    func shortcutCard(for shortcut: HomeShortcut) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            /// `shortcut.symbolName` 使用的是 SF Symbols 名称。
            /// 这类系统图标很适合原型阶段快速建立统一视觉语言。
            Image(systemName: shortcut.symbolName)
                .font(.system(size: 22, weight: .semibold))
                .foregroundStyle(.blue)

            Text(shortcut.title)
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(.primary)

            Text(shortcut.subtitle)
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(.secondary)
        }
        .padding(16)
        /// `minHeight` 用来保证不同文案长度的卡片整体高度尽量一致。
        /// 这样网格排版看起来会更整齐。
        .frame(maxWidth: .infinity, minHeight: 132, alignment: .topLeading)
        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        /// 棕色调试边框用于观察每一张快捷入口卡片自己的边界。
        .debugBorder(.brown, lineWidth: 2)
    }

    /// 读取本地题库，供首页练习概览展示。
    /// 这个方法通常会在首页首次出现时触发。
    ///
    /// 当前流程很简单：
    /// 1. 先清空旧错误
    /// 2. 调用题库服务读取本地 JSON
    /// 3. 成功则写入 `questions`
    /// 4. 失败则清空题目并记录错误提示
    func loadQuestions() {
        do {
            questionLoadError = ""
            questions = try questionBankService.loadQuestions()
        } catch {
            questions = []
            questionLoadError = "题库加载失败：\(error.localizedDescription)"
        }
    }
}

#Preview {
    HomeView(currentUser: LoginUser(token: "preview-token", userId: 1, nickname: "体验用户"))
        .debugBorder(.red, lineWidth: 2)
}
