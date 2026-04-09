import SwiftUI

/// 复习页聚合错题、收藏和解析回顾。
/// 对做题类应用来说，这一页通常比单纯展示题库更能提升复习效率。
struct ReviewView: View {
    /// 复习页先使用滚动卡片结构，目的是提前把“错题 / 收藏 / 解析”三类入口稳定下来。
    /// 后面如果数据更多，也可以把其中某些模块拆成独立页面再导航进入。
    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 18) {
                    reviewCard(
                        title: "错题本",
                        subtitle: "收集答错过的题目，按课程和章节继续重练。",
                        countText: "当前 36 题"
                    )
                    reviewCard(
                        title: "收藏题",
                        subtitle: "把你认为重要、易错或值得复习的题目单独保存。",
                        countText: "当前 12 题"
                    )
                    reviewCard(
                        title: "解析回顾",
                        subtitle: "快速查看题目解析，强化知识点记忆。",
                        countText: "最近查看 8 次"
                    )
                }
                .padding(20)
            }
            .navigationTitle("复习")
        }
    }
}

private extension ReviewView {
    /// 通用复习卡片。
    /// 这里用函数而不是单独的 `View` 类型，是因为当前结构简单，
    /// 用函数参数就足够描述差异。
    func reviewCard(title: String, subtitle: String, countText: String) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.system(size: 20, weight: .bold, design: .rounded))

            Text(subtitle)
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(.secondary)

            Text(countText)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(.blue)
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
    }
}

#Preview {
    ReviewView()
}
