/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights reserved.
 */
package refreshlayout.beziercircle

import ohos.state_macro_manage.*
import ohos.hilog.*

@Component
public class SmartRefreshSecond {
    @Link
    var model: SmartRefreshSecondModel // model数据
    @BuilderParam
    var header: () -> Unit // 头部布局
    @BuilderParam
    var mainContent: () -> Unit // 内容布局
    @BuilderParam
    var footer: () -> Unit // 尾部布局
    @State
    var headerIsVisibleLoadMore: Bool = false // 头部布局是否显示 - true:显示布局，false：不显示布局
    @State
    var footerIsVisibleLoadMore: Bool = false // 尾部布局是否显示 - true:显示布局，false：不显示布局
    @State
    var isTop: Bool = false // 是否到顶部 - true:到顶部，false：没到顶部
    @State
    var isEnd: Bool = false // 是否到底部 - true:到底部，false：没到底部。
    @State
    var isHeader: Bool = true // 头部布局贝塞尔曲线绘制 - true:可以绘制，false：不可以绘制
    @State
    var isFooter: Bool = true // 尾部布局贝塞尔曲线绘制 - true:可以绘制，false：不可以绘制
    var fristUp: Float64 = 0.0 // 第一次按下记录的偏移量
    var fristEnd: Float64 = 0.0 // 第一次到底部的偏移量

    protected override func aboutToAppear() {
        if (model.initRefreshing) {
            //初始化刷新  头部允许刷新
            scrollerInit()
        }
    }

    func scrollerInit(): Unit {
        headerIsVisibleLoadMore = true // 头部布局显示
        if (isHeader) {
            isHeader = false // 不可以绘制
            model.refreshHeaderCallback() // 调用回调方法
        }
        model.headerHeight = model.initHeaderHeight // 头部布局高度设置成默认头部高度
        model.refreshState = 2 // 刷新状态更新 - 刷新中
        // 头部布局开始刷新
        model.topCallback(
            {
                =>
                // 刷新结束回调
                refreshClose()
            }
        )
    }

    func isVisible(b: Bool): Visibility {
        if (b) {
            Visibility.Visible
        } else {
            Visibility.None
        }
    }

    func build() {
        Column() {
            if (model.expand) {
                Flex(FlexParams(alignItems: ItemAlign.End)) {
                    Text(model.titleName)
                        .width(100.percent)
                        .fontColor(Color.WHITE)
                        .padding(30)
                        .fontSize(55)
                }
                .height(model.tempTitleHeight)
                .backgroundColor(model.backgroundColor)
            }
            Column() {
                Stack(Alignment.Top) {
                    if (model.fixedContent) {
                        Flex() {
                            header()
                        }
                        .height(model.headerHeight)
                        .zIndex(model.zHeaderIndex)
                        .backgroundColor(Color.GRAY)
                        .visibility(isVisible(headerIsVisibleLoadMore))
                    }
                    Scroll(model.scroller) {
                        Column() {
                            if (!model.fixedContent) {
                                Flex() {
                                    header()
                                }
                                .height(model.headerHeight)
                                .backgroundColor(Color.GRAY)
                                .visibility(isVisible(headerIsVisibleLoadMore))
                            }
                            Flex() {
                                mainContent()
                            }
                            Flex(FlexParams(alignItems: ItemAlign.Center, justifyContent: FlexAlign.Center)) {
                                footer()
                            }
                            .height(model.footerHeight)
                            .backgroundColor(model.getBackgroundShadowColor())
                            .visibility(isVisible(footerIsVisibleLoadMore))
                        }
                    }
                    .scrollable(ScrollDirection.Vertical)
                    .scrollBar(BarState.Off)
//                    .onScrollEdge(
//                        {
//                            edge => match (edge) {
//                                case Edge.Top => isTop = true // 到顶部了
//                                case Edge.Bottom => isEnd = true // 到底部了
//                                case _ => ()
//                            }
//                        })
                    .onTouch({event => touchEventFunction(event)})
                }
            }.width(100.percent)
        }
    }

