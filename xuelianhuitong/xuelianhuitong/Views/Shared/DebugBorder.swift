import SwiftUI

/// 这个文件放通用调试工具，而不是业务页面。
/// 真实项目里，像“视图修饰器”“颜色主题”“通用按钮样式”这类可复用内容，
/// 一般都建议收敛到共享目录，避免多个页面各自拷贝一份。
///
/// 开发阶段用于快速观察布局边界的视图修饰器。
/// 真实项目里，这类调试工具通常会放到共享目录，
/// 这样登录页、首页、做题页都能复用，而不是每个文件各写一份。
struct DebugBorderModifier: ViewModifier {
    /// 调试边框颜色由外部传入，便于区分不同层级。
    let color: Color
    /// 调试边框线宽。
    let lineWidth: CGFloat
    /// `ViewModifier` 的核心就是 `body(content:)`。
    /// 这里的 `content` 就是“调用了 `.debugBorder(...)` 的原始视图”。
    /// 我们在它外面叠加一个圆角描边，就形成了可视化边界。
    func body(content: Content) -> some View {
        content.overlay(
            RoundedRectangle(cornerRadius: 0, style: .continuous)
                .stroke(color.opacity(0.8), style: StrokeStyle(lineWidth: lineWidth, dash: [6, 4]))
        )
    }
}

extension View {
    /// 给任意 SwiftUI 视图附加调试边框。
    /// 这个方法主要用于开发期间观察布局，
    /// 等正式版稳定后，可以统一替换成空实现或者直接删掉调用。
    func debugBorder(_ color: Color, lineWidth: CGFloat = 1) -> some View {
        /// 扩展 `View` 后，几乎所有 SwiftUI 组件都能直接调用这个方法。
        /// 这就是 SwiftUI 里“通过修饰器扩展能力”的典型写法。
        self
        //modifier(DebugBorderModifier(color: color, lineWidth: lineWidth))
    }
}
