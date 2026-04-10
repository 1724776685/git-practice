import SwiftUI

/// “我的”页面用于承接账户系统和个人学习数据。
/// 从产品角度看，这一页是账户管理、学习统计、设置和退出登录的汇聚点。
struct ProfileView: View {
    /// 当前登录用户。
    /// 这个页面主要依赖用户昵称和用户 id，后续还可以继续扩展头像、邮箱等字段。
    let currentUser: LoginUser
    /// 退出登录事件。
    /// 页面本身只负责展示“退出”按钮，不负责决定退出后的路由跳转。
    let onLogout: () -> Void

    /// “我的”页面里的功能菜单。
    /// 真实项目中这些条目后面一般会接导航到二级页面。
    private let menuItems: [ProfileMenuItem] = [
        ProfileMenuItem(title: "学习记录", subtitle: "查看历史练习和成绩走势", symbolName: "clock.arrow.circlepath"),
        ProfileMenuItem(title: "账户安全", subtitle: "修改密码、管理登录设备", symbolName: "lock.shield"),
        ProfileMenuItem(title: "同步与数据", subtitle: "本地数据与云端记录同步", symbolName: "arrow.triangle.2.circlepath"),
        ProfileMenuItem(title: "偏好设置", subtitle: "字号、题后显示解析、提醒等", symbolName: "slider.horizontal.3")
    ]

    /// 使用 `List` 是因为“我的”页面天然适合列表式信息架构：
    /// 个人信息一组，功能入口一组，退出登录单独一组。
    var body: some View {
        NavigationStack {
            List {
                Section {
                    profileHeader
                }

                Section("账户与学习") {
                    /// 使用统一的数据源渲染菜单项，后续新增条目时不需要改布局结构。
                    ForEach(menuItems) { item in
                        HStack(spacing: 12) {
                            Image(systemName: item.symbolName)
                                .frame(width: 28)
                                .foregroundStyle(.blue)

                            VStack(alignment: .leading, spacing: 4) {
                                Text(item.title)
                                    .font(.system(size: 16, weight: .semibold))

                                Text(item.subtitle)
                                    .font(.system(size: 13, weight: .medium))
                                    .foregroundStyle(.secondary)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                }

                Section {
                    /// `role: .destructive` 会让系统自动用更危险的语义样式展示按钮。
                    /// 对“退出登录”这类行为，这种语义更准确。
                    Button(role: .destructive) {
                        onLogout()
                    } label: {
                        Text("退出登录")
                    }
                }
            }
            .navigationTitle("我的")
        }
    }
}

private extension ProfileView {
    /// 个人资料头部。
    /// 当前先显示昵称和用户 id，后续这里很适合扩展为头像、会员信息、学习目标等模块。
    var profileHeader: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(currentUser.nickname)
                .font(.system(size: 26, weight: .bold, design: .rounded))

            Text("用户 ID：\(currentUser.userId)")
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(.secondary)

            Text("当前为演示登录态，后续可在这里扩展头像、学习目标、连续打卡等数据。")
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 8)
    }
}

#Preview {
    ProfileView(
        currentUser: LoginUser(token: "preview-token", userId: 1, nickname: "体验用户"),
        onLogout: {}
    )
}
