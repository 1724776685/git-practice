import SwiftUI

/// 登录页内部使用的局部状态。
/// 这个枚举没有必要暴露到整个项目，因为它只在登录页里使用。
private enum LoginState {
    case idle
    case loading
    case success
}

/// `LoginView` 只负责登录界面的展示和登录动作触发。
/// 它不会直接决定“登录后跳去哪”，而是通过 `onLoginSuccess` 回调把成功结果交给上层。
/// 这种设计可以让登录页更容易复用，也更符合真实项目里的页面边界。
struct LoginView: View {
    /// 登录服务实例。
    /// 页面通过它发起登录请求，而不是自己直接处理网络层细节。
    private let loginService = LoginService()

    /// 登录成功后的回调。
    /// 上层页面会把“成功后怎么切换页面”的逻辑注入进来。
    let onLoginSuccess: (LoginUser) -> Void

    /// 下面这些 `@State` 都属于“登录页自己的临时界面状态”。
    /// 它们不需要共享给整个应用，因此适合直接放在页面里管理。
    @State private var username = ""
    @State private var password = ""
    @State private var isShowingPassword = false
    @State private var loginState: LoginState = .idle
    @State private var errorMessage = ""

    /// 整个登录页由三层构成：
    /// 1. 背景层
    /// 2. 滚动容器层
    /// 3. 顶部说明 + 登录卡片内容层
    var body: some View {
        ZStack {
            backgroundView

            ScrollView(showsIndicators: false) {
                VStack(spacing: 24) {
                    headerView
                    loginCard
                }
                .padding(.horizontal, 24)
                .padding(.vertical, 36)
            }
        }
        .animation(.easeInOut(duration: 0.2), value: loginState)
        .animation(.easeInOut(duration: 0.2), value: errorMessage)
    }
}

