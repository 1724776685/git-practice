import SwiftUI

/// 主示例：
/// 使用 iOS 18 提供的 `onScrollGeometryChange` 直接读取 `ScrollView`
/// 的几何信息，从而得到当前滚动偏移量。
///
/// 这个方案的特点是：
/// 1. 写法最直接，代码量少。
/// 2. 不需要再自己维护 `PreferenceKey`。
/// 3. 更适合只想拿到“当前滚动了多少”的场景。
///
/// 底层数据流可以理解成：
/// 1. 用户拖动 `ScrollView`。
/// 2. SwiftUI 内部更新滚动容器当前的几何状态。
/// 3. `onScrollGeometryChange` 读取这份几何状态。
/// 4. 我们在 transform 闭包里把复杂几何信息提取成一个 `CGFloat`。
/// 5. SwiftUI 把这个 `CGFloat` 传给 action 闭包。
/// 6. action 再把值写进 `@State`，触发界面刷新。
struct ScrollOffsetDemo: View {
    /// 当前已经向上滚动的距离。
    /// 数值越大，说明内容已经向上移动得越多。
    @State private var scrollOffset: CGFloat = 0

    var body: some View {
        NavigationStack {
            ScrollView {
                // 放一组足够长的内容，确保 ScrollView 可以产生滚动行为。
                VStack(spacing: 20) {
                    ForEach(0..<50) { i in
                        Text("列表项 \(i)")
                            .padding()
                    }
                }
            }
            // iOS 18 开始，SwiftUI 提供了官方滚动几何回调。
            //
            // 函数签名可以粗略理解为：
            // `onScrollGeometryChange(for: ResultType, transform:action:)`
            //
            // 其中：
            // 1. `for: CGFloat.self`
            //    告诉 SwiftUI：我们最终想从滚动几何里提取出一个 `CGFloat`。
            // 2. 第一个闭包 `transform`
            //    入参是 `ScrollGeometry`，也就是当前滚动视图完整的几何信息。
            //    返回值必须是前面声明的 `CGFloat`。
            // 3. 第二个闭包 `action`
            //    SwiftUI 会把 transform 算出来的新值传进来。
            //    闭包参数分别是“旧值”和“新值”。
            //
            // `geometry.contentOffset.y`:
            // 表示内容区域相对于滚动容器的纵向偏移。
            //
            // `geometry.contentInsets.top`:
            // 某些情况下 ScrollView 顶部会带有 inset，需要一起考虑，
            // 否则最顶部时的偏移量可能不是 0。
            //
            // 最终得到的值表示：
            // “用户已经向上滚动了多少距离”。
            .onScrollGeometryChange(for: CGFloat.self) { geometry in
                // 这里的 `geometry` 由 SwiftUI 在每次滚动更新时自动传入。
                // 它不是我们创建的，而是系统把 ScrollView 当前的几何快照
                // 作为闭包参数交给我们。
                //
                // 这个 transform 闭包只做一件事：
                // 把“大而全的几何信息”转换成“业务真正关心的一个值”。
                //
                // 返回值类型必须和 `for: CGFloat.self` 保持一致。
                geometry.contentOffset.y + geometry.contentInsets.top
            } action: { _, newValue in
                // 这个 action 闭包会在 transform 结果变化时被调用。
                //
                // 这里本来有两个参数：
                // 1. oldValue: 上一次 transform 的结果
                // 2. newValue: 这一次 transform 的结果
                //
                // 因为当前逻辑只关心最新值，不关心旧值，
                // 所以旧值位置用 `_` 忽略。
                //
                // `newValue` 的来源不是手动传的，
                // 而是 SwiftUI 自动把上面 transform 的返回值喂进来。
                //
                // 理论上某些回弹场景会出现负值，这里统一截断为 0，
                // 让 UI 展示更符合“已滚动距离”的直觉。
                scrollOffset = max(newValue, 0)
            }
            // 把实时滚动值覆盖显示在顶部，方便观察。
            .overlay(alignment: .top) {
                
                Text("滑动数字：\(Int(scrollOffset))")
                    .font(.largeTitle.bold())
                    .foregroundColor(.red)
                    .padding(.top, 50)
                if scrollOffset > 1000 {
                        Text("1000了")
                        .font(.largeTitle.bold())
                        .foregroundColor(.red)
                        .padding(.top, 50)
                                }
            }
            .navigationTitle("官方滚动偏移监听")
        }
    }
}

