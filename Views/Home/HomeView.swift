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

    /// 首页的快捷入口数据。
    /// 当前先写成本地静态数组，主要目的是先把信息结构和布局搭起来。
    /// 等后面接真实用户数据或配置接口时，可以把这里替换成动态数据源。
    private let shortcuts: [HomeShortcut] = [
        HomeShortcut(title: "顺序练习", subtitle: "按章节稳步推进", symbolName: "list.number"),
        HomeShortcut(title: "随机练习", subtitle: "快速检查掌握情况", symbolName: "shuffle"),
        HomeShortcut(title: "模拟测试", subtitle: "按考试节奏答题", symbolName: "timer"),
        HomeShortcut(title: "错题重练", subtitle: "优先巩固薄弱点", symbolName: "arrow.counterclockwise")
    ]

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
                VStack(alignment: .leading, spacing: 20) {
                    welcomeCard
                    shortcutGrid
                    progressSection
                    continueSection
                }
                /// 给整页内容统一增加内边距，避免贴边。
                .padding(20)
            }
            /// 导航标题会显示在页面顶部导航栏区域。
            /// 这也是用户进入页面后理解当前位置的第一层提示。
            .navigationTitle("学习首页")
        }
    }
}

private extension HomeView {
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
                    VStack(alignment: .leading, spacing: 12) {
                        /// `shortcut.symbolName` 使用的是 SF Symbols 名称。
                        /// 这类系统图标很适合原型阶段快速建立统一视觉语言。
                        Image(systemName: shortcut.symbolName)
                            .font(.system(size: 22, weight: .semibold))
                            .foregroundStyle(.blue)

                        Text(shortcut.title)
                            .font(.system(size: 18, weight: .semibold))

                        Text(shortcut.subtitle)
                            .font(.system(size: 13, weight: .medium))
                            .foregroundStyle(.secondary)
                    }
                    .padding(16)
                    /// `minHeight` 用来保证不同文案长度的卡片整体高度尽量一致。
                    /// 这样网格排版看起来会更整齐。
                    .frame(maxWidth: .infinity, minHeight: 132, alignment: .topLeading)
                    .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                }
            }
        }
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
                Button("继续答题") {
                    /// 这里现在留空，表示“视觉和结构已经定好，但交互还没接业务”。
                    /// 这是原型阶段很常见的做法。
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
    }
}

#Preview {
    HomeView(currentUser: LoginUser(token: "preview-token", userId: 1, nickname: "体验用户"))
}
