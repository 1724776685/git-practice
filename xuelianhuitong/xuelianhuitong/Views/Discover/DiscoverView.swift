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

    /// 当前页面已经向上滚动了多少距离。
    /// 这个状态不直接显示在界面上，而是专门用来驱动顶部栏的收缩动画。
    /// 当用户继续向上滑动时，这个值会增大，导航栏就会逐渐从“大头部”收缩成紧凑栏。
    @State private var scrollOffset: CGFloat = 0

    var body: some View {
        GeometryReader { proxy in
            let topInset = proxy.safeAreaInsets.top

            NavigationStack {
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 20) {
                        /// 这里故意放一块透明占位，用于给顶部 overlay 头部留空间。
                        /// 这里不能一直写死成“展开态高度”，
                        /// 否则即使 overlay 头部真的缩小了，正文顶部仍然会保留原来的大空白，
                        /// 用户视觉上会觉得“导航栏没变化”。
                        /// 所以占位高度也要跟着 `currentHeaderHeight` 一起缩，
                        /// 这样头部底边和正文起点会同步上移，收缩效果才明显。
                        Color.clear
                            .frame(height: currentHeaderHeight)

                        composerCard
                        feedSection
                        
                        VStack(spacing: 12) {
                            ForEach(1..<50) { i in
                                Text("\(i)")
                            }
                        }
                    }
                    .padding(20)
                }
                /// 这里改成和 `demo.swift` 主示例一致的官方滚动几何监听。
                /// 这一步直接从 ScrollView 自身读取 `contentOffset`，
                /// 而在于“用锚点位置间接推滚动距离”这套方式，在这个页面的动态头部布局里不稳定。
                /// 这里直接读系统维护的滚动偏移，链路最短，也最不容易受布局影响。
                .onScrollGeometryChange(for: CGFloat.self) { geometry in
                    geometry.contentOffset.y
                } action: { _, newValue in
                    scrollOffset = max(newValue, 0)
                }
                /// “发现”页现在使用自定义收缩头部，所以不再显示系统导航栏。
                .toolbar(.hidden, for: .navigationBar)
                .background(Color(.systemGroupedBackground))
                .overlay(alignment: .top) {
                    /// overlay 的含义是“把一个额外视图覆盖在原内容之上”。
                    /// 这里我们不用系统导航栏，而是手动把一个自定义头部盖在页面顶部。
                    /// 这样做的好处是：导航栏的高度、透明度、按钮布局都完全由我们控制。
                    ZStack(alignment: .topLeading) {
                        collapsibleHeader(topInset: topInset)

                        headerActionGroup
                            .padding(.top, topInset + 6)
                            .padding(.trailing, 20)
                            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)

                        Text("offset: \(Int(scrollOffset))")
                            .font(.system(size: 13, weight: .semibold, design: .monospaced))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(Color.black.opacity(0.75), in: Capsule())
                            .padding(.top, topInset + currentHeaderHeight + 8)
                            .padding(.leading, 20)
                            .debugBorder(.gray, lineWidth: 3)
                    }
                    
                }
                
            }
        }
    }
        
}

private extension DiscoverView {
    /// 导航栏完全展开时的高度。
    /// 这个高度不含顶部安全区，只描述“导航内容区域”的可见高度。
    var expandedHeaderHeight: CGFloat { 96 }

    /// 导航栏收缩后的目标高度。
    /// 这个高度会保留标题和右侧功能按钮，让它看起来像紧凑导航栏。
    var collapsedHeaderHeight: CGFloat { 40 }

    /// 导航栏完成一次“展开 -> 收缩”需要的滚动距离。
    var collapseDistance: CGFloat { 78 }

    /// 0...1 的收缩进度：
    /// - 0 表示完全展开
    /// - 1 表示完全收缩
    /// 这是整个头部动画的核心中间值。
    /// 后面头部高度、标题透明度、底部内边距，都会统一依赖这个进度。
    var collapseProgress: CGFloat {
        min(max(scrollOffset / collapseDistance, 0), 1)
    }

    /// 当前导航栏实际高度。
    /// 它会随着滚动持续变小，直到收缩到最小值为止。
    var currentHeaderHeight: CGFloat {
        expandedHeaderHeight - ((expandedHeaderHeight - collapsedHeaderHeight) * collapseProgress)
    }

    /// 自定义可收缩导航栏。
    /// 这个头部不是系统导航栏，而是覆盖在页面顶部的自定义层。
    /// 设计目标是：
    /// 1. 初始状态更像首页头部，有更大的标题空间
    /// 2. 下滑后头部变细
    /// 3. 功能按钮始终保留，不跟标题一起消失
    func collapsibleHeader(topInset: CGFloat) -> some View {
        ZStack {
            Rectangle()
                .fill(Color(.systemBackground))
                .overlay(alignment: .bottom) {
                    Rectangle()
                        .fill(Color.black.opacity(0.08))
                        .frame(height: 0.5)
                }
                .shadow(color: .black.opacity(1), radius: 10, x: 0, y: 6)

            headerTitleArea
                .debugBorder(.black)
                .frame(maxWidth: .infinity, alignment: .bottomLeading)
                .padding(.horizontal, 20)
                /// 标题区仍然留在安全区下方，避免压到状态栏区域。
                .padding(.top, topInset)
                /// 底部内边距随着收缩进度一起变小，让栏体视觉上更明显地“压扁”。
                .padding(.bottom, 10 - (10 * collapseProgress))

        }
        /// 真正可见的头部总高度 = 顶部安全区 + 动态导航内容高度。
        /// 之前只改内部内容透明度，用户会感觉不到导航栏变化；
        /// 这里直接缩这个总高度，头部底边会明显上移。
        .frame(height: topInset + currentHeaderHeight, alignment: .bottom)
        /// `clipped()` 会把超出当前 frame 的内容裁掉。
        /// 这个修饰器很关键，因为头部在收缩时，
        /// 我们就是要让原本更高的内容被裁掉，而不是继续完整显示。
        .clipped()
        .ignoresSafeArea(edges: .top)
        .debugBorder(.blue, lineWidth: 2)
    }

    /// 左侧标题区负责呈现“展开态”和“收缩态”两种视觉：
    /// - 展开态：大标题 + 副标题
    /// - 收缩态：标题整体淡出，最终把空间让给右侧按钮区
    var headerTitleArea: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("发现")
                .font(.system(size: 34, weight: .bold, design: .rounded))
            Text("看看大家今天学了什么")
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(.secondary)
        }
        .opacity(1 - collapseProgress)
        .offset(y: -12 * collapseProgress)
        .scaleEffect(1 - (0.08 * collapseProgress), anchor: .leading)
        .allowsHitTesting(false)
    }

    /// 右侧功能区固定保留，不跟着标题一起收缩隐藏。
    /// 这样用户滚动后，搜索和签到入口依然可用。
    var headerActionGroup: some View {
        HStack(spacing: 10) {
            headerActionButton(icon: "magnifyingglass", accent: .blue)
            headerActionButton(icon: "checkmark.seal", accent: .green)
        }
    }

    /// 统一的头部功能按钮样式。
    func headerActionButton(icon: String, accent: Color) -> some View {
        Button {
        } label: {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(accent)
                .frame(width: 38, height: 38)
                .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
        .buttonStyle(.plain)
    }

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
        .debugBorder(.red)
}