private extension LoginView {
    /// 背景层和业务无关，主要负责提供更完整的首屏视觉氛围。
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
        .ignoresSafeArea()
        .debugBorder(.purple)
    }

    /// 顶部文案区负责说明应用定位。
    /// 这类区域通常不放业务交互，只做品牌感和信息引导。
    var headerView: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("计算机做题助手")
                .font(.system(size: 34, weight: .bold, design: .rounded))
                .foregroundStyle(Color.primary)
                .debugBorder(.red)

            Text("先登录，再进入题库、练习、错题复盘和个人学习中心。")
                .font(.system(size: 16, weight: .medium))
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 12)
        .debugBorder(.orange)
    }

    /// 登录卡片是首屏真正的业务交互区。
    /// 它把账号输入、密码输入、错误提示和按钮收拢到同一个信息块中。
    var loginCard: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("账号登录")
                .font(.system(size: 24, weight: .semibold, design: .rounded))

            VStack(spacing: 16) {
                usernameField
                passwordField
            }

            if !errorMessage.isEmpty {
                Text(errorMessage)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(.red)
            }

            loginButton
            auxiliaryActions

            if loginState == .success {
                successBanner
            }
        }
        .padding(24)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 28, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .stroke(Color.white.opacity(0.45), lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.08), radius: 24, x: 0, y: 12)
        .debugBorder(.red)
    }

    /// 账号输入区域只负责收集用户名，不承担登录逻辑。
    /// 把它拆成独立计算属性后，后面迁移到注册页也会更方便。
    var usernameField: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("账号")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(.secondary)

            HStack(spacing: 12) {
                Image(systemName: "person.fill")
                    .foregroundStyle(Color.blue)

                TextField("请输入用户名或手机号", text: $username)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(Color.white.opacity(0.92), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
        .debugBorder(.blue)
    }

    /// 密码输入区域负责：
    /// 1. 密码输入
    /// 2. 密文 / 明文切换
    /// 3. 输入框布局稳定
    var passwordField: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("密码")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(.secondary)

            HStack(spacing: 12) {
                Image(systemName: "lock.fill")
                    .foregroundStyle(Color.blue)

                Group {
                    if isShowingPassword {
                        TextField("请输入密码", text: $password)
                    } else {
                        SecureField("请输入密码", text: $password)
                    }
                }
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()

                Button {
                    isShowingPassword.toggle()
                } label: {
                    Image(systemName: isShowingPassword ? "eye.slash.fill" : "eye.fill")
                        .font(.system(size: 18, weight: .semibold))
                        .frame(width: 24, height: 24)
                        .foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(Color.white.opacity(0.92), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
        .debugBorder(.green)
    }

    /// 登录按钮是页面最核心的触发操作。
    /// 当前通过 `loginState` 驱动按钮文案、颜色和加载状态。
    var loginButton: some View {
        Button {
            handleLogin()
        } label: {
            HStack {
                Spacer()

                if loginState == .loading {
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
        .disabled(isLoginButtonDisabled)
        .opacity(isLoginButtonDisabled ? 0.65 : 1)
        .debugBorder(.pink)
    }

    /// 辅助操作目前先保留为占位入口。
    /// 真实项目里通常会继续接入注册页和找回密码页。
    var auxiliaryActions: some View {
        HStack {
            Button("注册账号") {
                showUnsupportedActionMessage("注册功能将在后续版本接入。")
            }

            Spacer()

            Button("忘记密码") {
                showUnsupportedActionMessage("找回密码功能将在后续版本接入。")
            }
        }
        .font(.system(size: 14, weight: .medium))
        .foregroundStyle(Color.blue)
        .debugBorder(.teal)
    }

    /// 成功反馈条的存在，是为了让你在开发阶段更清楚地看到状态变化。
    /// 以后如果登录成功会立即切页，也可以考虑删掉这块视觉提示。
    var successBanner: some View {
        HStack(spacing: 12) {
            Image(systemName: "checkmark.circle.fill")
                .foregroundStyle(.green)

            Text("登录成功，正在进入学习主页。")
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(.green)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.green.opacity(0.12), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .debugBorder(.yellow)
    }

    /// 按钮标题由登录状态统一推导，避免在视图层四处分散判断。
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

    /// 按钮颜色也统一从状态派生。
    /// 这种写法能把“状态 -> UI”的映射集中起来管理。
    var buttonBackgroundColor: Color {
        switch loginState {
        case .success:
            return .green
        case .idle, .loading:
            return .blue
        }
    }

    /// 是否可以点击登录按钮。
    /// 这里把判断抽成计算属性，是为了让按钮代码更干净。
    var isLoginButtonDisabled: Bool {
        username.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ||
        password.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ||
        loginState == .loading
    }

    /// 登录流程的主方法。
    /// 当前主要做 4 件事：
    /// 1. 清空旧错误
    /// 2. 读取并清洗输入
    /// 3. 执行基础校验
    /// 4. 调用服务层并根据结果更新 UI
    func handleLogin() {
        errorMessage = ""

        let trimmedUsername = username.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedPassword = password.trimmingCharacters(in: .whitespacesAndNewlines)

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

        loginState = .loading

        Task {
            do {
                /// 调用服务层时，页面不关心是 mock 还是真接口，
                /// 页面只关心拿到的结果模型。
                let response = try await loginService.login(
                    username: trimmedUsername,
                    password: trimmedPassword
                )

                await MainActor.run {
                    if response.code == 200, let user = response.data {
                        /// 这里除了更新本页状态外，还要把用户信息上抛给根容器。
                        /// 根容器拿到用户信息后，会决定切换到主 Tab 界面。
                        loginState = .success
                        onLoginSuccess(user)
                    } else {
                        loginState = .idle
                        errorMessage = response.message
                    }
                }
            } catch {
                await MainActor.run {
                    loginState = .idle
                    errorMessage = "登录请求失败：\(error.localizedDescription)"
                }
            }
        }
    }

    /// 统一展示暂未实现操作的提示。
    /// 用一个方法集中处理，比在多个按钮里各写一遍更利于后续替换。
    func showUnsupportedActionMessage(_ message: String) {
        loginState = .idle
        errorMessage = message
    }
}

#Preview {
    LoginView(onLoginSuccess: { _ in })
}
