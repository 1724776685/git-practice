import SwiftUI

/// `@main` 表示这个类型是应用程序入口。
/// 在 SwiftUI App 生命周期里，系统会从这里开始创建整个应用。
///
/// 你可以把这个文件理解成：
/// “告诉系统，这个 app 启动后先显示哪个根视图”。
@main
struct MyApp: App {
    /// `body` 用来描述应用包含哪些场景。
    /// 大多数 iPhone App 至少会有一个主窗口场景，所以这里使用 `WindowGroup`。
    var body: some Scene {
        WindowGroup {
            /// `ContentView` 是当前项目的根容器。
            /// 虽然名字叫 `ContentView`，但它现在承担的是“应用路由入口”的职责：
            /// 未登录显示登录页，已登录显示主界面。
            ContentView()
        }
    }
}