    /**
     * 刷新结束，重置数据状态
     */
    func refreshClose() {
        model.refreshState = 0 // 刷新状态更新 - 初始状态未刷新
        model.headerHeight = 0.0 // 头部实际高度置为0
        headerIsVisibleLoadMore = false // 头部布局隐藏
        isHeader = true // 头部布局贝塞尔曲线可以绘制
        model.footerHeight = 0.0 // 尾部实际高度置为0
        footerIsVisibleLoadMore = false // 尾部布局隐藏
        isFooter = true // 尾部布局贝塞尔曲线可以绘制
    }

    /**
     * touch事件
     */
    func touchEventFunction(event: TouchEvent): Unit {
        match (event.eventType) {
            case TouchType.Down =>
                // 手指按下
                model.downY = event.touches[0].y // 记录当前按下的y轴坐标 - 触摸点相对于被触摸元素上边沿的Y坐标。
                fristUp = event.touches[0].y // 记录第一次按下的y轴坐标 - 触摸点相对于被触摸元素上边沿的Y坐标。
                fristEnd = 0.0
            case TouchType.Move =>
                // 手指移动
                // 上边界
                if (model.scroller.currentOffset().yOffset == 0.0) {
                    isTop = true
                } else {
                    isTop = false
                }
                // 下边界
                isEnd = model.scroller.isAtEnd()
                Hilog.info(0x0000, "BezierCircle 2", "--------model.headerHeight = ${model.headerHeight},yOffset:${model.scroller.currentOffset().yOffset},y:${event.touches[0].y},fristEnd:${fristEnd},fristUp:${fristUp}")
                touchTypeMove(event)
            case TouchType.Up =>
                // 手指抬起
                touchTypeUp(event)
            case TouchType.Cancel => ()
            case TouchType.Unknown => ()
        }
    }

    /**
     * 手指移动
     */
    func touchTypeMove(event: TouchEvent) {
        if (model.refreshState == 2) {
            // 正在刷新，直接返回不做任何操作
            return
        }
        let y = event.touches[0].y // 记录移动之后的y轴坐标 - 触摸点相对于被触摸元素上边沿的Y坐标。
        model.downYOffset = event.touches[0].y - model.downY // 滑动距离
        // 记录滑动方向
        model.dragDirection = if (model.downYOffset > 0.0) {
            // 下拉
            true
        } else {
            // 上拉
            false
        }
        if (model.dragDirection) {
            dragDownDirection_Move(event) // 上拉
        } else {
            dragUpDirection_Move(event) // 下拉
        }
    }

    /**
     * 手指抬起
     */
    func touchTypeUp(event: TouchEvent) {
        if (model.dragDirection) {
            dragDownDirection_UP()
        } else {
            dragUpDirection_UP()
        }
    }

    /**
     * 下拉移动
     */
    func dragDownDirection_Move(event: TouchEvent): Unit {
        match (model.refreshState) {
            case 0 =>
                // 初始值
                model.refreshState = 1
            case 1 =>
                // 正在拉动，未松手
                if (!isTop) {
                    // 没有到顶部
                    model.downY = event.touches[0].y // 刷新当前按下的y轴坐标 - 触摸点相对于被触摸元素上边沿的Y坐标。
                } else {
                    // 到顶部
                    fristEnd = 0.0
                    headerIsVisibleLoadMore = true // 头部布局是否显示 - true:显示布局，false：不显示布局
                    footerIsVisibleLoadMore = false // 尾部布局是否显示 - true:显示布局，false：不显示布局
                    model.footerHeight = 0.0
                    let dragOffsetY = abs(event.touches[0].y - model.downY) // 到顶部之后开始手指移动偏移量
                    if (dragOffsetY <= model.initHeaderHeight) {
                        // 实时刷新顶部布局高度
                        model.headerHeight = dragOffsetY
                    } else if (dragOffsetY > model.initHeaderHeight) {
                        // 下拉超出初始范围
                        model.headerHeight = model.initHeaderHeight
                    }
                    if (isHeader) {
                        isHeader = false // 不可以绘制
                        model.refreshHeaderCallback() // 调用回调方法
                    }
                }
            case _ => return
        }
    }