/// 可替代方案 1：
/// 使用 `GeometryReader + PreferenceKey` 监听内容位置变化。
///
/// 这是 iOS 18 之前比较常见的实现方式，兼容性更好。
/// 适合需要兼容旧系统，或者项目里已经大量采用 PreferenceKey 传值的情况。
///
/// 这一套的底层数据流和上面的官方 API 不同：
/// 1. `GeometryReader` 先读取某个子视图的位置。
/// 2. 子视图调用 `.preference(key:value:)` 把值上报。
/// 3. SwiftUI 在视图树向上汇总这些值。
/// 4. `PreferenceKey.reduce` 决定多个值如何合并。
/// 5. 父视图通过 `onPreferenceChange` 收到最终结果。
/// 6. 再把结果写入 `@State`，驱动界面更新。
struct ScrollOffsetPreferenceKeyDemo: View {
    @State private var scrollOffset: CGFloat = 0

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // 这个透明视图本身不展示内容，
                    // 只负责把它在命名坐标空间中的位置写入 PreferenceKey。
                    GeometryReader { proxy in
                        // `GeometryReader` 的闭包参数 `proxy` 是 `GeometryProxy`。
                        // 它由 SwiftUI 注入，包含当前这个子视图的尺寸和位置信息。
                        //
                        // `proxy.frame(in: .named("scroll"))`
                        // 的含义是：
                        // “请告诉我，这个子视图在名为 scroll 的坐标空间里，
                        // 它的 frame 是多少。”
                        Color.clear
                            .preference(
                                key: ScrollOffsetPreferenceKey.self,
                                // `preference(key:value:)` 的作用是：
                                // 把当前子视图计算出的值，挂到视图树上。
                                // 父视图之后可以统一读取。
                                //
                                // `key`
                                // 用来声明这份数据属于哪一类 Preference。
                                //
                                // `value`
                                // 就是当前这一个子视图要上传的具体值。
                                //
                                // 当内容往上滚动时，minY 会不断变小，
                                // 所以这里取负数，把它转换成更容易理解的“已滚动距离”。
                                value: -proxy.frame(in: .named("scroll")).minY
                            )
                    }
                    .debugBorder(.green)
                    .frame(height: 0)

                    ForEach(0..<50) { i in
                        Text("列表项 \(i)")
                            .padding()
                    }
                }
            }
            .coordinateSpace(name: "scroll")
            .onPreferenceChange(ScrollOffsetPreferenceKey.self) { value in
                // `onPreferenceChange` 会监听某个 PreferenceKey 对应的最终结果。
                //
                // 这里的 `value` 不是 GeometryReader 直接给的，
                // 而是 SwiftUI 做完“子视图上报 -> 向上汇总 -> reduce 合并”以后，
                // 最终交给父视图的值。
                scrollOffset = max(value, 0)
            }
            .overlay(alignment: .top) {
                if scrollOffset < 1000 {
                    Text("偏移监听：\(Int(scrollOffset))")
                        .font(.title.bold())
                        .foregroundColor(.blue)
                        .padding(.top, 50)
                }
            }
            .navigationTitle("PreferenceKey 方案")
        }
    }
}

