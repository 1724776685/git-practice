import SwiftUI

/// `SwiftUI` 是 Apple 提供的声明式 UI 框架。
/// 所谓“声明式”，就是我们更多是在描述“界面在某种状态下应该长什么样”，
/// 而不是像旧式 UIKit 一样，手动创建控件、设置 frame、再自己维护刷新时机。
/// 当 `@State` 中的数据发生变化时，SwiftUI 会自动重新计算 `body`，刷新界面。

/// 登录流程的阶段状态。
/// 这里使用枚举而不是多个布尔值，比如：
/// `isLoading = true`、`isLoginSuccess = false`
/// 这种写法在状态稍微复杂后很容易出现冲突。
///
/// 枚举可以明确规定：当前登录流程只能处于这 3 种情况之一。
/// 这样按钮文案、颜色、是否可点击都可以围绕同一个状态来判断。
private enum LoginState {
    case idle
    case loading
    case success
}

/// 开发阶段用于快速观察布局边界的视图修饰器。
/// `ViewModifier` 是 SwiftUI 中一个很常见的扩展点，
/// 它的作用是把一组重复的视图修饰逻辑封装起来，方便复用。
///
/// 这里我们把“给 view 加一个虚线边框”的逻辑封装成修饰器，
/// 这样任何视图只要调用 `.debugBorder(.red)` 就能显示调试边框。
private struct DebugBorderModifier: ViewModifier {
    /// 调试边框的颜色由外部传入，方便区分不同区域。
    let color: Color
    
    /// `body(content:)` 是 `ViewModifier` 的核心方法。
    /// `content` 表示“被修饰之前的原始视图”，
    /// 你可以理解成把外部的 view 传进来，然后在这里继续包一层效果。
    ///
    /// 这里使用 `overlay`，表示在原视图上面叠加一层内容。
    /// 叠加的是一个圆角矩形描边，所以看起来就像给 view 画了一圈边框。
    func body(content: Content) -> some View {
        content.overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .stroke(color.opacity(0.8), style: StrokeStyle(lineWidth: 1, dash: [6, 4]))
        )
    }
}

private extension View {
    /// 为任意 SwiftUI 视图添加开发阶段的调试边框。
    ///
    /// `View` 是绝大多数 SwiftUI 组件共同遵守的协议，
    /// 所以给 `View` 写扩展后，`Text`、`VStack`、`Button` 等都能直接调用。
    ///
    /// 这是一种很常见的 SwiftUI 写法：
    /// 把重复样式封装成一个自定义修饰器，提升可读性。
    func debugBorder(_ color: Color) -> some View {
        modifier(DebugBorderModifier(color: color))
    }
}

struct ContentView: View {
    /// 登录服务实例。
    /// 目前它内部用的是本地模拟实现，但对界面来说调用方式已经和真实接口一致。
    private let loginService = LoginService()

    /// 用户输入的账号。
    /// `@State` 表示这份数据由当前 view 自己持有和管理。
    /// 当 `username` 改变时，依赖它的界面会自动刷新。
    @State private var username = ""

    /// 用户输入的密码。
    /// 同样使用 `@State`，因为它是界面的可变输入数据。
    @State private var password = ""

    /// 控制密码是否明文显示。
    /// `false` 时使用 `SecureField`，输入内容会被系统隐藏。
    /// `true` 时使用普通 `TextField`，方便开发或用户检查输入。
    @State private var isShowingPassword = false

    /// 当前登录流程所处的状态。
    /// 这个状态会影响：
    /// 1. 登录按钮标题
    /// 2. 登录按钮颜色
    /// 3. 是否显示成功提示
    /// 4. 是否禁用按钮避免重复点击
    @State private var loginState: LoginState = .idle

    /// 输入校验失败时展示给用户的提示语。
    /// 比如账号太短、密码太短、密码错误等情况，都统一写到这里。
    @State private var errorMessage = ""