    /**
     * 下拉释放
     */
    func dragDownDirection_UP(): Unit {
        if (model.refreshState == 1) {
            if (model.headerHeight < model.initHeaderHeight) {
                // 未下滑到指定位置则不刷新(头部高度小于默认高度)
                refreshClose()
            } else {
                model.headerHeight = model.initHeaderHeight // 重置头部高度
                model.refreshState = 2 // 更改为刷新态
                headerIsVisibleLoadMore = true // 头部布局是否显示 - true:显示布局，false：不显示布局
                footerIsVisibleLoadMore = false // 尾部布局是否显示 - true:显示布局，false：不显示布局
                // 头部布局开始刷新
                model.topCallback(
                    {
                        =>
                        // 刷新结束回调
                        refreshClose()
                    }
                )
            }
        }
    }

// 20.615385
// 19.384615
// 01.230769
    /**
     * 上拉移动
     */
    func dragUpDirection_Move(event: TouchEvent): Unit {
        match (model.refreshState) {
            case 0 =>
                // 初始值
                model.refreshState = 1
            case 1 =>
                if (isEnd) {
                    model.headerHeight = 0.0
                    headerIsVisibleLoadMore = false // 头部布局是否显示 - true:显示布局，false：不显示布局
                    footerIsVisibleLoadMore = true // 尾部布局是否显示 - true:显示布局，false：不显示布局
                    fristEnd = model.scroller.currentOffset().yOffset
                    // 刷新坐标
                    if (isFooter) {
                        model.downY = event.touches[0].y // 刷新当前按下的y轴坐标 - 触摸点相对于被触摸元素上边沿的Y坐标。
                    }
                    // 到达底部临界值
                    let dragOffsetY = abs(event.touches[0].y - model.downY) // 上拉高度
                    if (dragOffsetY <= model.initFooterHeight) {
                        // 实时刷新底部布局高度
                        model.footerHeight = dragOffsetY
                    } else if (dragOffsetY > model.initFooterHeight) {
                        // 上拉超出初始范围
                        model.footerHeight = model.initFooterHeight
                    }
                    if (isFooter) {
                        isFooter = false // 不可以绘制
                        model.refreshBottomCallback() // 调用回调方法
                    }
                } else {
                    if (isFooter) {
                        // 没有到达过底部
                        model.downY = event.touches[0].y // 刷新当前按下的y轴坐标 - 触摸点相对于被触摸元素上边沿的Y坐标。
                    } else if (fristEnd <= model.scroller.currentOffset().yOffset) {
                        // 到达底部并且一直在底部
                        let dragOffsetY = abs(event.touches[0].y - model.downY) // 下拉高度
                        if (dragOffsetY <= model.initFooterHeight) {
                            // 实时刷新底部布局高度
                            model.footerHeight = dragOffsetY
                        } else if (dragOffsetY > model.initFooterHeight) {
                            // 上拉超出初始范围
                            model.footerHeight = model.initFooterHeight
                        }
                    }else{
                        // 到达底部不在底部
                        model.downY = event.touches[0].y // 刷新当前按下的y轴坐标 - 触摸点相对于被触摸元素上边沿的Y坐标。
                    }
                }
            case _ => return
        }
    }

    /**
     * 上拉释放
     */
    func dragUpDirection_UP(): Unit {
        if (model.refreshState == 1) {
            if (model.footerHeight < model.initFooterHeight) {
                // 未下滑到指定位置则不刷新
                refreshClose()
            } else {
                model.footerHeight = model.initFooterHeight // 重置尾部高度
                model.refreshState = 2 // 更改为刷新态
                headerIsVisibleLoadMore = false // 头部布局是否显示 - true:显示布局，false：不显示布局
                footerIsVisibleLoadMore = true // 尾部布局是否显示 - true:显示布局，false：不显示布局
                // 尾部布局开始刷新
                model.bottomCallback(
                    {
                        =>
                        // 刷新结束回调
                        refreshClose()
                    }
                )
            }
        }
    }
}

@Observed
public class SmartRefreshSecondModel {
    var scroller: Scroller = Scroller()
    @Publish
    var headerHeight: Float64 = 1.0 //实际头部高度
    @Publish
    public var initHeaderHeight: Float64 = 200.0 //标准头部高度

