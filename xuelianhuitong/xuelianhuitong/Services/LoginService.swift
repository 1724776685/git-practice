import Foundation

/// `Foundation` 提供了网络请求、JSON 编解码、URL 处理等基础能力。
/// 当前这个文件不涉及界面，因此不需要导入 `SwiftUI`。
///
/// `LoginService` 是“服务层”的一个例子。
/// 它的职责很单一：只负责处理登录相关的数据请求。
///
/// 真实项目中，我们通常不会在 `View` 里直接写：
/// 1. 接口地址
/// 2. 请求头
/// 3. JSON 编码
/// 4. 状态码判断
/// 5. JSON 解析
///
/// 原因是这些内容属于“数据访问逻辑”，不属于“界面展示逻辑”。
/// 如果把它们都写进页面文件里，后期会很难维护。
struct LoginService {
    /// 服务层一般不保存页面状态，也不直接操作界面。
    /// 它只负责输入什么、请求什么、返回什么。
    /// 这种“纯数据服务”结构在测试和后续替换实现时都更稳定。

    /// 当前项目对外暴露的登录入口。
    ///
    /// `ContentView` 之类的页面只需要调用这个方法，
    /// 并不需要知道它内部到底是：
    /// 1. 走本地 mock
    /// 2. 走测试环境接口
    /// 3. 走正式环境接口
    ///
    /// 这样做的好处是，未来你替换实现时，页面层的代码几乎不用改。
    ///
    /// 参数说明：
    /// - `username`：用户输入的账号、手机号或用户名
    /// - `password`：用户输入的密码
    ///
    /// 返回值：
    /// - `LoginResponse`：统一的登录结果模型
    ///
    /// 这里写成 `async throws`，是为了模拟真实网络请求的方法签名：
    /// - `async` 表示这个方法是异步的，调用它时需要 `await`
    /// - `throws` 表示它可能抛出错误，比如网络失败、解码失败等
    func login(username: String, password: String) async throws -> LoginResponse {
        /// 先把页面层传进来的两个字符串，组织成明确的请求模型。
        /// 这样做比“直接在方法里随手拼 JSON”更清晰，也更安全。
        let request = LoginRequest(username: username, password: password)

        /// 当前项目还没有真实后端，所以暂时走本地模拟逻辑。
        /// 以后接入真实接口时，最常见的替换方式就是把下面这一行改成：
        /// `return try await realNetworkLogin(request: request)`
        return try await mockLogin(request: request)
    }

    /// 真实网络请求模板。
    /// 以后你拿到接口文档时，通常只需要替换地址和模型字段，大体流程就是这样。
    ///
    /// 一个典型的登录接口请求流程通常分成这几步：
    /// 1. 准备 URL
    /// 2. 创建 `URLRequest`
    /// 3. 设置请求方法，例如 `POST`
    /// 4. 设置请求头，例如 `Content-Type`
    /// 5. 把请求模型编码成 JSON，塞进 `httpBody`
    /// 6. 使用 `URLSession` 发出请求
    /// 7. 校验返回的 HTTP 状态码
    /// 8. 把响应 JSON 解码成 Swift 模型
    func realNetworkLogin(request: LoginRequest) async throws -> LoginResponse {
        /// 这里是登录接口地址。
        /// 当前只是示例地址，真实项目里应该替换成后端给你的接口 URL。
        ///
        /// 例如：
        /// `https://api.yourapp.com/auth/login`
        let apiURL = URL(string: "https://example.com/api/login")!

        /// `URLRequest` 表示“一次具体的网络请求配置”。
        /// 你可以把它理解成：发请求前，把这次请求所需的信息都装进这个对象里。
        var urlRequest = URLRequest(url: apiURL)

        /// 指定 HTTP 方法。
        /// 登录接口最常见的是 `POST`，因为它需要把账号密码提交给服务器。
        urlRequest.httpMethod = "POST"

        /// 设置请求头，告诉服务器：请求体里的数据格式是 JSON。
        /// 如果后端要求 token、设备信息、版本号，也通常会在这里继续加请求头。
        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")

        /// `JSONEncoder` 会把 Swift 结构体编码成 JSON 二进制数据。
        /// 编码后的内容就会放进请求体中发送给服务器。
        ///
        /// 例如这个请求体最终可能会长这样：
        /// `{ "username": "student", "password": "123456" }`
        urlRequest.httpBody = try JSONEncoder().encode(request)

        /// `URLSession.shared.data(for:)` 会真正发起请求。
        ///
        /// 返回两个核心值：
        /// - `data`：服务器返回的原始数据，通常是一段 JSON
        /// - `response`：响应信息，包含状态码、响应头等
        ///
        /// 这里使用 `await` 是因为网络请求不是瞬间完成的，
        /// 系统会在请求完成后再把结果返回给你。
        let (data, response) = try await URLSession.shared.data(for: urlRequest)

        /// 先确认响应是不是 HTTP 协议的响应。
        /// 理论上大多数接口请求都会拿到 `HTTPURLResponse`，
        /// 但出于安全性考虑，仍然应该先做一次类型检查。
        guard let httpResponse = response as? HTTPURLResponse else {
            throw URLError(.badServerResponse)
        }

        /// 判断状态码是否在成功范围内。
        /// `200...299` 一般表示 HTTP 请求成功。
        ///
        /// 注意：
        /// HTTP 成功并不一定代表业务成功。
        /// 有些后端即使返回 200，业务上仍可能通过 `code != 200` 告诉你“登录失败”。
        /// 所以真实项目里通常是“两层判断”：
        /// 1. 先判断 HTTP 状态码
        /// 2. 再判断业务字段 `code`
        guard 200 ... 299 ~= httpResponse.statusCode else {
            throw URLError(.badServerResponse)
        }

        /// 把服务器返回的 JSON 数据解析成 `LoginResponse`。
        /// 解析成功后，你就能像访问普通 Swift 属性一样访问：
        /// `response.code`、`response.message`、`response.data?.token`
        return try JSONDecoder().decode(LoginResponse.self, from: data)
    }

    /// 在没有后端接口时，用本地模拟结果先把前端流程搭起来。
    /// 这样界面代码已经按真实项目方式依赖了服务层，
    /// 后面接接口时不需要再改页面结构。
    private func mockLogin(request: LoginRequest) async throws -> LoginResponse {
        /// 这里故意等待 1.2 秒，是为了模拟真实网络延迟。
        /// 否则页面上的 loading 状态一闪而过，你就看不到交互效果了。
        try await Task.sleep(for: .seconds(1.2))

        /// 这里的判断逻辑就是“伪后端”。
        /// 你可以把它理解成：我们在本地临时充当服务器，根据输入决定返回什么结果。
        if request.username == "student" && request.password == "123456" {
            /// 模拟登录成功时，返回一份完整的数据结构。
            /// 这里故意保留 `token`、`userId`、`nickname` 这些字段，
            /// 是为了让你提前看到真实项目里成功响应通常会包含什么。
            return LoginResponse(
                code: 200,
                message: "登录成功",
                data: LoginUser(
                    token: "mock-token-123456",
                    userId: 1,
                    nickname: "体验用户"
                )
            )
        } else {
            /// 模拟登录失败时，通常不会有用户数据，所以 `data` 为 `nil`。
            /// 但仍然会返回状态码和错误提示信息，方便界面层展示。
            return LoginResponse(
                code: 401,
                message: "账号或密码错误。可使用 student / 123456 体验流程。",
                data: nil
            )
        }
    }
}