    /// `body` 是 SwiftUI 视图的入口。
    /// 你可以把它理解成“这个页面最终长什么样”。
    ///
    /// SwiftUI 中很多界面都是通过容器嵌套出来的：
    /// `ZStack` 负责层叠，
    /// `VStack` 负责垂直排列，
    /// `HStack` 负责水平排列。
    var body: some View {
        ZStack {
            /// `ZStack` 中先放背景，再放前景内容，
            /// 这样滚动内容会显示在渐变背景上方。
            backgroundView

            /// `ScrollView` 让内容在小屏设备上也能上下滚动，
            /// 否则当输入框、按钮内容较多时，可能会被屏幕裁掉。
            ScrollView(showsIndicators: false) {
                VStack(spacing: 24) {
                    headerView
                    loginCard
                }
                /// 给整体内容增加左右和上下内边距，
                /// 让界面不要紧贴屏幕边缘。
                .padding(.horizontal, 24)
                .padding(.vertical, 36)
            }
        }
        /// 当 `loginState` 变化时，为相关界面变化添加一个短动画，
        /// 比如按钮颜色切换、成功提示出现时会更自然。
        .animation(.easeInOut(duration: 0.2), value: loginState)

        /// 当错误提示内容变化时，也使用同样的过渡动画。
        .animation(.easeInOut(duration: 0.2), value: errorMessage)
    }
}

private extension ContentView {
    /// 渐变背景负责建立登录页的主视觉层次。
    /// `LinearGradient` 表示线性渐变，
    /// 颜色会从 `startPoint` 方向过渡到 `endPoint`。
    var backgroundView: some View {
        LinearGradient(
            colors: [
                Color(red: 0.95, green: 0.97, blue: 1.0),
                Color(red: 0.84, green: 0.90, blue: 0.99),
                Color(red: 0.76, green: 0.85, blue: 0.98)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        /// 让背景延伸到安全区域之外，覆盖整个屏幕。
        /// 否则顶部刘海和底部 home indicator 区域可能还是默认背景色。
        .ignoresSafeArea()
        .debugBorder(.purple)
    }

    /// 顶部说明区域，用于传达应用定位和页面目的。
    /// 这里拆成单独的计算属性，可以让 `body` 更清晰，
    /// 不会把所有 UI 都堆在一个大块里。
    var headerView: some View {
        /// `VStack` 表示纵向排列，适合标题 + 副标题这种上下结构。
        VStack(alignment: .leading, spacing: 12) {
            Text("计算机做题助手")
                /// 这里使用系统字体并指定大小、粗细和圆角设计风格。
                /// `design: .rounded` 会让标题视觉上更柔和一点。
                .font(.system(size: 34, weight: .bold, design: .rounded))

                /// `foregroundStyle` 是 SwiftUI 中设置前景样式的方式，
                /// 对文字、图标都适用，比老式的 `foregroundColor` 更现代。
                .foregroundStyle(Color.primary)
                .debugBorder(.red)

            Text("先登录，再进入题库、练习和成绩统计。")
                .font(.system(size: 16, weight: .medium))
                .foregroundStyle(.secondary)
            
        }
        /// 让标题区域在可用宽度内尽量拉满，但内容左对齐。
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 12)
        .debugBorder(.orange)
    }

    /// 登录卡片集中承载输入控件、提示信息和操作按钮。
    /// 这种“卡片式容器”是移动端非常常见的布局形式。
    var loginCard: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("账号登录")
                .font(.system(size: 24, weight: .semibold, design: .rounded))

            /// 账号和密码输入框单独放进一个 `VStack`，
            /// 便于统一控制它们之间的垂直间距。
            VStack(spacing: 16) {
                usernameField
                passwordField
            }

            /// 只有存在错误消息时才显示这段文字。
            /// 这是 SwiftUI 中典型的条件渲染写法。
            if !errorMessage.isEmpty {
                Text(errorMessage)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(.red)
            }

            loginButton

            auxiliaryActions

            /// 登录成功后再额外显示一块成功提示。
            if loginState == .success {
                successBanner
            }
        }
        /// 卡片内容和边缘保持距离。
        .padding(24)