    @Publish
    var downY: Float64 = 0.0
    @Publish
    var currentMouseX: Float64 = 0.0 //获取下拉中鼠标的X轴坐标

    var scrollLocation: Int64 = 0 //HEAD = 0 MIDDER = 1 FOOT = 2,
    @Publish
    public var refreshDuration: Duration = 5000 * Duration.millisecond //刷新态持续时间
    @Publish
    var toRefreshDuration: Duration = 250 * Duration.millisecond //
    @Publish
    var refreshTimeOut: ?Timer = Option<Timer>.None
    @Publish
    var refreshInterval: Float64 = 0.0
    @Publish
    var initRefreshing: Bool = true
    @Publish
    var latestYOffset: Float64 = 0.0
    @Publish
    public var refreshState: Int64 = 0 //刷新状态 | 0 NONE | 1 TOREFRESH | 2 REFRESHING | 3 REFRESHFINISH
    @Publish
    var zHeaderIndex: Int32 = 2 //首部zIndex
    @Publish
    var zMainIndex: Int32 = 2
    @Publish
    var zFooterIndex: Int32 = 2
    @Publish
    var backgroundColor: Color = Color.GRAY //主题色

    var refreshCallback: () -> Unit = {
        =>
    } //刷新时的回调

    var refreshHeaderCallback: () -> Unit = {
        =>
    } //刷新时的回调
    @Publish
    var refreshHeaderCallbackState: Bool = true

    var refreshBottomCallback: () -> Unit = {
        =>
    } //刷新时的回调
    @Publish
    var refreshBottomCallbackState: Bool = false

    //waveSwipe
    @Publish
    var downYOffset: Float64 = 0.0
    @Publish
    var fixedContent: Bool = false
    @Publish
    var oldFixedContent: Bool = false
    @Publish
    var waterDropYTopCoordinate: Float64 = 0.0
    @Publish
    var waterDropYMiddleCoordinate: Float64 = 400.0
    @Publish
    var waterDropYBottomCoordinate: Float64 = 600.0
    //class
    @Publish
    var refreshPosition: Int64 = 0 // TOP = 0, BOTTOM = 1, TOPANDBOTTOM = 2
    @Publish
    public var headerRefreshId: ?Timer = Option<Timer>.None
    @Publish
    var backgroundShadowColor: Color = Color.WHITE

    //bottom
    @Publish
    public var footerHeight: Float64 = 210.0 //实际头部高度
    @Publish
    public var initFooterHeight: Float64 = 210.0
    @Publish
    var firstArriveBottomEdgeOffsetY: Float64 = 0.0
    @Publish
    var dragArriveBottomEdgeState: Bool = true
    @Publish
    var dragDirection: Bool = true //true：下拉  false上拉
    @Publish
    var scrollToEdgeStatus: Bool = false //滚动事件是否结束
    @Publish
    var initScrollerYOffset: Float64 = 0.0
    @Publish
    var tempTitleHeight: Float64 = 200.0
    @Publish
    var tempDownY: Float64 = -1.0
    @Publish
    var titleName: String = ""
    @Publish
    var expand: Bool = false
    @Publish
    var scrollerEndYOffset: Float64 = 0.0 //和scrollerEndState结合使用
    @Publish
    var scrollerEndState: Bool = false //和scrollerEndYOffset结合使用

    var topCallback: (() -> Unit) -> Unit = {
        callback: () -> Unit => ()
    }
    var bottomCallback: (() -> Unit) -> Unit = {
        callback: () -> Unit => ()
    }

    public func setTopCallback(topCallback: (() -> Unit) -> Unit) : SmartRefreshSecondModel{
        this.topCallback = topCallback
        return this
    }

    public func setBottomCallback(bottomCallback: (() -> Unit) -> Unit) : SmartRefreshSecondModel{
        this.bottomCallback = bottomCallback
        return this
    }

    func setExpand(expand: Bool) {
        this.expand = expand
    }

    func setTitleName(titleName: String) {
        this.titleName = titleName
    }

    func setZHeaderIndex(zHeaderIndex: Int32): SmartRefreshSecondModel {
        this.zHeaderIndex = zHeaderIndex
        return this
    }

