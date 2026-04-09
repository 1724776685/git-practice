import SwiftUI

/// `MainTabView` 是登录后主功能区的统一入口。
/// 真实项目里，底部标签栏通常用来承载应用最高层级的几个核心模块。
/// 当前版本先落地：
/// 1. 首页
/// 2. 发现
/// 3. 我的
///
/// 这里没有继续使用系统 `TabView` 的默认底栏样式，而是自己手写了一个自定义底栏。
/// 这么做的原因是：
/// 1. 系统 TabBar 的样式和布局受系统控制较多，调到“完全贴底”时不够直接
/// 2. 你现在希望底栏忽略底部安全区，直接压到屏幕最下方
/// 3. 后面如果要做更强的视觉定制，比如中间凸起按钮、特殊选中态，也更方便扩展
struct MainTabView: View {
    /// 登录后的当前用户。
    /// 这里先只传给需要显示用户信息的页面，后续如果全局依赖变多，
    /// 可以考虑上升成共享状态对象。
    let currentUser: LoginUser
    /// 退出登录动作由根容器传入。
    /// `MainTabView` 不自己决定退出后跳哪，而是把事件抛给上层。
    let onLogout: () -> Void

    /// 当前被选中的底部 tab。
    /// 虽然当前已经不用系统 `TabView(selection:)`，但思路仍然一样：
    /// `selectedTab` 表示当前用户正在看哪个一级页面。
    ///
    /// 当这个 `@State` 变化时：
    /// 1. `contentView` 会切换成对应页面
    /// 2. 底栏按钮的高亮状态也会一起变化
    @State private var selectedTab: AppTab = .home

    /// `body` 现在改成最直接的 `VStack` 结构。
    /// 它表达的是非常明确的上下关系：
    /// 1. 上面是主内容
    /// 2. 下面是底栏
    ///
    /// 这种写法的优点是布局关系最清楚，调试时最容易判断到底是谁占了空间。
    var body: some View {
        VStack(spacing: 0) {
            /// 红色调试边框用来观察“主内容层”的边界。
            /// 在 `VStack` 中，这一层会占据上半部分可用空间。
            contentView
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .debugBorder(.red, lineWidth: 2)

            /// 蓝色调试边框用来观察“底栏总容器”的真实边界。
            /// 这层位于 `VStack` 最底部，并单独忽略底部安全区。
            customTabBarContainer
        }
    }
}

private extension MainTabView {
    /// 根据当前选中的 tab 切换页面内容。
    ///
    /// `@ViewBuilder` 的作用是允许我们在一个计算属性里根据条件返回不同的 View。
    /// 它类似一个“视图工厂”：
    /// - 选中首页时，返回 `HomeView`
    /// - 选中发现时，返回 `DiscoverView`
    /// - 选中我的时，返回 `ProfileView`
    @ViewBuilder
    var contentView: some View {
        switch selectedTab {
        case .home:
            HomeView(currentUser: currentUser)
        case .discover:
            DiscoverView()
        case .profile:
            ProfileView(currentUser: currentUser, onLogout: onLogout)
        }
    }

    /// 底栏总容器。
    /// 它的职责是把“顶部细分割线 + 底栏内容 + 底部安全区背景”作为一个整体压到最底部。
    ///
    /// 这里专门再套一层容器，而不是直接给 `HStack` 加背景，原因有两个：
    /// 1. 我们想把“顶部细线”和“底栏内容”视作一个整体
    /// 2. 我们想让整个整体忽略底部安全区，而不只是背景颜色忽略
    var customTabBarContainer: some View {
        VStack(spacing: 0) {
            /// 这一条 1pt 的细线充当顶部边界。
            /// 视觉上它比粗阴影更克制，适合你现在要的“纯色背景 + 细分割线”风格。
            Rectangle()
                .fill(Color.black.opacity(0.06))
                .frame(height: 1)

            customTabBar
        }
        .frame(maxWidth: .infinity)
        /// 背景色单独挂在总容器上，这样细线和按钮区共享同一块底栏底色。
        .background(Color(.systemBackground))
        .shadow(color: Color.black.opacity(0.08), radius: 10, x: 0, y: -2)
        /// 这里是关键：
        /// 不只是背景忽略安全区，而是整个底栏容器都忽略底部安全区。
        /// 这样蓝框和底栏内容都会整体压到屏幕最底部。
        .debugBorder(.blue)
    }

    /// 自定义 TabBar 内容区。
    /// 这里只负责摆放三个 tabItem，本身不再承担安全区背景拉伸职责。
    ///
    /// 绿色调试边框用于观察真正放按钮的那一层。
    /// 如果你看到蓝框到底了，但绿框还悬空，说明是这个 `HStack` 自己的内边距还太大。
    var customTabBar: some View {
        HStack(spacing: 24) {
            tabItem(title: "首页", systemImage: "house.fill", tab: .home)
            tabItem(title: "发现", systemImage: "safari.fill", tab: .discover)
            tabItem(title: "我的", systemImage: "person.crop.circle.fill", tab: .profile)
        }
        /// 左右内边距决定三个按钮不要贴边。
        .padding(.horizontal, 24)
        /// 顶部内边距控制按钮距离上方分割线的距离。
        .padding(.top, 2)
        /// 这里不再使用较大的底部内边距。
        /// 原因是内边距会把按钮内容重新顶离屏幕底部。
        .padding(.bottom, 0)
        .frame(maxWidth: .infinity)
        /// `ignoresSafeArea` 只能让这层内容“允许进入底部安全区”，
        /// 但不会自动改变它在容器里的摆放位置。
        /// 所以这里再配合一个轻微的 `offset`，把真正的图标和标题整体向下压。
        .debugBorder(.green, lineWidth: 2)
    }

    /// 单个 Tab 按钮。
    ///
    /// 每个按钮本质上是：
    /// 1. 点击时切换 `selectedTab`
    /// 2. 根据当前是否选中，改变前景色
    /// 3. 垂直排布图标和文字
    func tabItem(title: String, systemImage: String, tab: AppTab) -> some View {
        Button {
            /// 点击某个 tab 后，直接更新当前选中项。
            /// SwiftUI 会据此重新渲染页面内容和按钮高亮状态。
            selectedTab = tab
        } label: {
            /// 图标和标题用 `VStack` 竖直排列，这和系统 TabBar 的布局方式一致。
            VStack(spacing: 0) {
                Image(systemName: systemImage)
                    .font(.system(size: 25, weight: .semibold))
                Text(title)
                    .font(.system(size: 12, weight: .semibold))
            }
            /// 选中时使用主色，未选中时使用次级灰色。
            .foregroundStyle(selectedTab == tab ? Color.primary : Color.secondary)
            /// 这里不再增加额外底部 padding，避免把内容重新顶离底部。
            .padding(.vertical, 0)
            /// 每个按钮平分整个底栏宽度，点击区域也会更稳定。
            .frame(maxWidth: .infinity)
        }
        /// `.plain` 去掉系统默认按钮外观，保留我们自定义的排版和颜色。
        .buttonStyle(.plain)
    }
}

#Preview {
    MainTabView(
        currentUser: LoginUser(token: "preview-token", userId: 1, nickname: "预览用户"),
        onLogout: {}
    )
}
