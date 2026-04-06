import SwiftUI

/// `MainTabView` 是登录后主功能区的统一入口。
/// 真实项目里，底部标签栏通常用来承载应用最高层级的几个核心模块。
/// 当前版本先落地：
/// 1. 首页
/// 2. 练习
/// 3. 复习
/// 4. 我的
struct MainTabView: View {
    /// 登录后的当前用户。
    /// 这里先只传给需要显示用户信息的页面，后续如果全局依赖变多，
    /// 可以考虑上升成共享状态对象。
    let currentUser: LoginUser
    /// 退出登录动作由根容器传入。
    /// `MainTabView` 不自己决定退出后跳哪，而是把事件抛给上层。
    let onLogout: () -> Void

    /// 当前被选中的底部 tab。
    /// `TabView(selection:)` 会根据这个值高亮当前标签并显示对应页面。
    @State private var selectedTab: AppTab = .home

    var body: some View {
        TabView(selection: $selectedTab) {
            /// 首页负责展示学习概览和快捷入口。
            HomeView(currentUser: currentUser)
                .tabItem {
                    Label("首页", systemImage: "house.fill")
                }
                .tag(AppTab.home)

            /// 练习页负责承接具体做题入口和筛选入口。
            PracticeHubView()
                .tabItem {
                    Label("练习", systemImage: "square.and.pencil")
                }
                .tag(AppTab.practice)

            /// 复习页是错题、收藏、解析回顾等功能的聚合页。
            ReviewView()
                .tabItem {
                    Label("复习", systemImage: "bookmark.fill")
                }
                .tag(AppTab.review)

            /// 我的页面负责账户信息、学习记录和退出登录。
            ProfileView(currentUser: currentUser, onLogout: onLogout)
                .tabItem {
                    Label("我的", systemImage: "person.crop.circle.fill")
                }
                .tag(AppTab.profile)
        }
    }
}

#Preview {
    MainTabView(
        currentUser: LoginUser(token: "preview-token", userId: 1, nickname: "预览用户"),
        onLogout: {}
    )
}
