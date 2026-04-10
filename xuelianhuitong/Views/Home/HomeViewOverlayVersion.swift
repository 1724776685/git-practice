import SwiftUI

/// 这是首页顶部栏的第二版实验实现。
/// 这个版本不会替换当前正在使用的 `HomeView`，
/// 而是单独放一个对比文件，方便你观察：
/// 1. 顶部栏不参与 `VStack` 正常排版
/// 2. 顶部栏通过 `overlay(alignment: .top)` 悬浮在内容之上
/// 3. 滚动内容自己给顶部预留空间，避免被顶部栏遮住
///
/// 这个版本更接近很多首页“品牌头部悬浮在滚动内容上方”的实现思路。
struct HomeViewOverlayVersion: View {
    let currentUser: LoginUser

    /// 题库服务用于演示首页概览数据如何继续工作。
    private let questionBankService = QuestionBankService()

    /// 首页快捷入口数据。
    private let shortcuts: [HomeShortcut] = [
        HomeShortcut(title: "开始练习", subtitle: "进入练习配置，选择顺序或随机模式", symbolName: "list.number", destination: .practiceSetup),
        HomeShortcut(title: "随机检测", subtitle: "快速抽题，检查近期掌握情况", symbolName: "shuffle", destination: .practiceSetup),
        HomeShortcut(title: "模拟测试", subtitle: "按考试节奏持续训练答题状态", symbolName: "timer", destination: .practiceSetup),
        HomeShortcut(title: "错题复习", subtitle: "进入错题、收藏和解析回顾区域", symbolName: "arrow.counterclockwise", destination: .review)
    ]

    @State private var questions: [QuestionItem] = []
    @State private var questionLoadError = ""
    @State private var scrollOffset: CGFloat = 0
    @State private var searchText = ""
    private let unreadMessageCount = 3

    var body: some View {
        GeometryReader { proxy in
            let topInset = proxy.safeAreaInsets.top

            NavigationStack {
                ZStack(alignment: .top) {
                    if scrollOffset <= 0 {
                        topSafeAreaBackground(topInset: topInset)
                    }
                    
                    ScrollView(showsIndicators: false) {
                        VStack(spacing: 0) {
                            welcomeCard
                                .padding(.top, 65)
                            VStack(alignment: .leading, spacing: 20) {
                                /// 这里专门预留一段透明空间给悬浮顶部栏。
                                /// 否则滚动内容会直接被顶部栏盖住。
                                practiceSummarySection
                                shortcutGrid
                                progressSection
                                continueSection
                            }
                            .padding(20)
                            .debugBorder(.purple, lineWidth: 1)
                        }
                        
                    }
                    .onScrollGeometryChange(for: CGFloat.self) { geometry in
                        geometry.contentOffset.y + geometry.contentInsets.top
                    } action: { _, newValue in
                        scrollOffset = newValue
                    }
                    .overlay(alignment: .top) {
                        ZStack(alignment: .topLeading) {
                            if scrollOffset > 0  {
                                Color.white
                                    .frame(height: topInset + 65)
                                    .ignoresSafeArea()
                            }
                            topBar
                        }
                    }
                }
                .toolbar(.hidden, for: .navigationBar)
                .task {
                    loadQuestions()
                }
            }
        }
    }
}

private extension HomeViewOverlayVersion {
    func topSafeAreaBackground(topInset: CGFloat) -> some View {
        LinearGradient(
            colors: [.blue.opacity(0.8), .blue.opacity(0.5)],
            startPoint: .top,
            endPoint: .bottom
        )
        .frame(height: topInset + 65)
        .ignoresSafeArea(edges: .top)
    }
}

private extension HomeViewOverlayVersion {
    /// overlay 方案下的自定义顶部栏。
    var topBar: some View {
        
        HStack(alignment: .top, spacing: 16) {
            HStack(spacing: 6) {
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
                .padding(.leading)

                Text("学练汇通")
                    .font(.system(size: 24, weight: .bold, design: .rounded))
                    .foregroundStyle(scrollOffset > 0 ? .black : .white)
            }
            .frame(height: 65, alignment: .center)

            topSearchField
                .padding(.top, 10)

            HStack(spacing: 5) {
                topBarAction(icon: "envelope.fill", title: "消息", badgeCount: unreadMessageCount)
                topBarAction(icon: "checkmark.seal.fill", title: "签到")
                topBarAction(icon: "slider.horizontal.3", title: "设置")
            }
            .frame(height: 56, alignment: .top)
        }
        .debugBorder(.red)
        
    }

    var topSearchField: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(scrollOffset > 0 ? .black : .white.opacity(0.9))

            TextField("搜索题目 / 知识点", text: $searchText)
                .textFieldStyle(.plain)
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(scrollOffset > 0 ? .black : .white)

            if !searchText.isEmpty {
                Button {
                    searchText = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(scrollOffset > 0 ? .black : .white.opacity(0.75))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 14)
        .frame(maxWidth: .infinity, minHeight: 38)
        .background(scrollOffset > 0 ? Color.black.opacity(0.1) : Color.white.opacity(0.18), in: Capsule())
        .debugBorder(.red)
    }