        /// `background(_:in:)` 表示把背景绘制在指定形状里。
        /// `.ultraThinMaterial` 是系统提供的毛玻璃材质效果。
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 28, style: .continuous))

        /// `overlay` 叠加一层半透明白色描边，让卡片轮廓更明显。
        .overlay(
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .stroke(Color.white.opacity(0.45), lineWidth: 1)
        )

        /// `shadow` 用于给卡片增加阴影，制造悬浮感。
        .shadow(color: .black.opacity(0.08), radius: 24, x: 0, y: 12)
        .debugBorder(.red)
    }

    /// 账号输入框。
    /// 这里把“标题 + 输入区域”封装成一个独立视图，
    /// 后面如果想复用到注册页，可以很方便拆出去。
    var usernameField: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("账号")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(.secondary)

            /// `HStack` 用来把图标和输入框横向排布。
            HStack(spacing: 12) {
                Image(systemName: "person.fill")
                    .foregroundStyle(Color.blue)

                /// `TextField` 是普通单行输入框。
                /// 第一个参数是占位提示文字，
                /// `text: $username` 里的 `$` 表示把 `username` 的绑定传进去。
                /// 绑定后，输入框内容和状态变量会双向同步。
                TextField("请输入用户名或手机号", text: $username)

                    /// 关闭自动首字母大写，避免账号被系统自动改写。
                    .textInputAutocapitalization(.never)

                    /// 关闭自动纠错，避免手机号、用户名被系统误判成拼写错误。
                    .autocorrectionDisabled()
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            /// 给输入区加一个白色圆角底板，让输入区域更清晰。
            .background(Color.white.opacity(0.92), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
        .debugBorder(.blue)
    }

    /// 密码输入区支持明文和密文两种展示形式。
    /// 这里比账号输入框多了一个“眼睛按钮”来切换显示模式。
    var passwordField: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("密码")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(.secondary)

            HStack(spacing: 12) {
                Image(systemName: "lock.fill")
                    .foregroundStyle(Color.blue)

                /// `Group` 本身不会产生新的布局层级，
                /// 但可以让我们把条件分支包起来，保持代码结构清晰。
                Group {
                    if isShowingPassword {
                        /// 明文模式使用普通文本输入框。
                        TextField("请输入密码", text: $password)
                    } else {
                        /// 密文模式使用安全输入框，系统会自动隐藏字符。
                        SecureField("请输入密码", text: $password)
                    }
                }
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()

                /// 眼睛按钮只负责切换状态，
                /// 一旦 `isShowingPassword` 改变，SwiftUI 会自动切换输入框类型。
                Button {
                    isShowingPassword.toggle()
                } label: {
                    Image(systemName: isShowingPassword ? "eye.slash.fill" : "eye.fill")
                        /// 两个 SF Symbol 的默认包围盒略有差异。
                        /// 这里给图标固定字号和显示区域，避免切换时撑动输入框高度。
                        .font(.system(size: 18, weight: .semibold))
                        .frame(width: 24, height: 24)
                        .foregroundStyle(.secondary)
                }

                /// `.plain` 表示使用更朴素的按钮样式，
                /// 避免系统默认按钮外观影响输入区布局。
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(Color.white.opacity(0.92), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
        .debugBorder(.green)
    }

    /// 登录按钮会根据状态自动切换标题、颜色和可交互性。
    /// 在 SwiftUI 中，按钮通常由“行为 + 外观”两部分组成：
    /// 1. `Button {}` 里写点击后的动作
    /// 2. `label: {}` 里写按钮长什么样
    var loginButton: some View {
        Button {
            handleLogin()
        } label: {
            HStack {
                Spacer()

                if loginState == .loading {
                    /// `ProgressView` 是系统提供的加载指示器。
                    ProgressView()
                        .tint(.white)
                } else {
                    Text(loginButtonTitle)
                        .font(.system(size: 17, weight: .semibold))
                }

                Spacer()
            }
            .foregroundStyle(.white)
            .padding(.vertical, 16)
            .background(buttonBackgroundColor, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        }

        /// 当输入不完整或正在请求中时，禁用按钮。
        .disabled(isLoginButtonDisabled)

        /// 禁用时顺便降低透明度，让状态更容易被用户感知。
        .opacity(isLoginButtonDisabled ? 0.65 : 1)
        .debugBorder(.pink)
    }

    /// 辅助操作先做静态入口，后续可以接注册和找回密码页面。
    /// 使用 `HStack` 把两个按钮放在一行，中间用 `Spacer()` 推开。
    var auxiliaryActions: some View {
        HStack {
            Button("注册账号") {
                showUnsupportedActionMessage("注册功能将在下一步接入。")
            }

            Spacer()

            Button("忘记密码") {
                showUnsupportedActionMessage("找回密码功能将在下一步接入。")
            }
        }
        .font(.system(size: 14, weight: .medium))
        .foregroundStyle(Color.blue)
        .debugBorder(.teal)
    }

    /// 登录成功后展示明确反馈，便于后续无缝接入页面跳转。
    /// 这块目前只是提示条，下一步可以替换成页面跳转或全屏切换。
    var successBanner: some View {
        HStack(spacing: 12) {
            Image(systemName: "checkmark.circle.fill")
                .foregroundStyle(.green)

            Text("登录成功，下一步可以进入题库首页。")
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(.green)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.green.opacity(0.12), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .debugBorder(.yellow)
    }

    /// 根据状态返回按钮标题。
    /// 把这类逻辑提取出来后，视图层只管展示结果，
    /// 不需要在按钮内部写很多 `if else`。
    var loginButtonTitle: String {
        switch loginState {
        case .idle:
            return "立即登录"
        case .loading:
            return "登录中..."
        case .success:
            return "已登录"
        }
    }

    /// 统一管理按钮颜色。
    /// 当前是简单的状态色映射，后续如果做主题系统，也只需要改这里。
    var buttonBackgroundColor: Color {
        switch loginState {
        case .success:
            return .green
        case .idle, .loading:
            return .blue
        }
    }

    /// 输入不完整或正在登录时禁止重复触发登录。
    /// 这里用计算属性而不是在按钮里直接写一长串判断，
    /// 代码会更容易阅读和维护。
    var isLoginButtonDisabled: Bool {
        username.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ||
        password.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ||
        loginState == .loading
    }

    /// 执行登录逻辑。
    /// 当前流程分成三步：
    /// 1. 先清空旧错误
    /// 2. 做本地输入校验
    /// 3. 调用登录服务，再根据结果更新界面
    func handleLogin() {
        /// 用户再次点击登录时，先移除之前的错误提示。
        errorMessage = ""

        /// 去掉首尾空格，避免用户误输入空格导致校验异常。
        let trimmedUsername = username.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedPassword = password.trimmingCharacters(in: .whitespacesAndNewlines)

        /// `guard` 常用于“前置条件不满足就提前退出”的场景。
        /// 这样可以避免后面出现很多层嵌套。
        guard trimmedUsername.count >= 3 else {
            errorMessage = "账号长度不能少于 3 位。"
            loginState = .idle
            return
        }

        guard trimmedPassword.count >= 6 else {
            errorMessage = "密码长度不能少于 6 位。"
            loginState = .idle
            return
        }

        /// 输入通过后，把页面状态切到加载中。
        loginState = .loading

        /// `Task` 会开启一个异步任务。
        /// 因为登录服务是 `async` 方法，所以需要放在异步上下文中调用。
        Task {
            do {
                /// 这里调用的是标准接口层方法。
                /// 当前虽然是 mock，但调用姿势已经和真实项目一致。
                let response = try await loginService.login(
                    username: trimmedUsername,
                    password: trimmedPassword
                )

                /// UI 状态更新应该回到主线程执行。
                /// `MainActor.run` 可以确保下面的状态修改发生在主线程。
                await MainActor.run {
                    if response.code == 200 {
                        /// 成功时把页面切到登录成功状态。
                        /// 如果后面要接首页跳转，通常会在这里继续处理。
                        loginState = .success
                    } else {
                        /// 失败时恢复初始状态，并展示服务器返回的错误信息。
                        loginState = .idle
                        errorMessage = response.message
                    }
                }
            } catch {
                /// 如果编码失败、网络失败、JSON 解析失败，都会走到这里。
                /// 现在虽然主要是示例代码，但错误处理结构已经和真实项目一致。
                await MainActor.run {
                    loginState = .idle
                    errorMessage = "登录请求失败：\(error.localizedDescription)"
                }
            }
        }
    }

    /// 对暂未接入的操作给出明确提示，避免按钮点击后没有反馈。
    /// 后续如果接上真正的“注册”或“找回密码”页面，
    /// 这个方法就可以删除或改成跳转逻辑。
    func showUnsupportedActionMessage(_ message: String) {
        loginState = .idle
        errorMessage = message
    }
}

/// `#Preview` 是 SwiftUI 的预览入口。
/// Xcode 会使用这里创建的视图实例，在右侧画布中实时渲染界面。
/// 它不会影响正式运行，只是为了开发时预览方便。
#Preview {
    ContentView()
}