/// 配合 `onPreferenceChange` 使用的键。
/// 它负责把子视图测到的滚动值一路上传给外层视图。
private struct ScrollOffsetPreferenceKey: PreferenceKey {
    // `defaultValue` 表示：
    // 如果当前视图树里还没有任何子视图上报这个 Preference，
    // 那么先使用什么默认值。
    static var defaultValue: CGFloat = 0

    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        // `reduce` 是 PreferenceKey 的核心。
        // 当多个子视图都往上报同一种 PreferenceKey 时，
        // SwiftUI 会反复调用这个函数，要求你决定如何把多个值合并成一个值。
        //
        // 参数解释：
        // 1. `value`
        //    当前已经累计出来的结果，`inout` 表示你可以原地修改它。
        // 2. `nextValue()`
        //    下一个子视图刚刚上报上来的值。
        //
        // 这里直接写成 `value = nextValue()`，
        // 等价于“总是采用最后一个上报的值”。
        //
        // 如果你的场景需要最大值、最小值、数组汇总，
        // 就是在这里改合并策略。
        value = nextValue()
    }
}

/// 可替代方案 2：
/// 使用 `DragGesture` 检测用户滑动方向和手势位移。
///
/// 这个方案和“读取实际滚动偏移量”不同：
/// 它更适合判断用户这次手势是在向上滑还是向下滑，
/// 以及本次拖动大概移动了多少，而不是 ScrollView 当前总共滚动了多少。
///
/// 底层数据流可以理解成：
/// 1. 用户手指按下并拖动。
/// 2. SwiftUI 识别出一个 `DragGesture`。
/// 3. 在拖动过程中不断生成新的 `DragGesture.Value`。
/// 4. `onChanged` 反复收到最新手势数据。
/// 5. 手势结束时，`onEnded` 收到最终一次结束事件。
struct ScrollDragGestureDemo: View {
    @State private var dragTranslation: CGFloat = 0
    @State private var dragDirectionText: String = "未开始滑动"

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    ForEach(0..<50) { i in
                        Text("列表项 \(i)")
                            .padding()
                    }
                }
            }
            .simultaneousGesture(
                // `simultaneousGesture` 的意思是：
                // 让这个手势和 `ScrollView` 自己内部的滚动手势同时存在。
                //
                // 如果改成普通 `.gesture(...)`，
                // 有时会和 ScrollView 自身手势竞争，影响滚动。
                DragGesture()
                    .onChanged { value in
                        // `value` 的类型是 `DragGesture.Value`，
                        // 由 SwiftUI 在手势变化时自动传入。
                        //
                        // 它内部包含很多信息，例如：
                        // `startLocation`   手势起点
                        // `location`        当前手指位置
                        // `translation`     相对起点的位移
                        // `predictedEndLocation` 系统预测的结束位置
                        //
                        // `translation.height`:
                        // 手指相对起点的位移。
                        // 向上拖通常是负数，向下拖通常是正数。
                        dragTranslation = value.translation.height

                        if value.translation.height < 0 {
                            dragDirectionText = "正在向上滑"
                        } else if value.translation.height > 0 {
                            dragDirectionText = "正在向下滑"
                        } else {
                            dragDirectionText = "未开始滑动"
                        }
                    }
                    .onEnded { _ in
                        // `onEnded` 会在手势结束时触发一次。
                        // 这里的参数同样来自 SwiftUI。
                        // 如果你需要做惯性判断、翻页判断、阈值判断，
                        // 通常会在这里处理最后结果。
                        //
                        // 手势结束后保留方向结果，并清空实时位移，
                        // 避免界面持续显示上一次拖动值。
                        dragTranslation = 0
                    }
            )
            .overlay(alignment: .top) {
                VStack(spacing: 8) {
                    Text(dragDirectionText)
                        .font(.title2.bold())
                    Text("手势位移：\(Int(dragTranslation))")
                        .font(.headline)
                }
                .foregroundColor(.green)
                .padding(.top, 50)
            }
            .navigationTitle("DragGesture 方案")
        }
    }
}

#Preview {
    ScrollOffsetDemo()
}
#Preview("PreferenceKey Alternative") {
    ScrollOffsetPreferenceKeyDemo()
}

#Preview("DragGesture Alternative") {
    ScrollDragGestureDemo()
}