    var welcomeCard: some View {
        VStack(alignment: .center, spacing: 12) {
            Text("你好，\(currentUser.nickname)")
                .font(.system(size: 28, weight: .bold, design: .rounded))
                .debugBorder(.green)

            HStack(spacing: 12) {
                statBadge(title: "今日目标", value: "20 题")
                statBadge(title: "已完成", value: "8 题")
                statBadge(title: "正确率", value: "87%")
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity)
        .background(
            LinearGradient(
                colors: [Color.blue.opacity(0.50), Color.cyan.opacity(0.0)],
                startPoint: .top,
                endPoint: .bottom
            )
        )
        .debugBorder(.orange)
        
    }

    var practiceSummarySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionTitle("练习中心")

            VStack(alignment: .leading, spacing: 10) {
                LabeledContent("当前题数", value: "\(questions.count)")
                LabeledContent("已支持题型", value: "单选题、判断题")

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
        .debugBorder(.blue, lineWidth: 2)
    }

    var shortcutGrid: some View {
        let columns = [GridItem(.adaptive(minimum: 150), spacing: 12)]

        return VStack(alignment: .leading, spacing: 12) {
            sectionTitle("快捷入口")

            LazyVGrid(columns: columns, spacing: 12) {
                ForEach(shortcuts) { shortcut in
                    shortcutDestinationView(for: shortcut)
                }
            }
        }
        .debugBorder(.green, lineWidth: 2)
    }

    var progressSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionTitle("学习进度")

            VStack(spacing: 12) {
                progressRow(title: "计算机网络", detail: "应用层 · 已完成 32/80 题", value: 0.40)
                progressRow(title: "操作系统", detail: "进程管理 · 已完成 14/60 题", value: 0.23)
                progressRow(title: "数据结构", detail: "线性表 · 已完成 21/40 题", value: 0.52)
            }
        }
        .debugBorder(.yellow, lineWidth: 2)
    }

    var continueSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionTitle("继续上次练习")

            VStack(alignment: .leading, spacing: 10) {
                Text("上次做到：计算机网络 / 应用层 / 单选题")
                    .font(.system(size: 17, weight: .semibold))

                Text("当前进度：第 12 题，共 30 题")
                    .foregroundStyle(.secondary)

                NavigationLink("继续答题") {
                    PracticeSetupView()
                }
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(.white)
                .padding(.horizontal, 18)
                .padding(.vertical, 12)
                .background(Color.blue, in: Capsule())
            }
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        }
        .debugBorder(.pink, lineWidth: 2)
    }

    func topBarAction(icon: String, title: String, accent: Color = .blue, badgeCount: Int = 0) -> some View {
        Button {
        } label: {
            VStack(spacing: 1) {
                ZStack(alignment: .topTrailing) {
                    Image(systemName: icon)
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(scrollOffset > 0 ? .black.opacity(0.6) : .white)
                        .frame(width: 40, height: 40)

                    if badgeCount > 0 {
                        Text("\(min(badgeCount, 99))")
                            .font(.system(size: 9, weight: .bold))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 3)
                            .background(Color.red, in: Capsule())
                            .offset(x: 4, y: 2)
                    }
                }
                .debugBorder(.green)

                Text(title)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(scrollOffset > 0 ? .black.opacity(0.6) : .white)
            }
        }
        .buttonStyle(.plain)
    }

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
        .debugBorder(.red, lineWidth: 2)
    }

    func sectionTitle(_ title: String) -> some View {
        Text(title)
            .font(.system(size: 22, weight: .bold, design: .rounded))
    }

    func progressRow(title: String, detail: String, value: Double) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(title)
                    .font(.system(size: 17, weight: .semibold))
                Spacer()
                Text("\(Int(value * 100))%")
                    .foregroundStyle(.secondary)
            }

            Text(detail)
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(.secondary)

            ProgressView(value: value)
                .tint(.blue)
        }
        .padding(16)
        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .debugBorder(.teal, lineWidth: 2)
    }

    @ViewBuilder
    func shortcutDestinationView(for shortcut: HomeShortcut) -> some View {
        switch shortcut.destination {
        case .practiceSetup:
            NavigationLink {
                PracticeSetupView()
            } label: {
                shortcutCard(for: shortcut)
            }
            .buttonStyle(.plain)
        case .review:
            NavigationLink {
                ReviewView()
            } label: {
                shortcutCard(for: shortcut)
            }
            .buttonStyle(.plain)
        }
    }

    func shortcutCard(for shortcut: HomeShortcut) -> some View {
        VStack(alignment: .leading, spacing: 12) {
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
        .frame(maxWidth: .infinity, minHeight: 132, alignment: .topLeading)
        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .debugBorder(.brown, lineWidth: 2)
    }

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
    HomeViewOverlayVersion(
        currentUser: LoginUser(token: "preview-token", userId: 1, nickname: "体验用户")
    )
}