    func setZFooterHeight(zFooterIndex: Int32): SmartRefreshSecondModel {
        this.zFooterIndex = zFooterIndex
        return this
    }

    func setZMainHeight(zMainIndex: Int32): SmartRefreshSecondModel {
        this.zMainIndex = zMainIndex
        return this
    }

    func setFooterHeight(footerHeight: Float64): SmartRefreshSecondModel {
        this.footerHeight = footerHeight
        return this
    }

    func setCurrentMouseX(currentMouseX: Float64): SmartRefreshSecondModel {
        this.currentMouseX = currentMouseX
        return this
    }

    func getCurrentMouseX(): Float64 {
        return this.currentMouseX
    }

    func getBackgroundShadowColor(): Color {
        return this.backgroundShadowColor
    }

    public func setBackgroundShadowColor(backgroundShadowColor: Color): SmartRefreshSecondModel {
        this.backgroundShadowColor = backgroundShadowColor
        return this
    }

    func getHeaderRefreshId(): ?Timer {
        return this.headerRefreshId
    }

    func setHeaderRefreshId(headerRefreshId: Timer): SmartRefreshSecondModel {
        this.headerRefreshId = headerRefreshId
        return this
    }

    func getRefreshPosition(): Int64 {
        return this.refreshPosition
    }

    func setRefreshPosition(refreshPosition: Int64): SmartRefreshSecondModel {
        this.refreshPosition = refreshPosition
        return this
    }

    func getFixedContent(): Bool {
        return this.fixedContent
    }

    public func setFixedContent(fixedContent: Bool): SmartRefreshSecondModel {
        this.fixedContent = fixedContent
        return this
    }

    func getOffset(): Float64 { //下拉偏移量，标准为1
        if (this.headerHeight > this.initHeaderHeight) {
            return this.headerHeight / this.initHeaderHeight
        } else {
            return (this.headerHeight - this.latestYOffset) / this.initHeaderHeight
        }
    }

    public func setBackgroundColor(color: Color): SmartRefreshSecondModel { //设置主题色
        this.backgroundColor = color
        return this
    }

    func setRefreshCallback(callback: () -> Unit): SmartRefreshSecondModel { //设置头部刷新时的回调
        this.refreshHeaderCallback = callback
        return this
    }

    func setRefreshHeaderCallback(callback: () -> Unit): SmartRefreshSecondModel { //设置头部刷新时的回调
        this.refreshHeaderCallback = callback
        return this
    }

    func setRefreshBottomCallback(callback: () -> Unit): SmartRefreshSecondModel { //设置尾部刷新时的回调
        this.refreshBottomCallback = callback
        return this
    }

    public func getBackgroundColor(): Color {
        return this.backgroundColor
    }

    public func setNoInit(initRefreshing: Bool): SmartRefreshSecondModel {
        this.initRefreshing = initRefreshing
        return this
    }

    func setToRefreshDuration(toRefreshDuration: Duration): SmartRefreshSecondModel {
        this.toRefreshDuration = toRefreshDuration
        return this
    }

    func getToRefreshDuration(): Duration {
        return this.toRefreshDuration
    }

    public func setRefreshDuration(duration: Duration): SmartRefreshSecondModel {
        if (duration <= (0 * Duration.millisecond)) {
            this.refreshDuration = 1 * Duration.millisecond
        } else {
            this.refreshDuration = duration
        }
        return this
    }

    public func getRefreshDuration(): Duration {
        return refreshDuration
    }

    func setInitFooterHeight(initFooterHeight: Float64): SmartRefreshSecondModel {
        this.initFooterHeight = initFooterHeight
        return this
    }

    func getInitFooterHeight(): Float64 {
        return this.initFooterHeight
    }

    func setInitHeaderHeight(initHeaderHeight: Float64): SmartRefreshSecondModel {
        this.initHeaderHeight = initHeaderHeight
        return this
    }

    func getInitHeaderHeight(): Float64 {
        return this.initHeaderHeight
    }

    func setHeaderHeight(headerHeight: Float64): SmartRefreshSecondModel {
        this.headerHeight = headerHeight
        return this
    }

    func getHeaderHeight(): Float64 {
        return this.headerHeight
    }
}
