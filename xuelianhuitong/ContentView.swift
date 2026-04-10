import SwiftUI

/// `ContentView` 现在不再承担“完整登录页”的职责，
/// 而是作为整个应用的根容器存在。
///
/// 在真实项目里，根容器通常负责：
/// 1. 判断当前用户是否已经登录
/// 2. 决定显示登录流程还是主功能流程
/// 3. 在不同主流程之间传递全局状态
///
/// 这样拆分后，登录页、首页、我的页面都能保持各自职责清晰，
/// 不会再把所有 UI 和逻辑都挤在一个文件里。
struct ContentView: View {
    /// 当前登录用户。
    /// 当它为 `nil` 时，表示用户还没有完成登录；
    /// 当它有值时，表示已经拿到了登录成功后的用户信息。
    @State private var currentUser: LoginUser?

    /// 根视图本身不关心登录页内部长什么样，也不关心主页面每个 tab 具体怎么实现。
    /// 它只关心一件事：当前应该显示哪一条主流程。
    var body: some View {
        Group {
            if let currentUser {
                /// 登录成功后，切换到主应用框架。
                /// 这里会进入底部 `TabView`，承载首页、练习、复习、我的等主功能。
                MainTabView(
                    currentUser: currentUser,
                    onLogout: handleLogout
                )
            } else {
                /// 未登录时，显示独立的登录页。
                /// 登录页只负责采集账号密码和执行登录动作，
                /// 成功后通过闭包把用户信息回传给根容器。
                LoginView(onLoginSuccess: handleLoginSuccess)
            }
        }
    }
}

private extension ContentView {
    /// 登录成功后的统一入口。
    /// 未来如果要在这里接入：
    /// 1. 保存 token
    /// 2. 写入本地登录态
    /// 3. 拉取用户资料
    /// 都可以继续扩展这个方法。
    func handleLoginSuccess(user: LoginUser) {
        /// 一旦根视图里的 `@State` 改变，SwiftUI 会重新计算 `body`，
        /// 界面自然就会从登录页切换到主功能区，不需要手写跳转栈。
        currentUser = user
    }

    /// 退出登录时清空当前用户信息。
    /// 根容器状态变化后，界面会自动从主功能页切回登录页。
    func handleLogout() {
        /// 这里先做最小实现：退出时直接清空用户。
        /// 以后如果要接入本地持久化，可以在这里额外清理 token、缓存和用户偏好。
        currentUser = nil
    }
}

#Preview {
    ContentView()
}
