import SwiftUI

/// “发现”页用于承接社区化内容：
/// 1. 用户发布自己的学习动态
/// 2. 查看其他用户分享的刷题记录、心得和提问
///
/// 当前版本先用本地模拟数据把产品结构搭起来，
/// 等后面接服务端时，再把动态列表和发布逻辑替换成真实接口。
struct DiscoverView: View {
    /// 输入框里的动态内容。
    @State private var draftText = ""

    /// 当前页面展示的动态流。
    @State private var posts: [DiscoverPost] = DiscoverPost.mockFeed

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 20) {
                    composerCard
                    feedSection
                }
                .padding(20)
            }
            .navigationTitle("发现")
        }
    }
}

private extension DiscoverView {
    /// 发布动态卡片。
    /// 当前先做最小可用版本：输入文字后直接插入本地列表。
    var composerCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("发布动态")
                .font(.system(size: 22, weight: .bold, design: .rounded))

            TextEditor(text: $draftText)
                .frame(minHeight: 120)
                .padding(10)
                .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 18, style: .continuous))

            HStack {
                Text("分享刷题心得、提问或今日学习进度")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(.secondary)

                Spacer()

                Button("发布") {
                    submitPost()
                }
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(.white)
                .padding(.horizontal, 18)
                .padding(.vertical, 10)
                .background(Color.blue, in: Capsule())
                .disabled(draftText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                .opacity(draftText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? 0.6 : 1)
            }
        }
        .padding(18)
        .background(Color.white, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        .shadow(color: .black.opacity(0.05), radius: 10, x: 0, y: 6)
    }

    /// 动态流区域。
    var feedSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("网友动态")
                .font(.system(size: 22, weight: .bold, design: .rounded))

            ForEach(posts) { post in
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(post.author)
                                .font(.system(size: 17, weight: .semibold))
                            Text(post.timestamp)
                                .font(.system(size: 12, weight: .medium))
                                .foregroundStyle(.secondary)
                        }

                        Spacer()

                        Text(post.topic)
                            .font(.system(size: 12, weight: .semibold))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(Color.blue.opacity(0.10), in: Capsule())
                    }

                    Text(post.content)
                        .font(.system(size: 15, weight: .medium))

                    HStack(spacing: 16) {
                        socialStat(icon: "heart", value: "\(post.likes)")
                        socialStat(icon: "bubble.left", value: "\(post.comments)")
                    }
                    .foregroundStyle(.secondary)
                }
                .padding(18)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
            }
        }
    }

    /// 发布动态。
    func submitPost() {
        let trimmedText = draftText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedText.isEmpty else { return }

        posts.insert(
            DiscoverPost(
                author: "我",
                topic: "学习记录",
                content: trimmedText,
                timestamp: "刚刚",
                likes: 0,
                comments: 0
            ),
            at: 0
        )

        draftText = ""
    }

    /// 社交统计小组件。
    func socialStat(icon: String, value: String) -> some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
            Text(value)
                .font(.system(size: 13, weight: .medium))
        }
    }
}

/// 发现页动态模型。
/// 这里放在同文件里，是因为当前只被 `DiscoverView` 使用。
private struct DiscoverPost: Identifiable {
    let id = UUID()
    let author: String
    let topic: String
    let content: String
    let timestamp: String
    let likes: Int
    let comments: Int

    static let mockFeed: [DiscoverPost] = [
        DiscoverPost(
            author: "网络课代表",
            topic: "刷题心得",
            content: "今天把应用层的 30 道题刷完了，HTTP 和 DNS 的细节题还是容易混。",
            timestamp: "10 分钟前",
            likes: 18,
            comments: 6
        ),
        DiscoverPost(
            author: "操作系统冲刺中",
            topic: "提问",
            content: "有人能讲一下进程阻塞和挂起的区别吗？做题时总是混淆。",
            timestamp: "32 分钟前",
            likes: 9,
            comments: 14
        ),
        DiscoverPost(
            author: "数据结构学习者",
            topic: "今日打卡",
            content: "今天完成 25 题，正确率 88%，准备晚上回顾错题本。",
            timestamp: "1 小时前",
            likes: 25,
            comments: 8
        )
    ]
}

#Preview {
    DiscoverView()
}
