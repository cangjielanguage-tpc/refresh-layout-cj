package smartrefresh.toprefresh

import ohos.base.*
import ohos.component.*
import ohos.state_manage.*
import ohos.state_macro_manage.*
import ohos.display.*
import std.sync.*
import std.time.*
import std.math.*
import smartrefresh.utils.*
import ohos.concurrency.launch

@Component
public class SmartRefreshForStoreHouse {
    @Link
    var smartModel: SmartRefreshForStoreHouseModel
    @BuilderParam
    var header: () -> Unit
    @BuilderParam
    var mainContent: () -> Unit
    @BuilderParam
    var footer: () -> Unit

    @State
    var headerIsVisibleLoadMore: Bool = true
    @State
    var footerIsVisibleLoadMore: Bool = false
    @State
    var headerHeight: Float64 = 0.0
    @State
    var footerHeight: Float64 = 0.0
    @State
    var scrollerIsEnableRollWhenRefreshing: Bool = true
    @State
    var scrollHeight: Float64 = 0.0
    @State
    var scrollHeightPercentage: Length = 100.percent

    private var needScroller: Bool = false
    private var scrollAreaChangeHeight: Float64 = 0.0
    private var columnAreaChangeHeight: Float64 = 0.0
    private var refreshFinishTimer: ?Timer = Option<Timer>.None
    private var refreshCloseTimer: ?Timer = Option<Timer>.None

    func refreshClose(location: RefreshLocationEnum) { // 重置Scroller
        needScroller = true
        smartModel.refreshState = RefreshStateEnum.NONE
    }

    protected override func aboutToAppear(): Unit {
        if (smartModel.initRefreshing) {
            scrollerInit()
        }
    }

    protected override func aboutToDisappear(): Unit {
        refreshFinishTimer?.cancel()
        refreshFinishTimer = Option<Timer>.None
        refreshCloseTimer?.cancel()
        refreshCloseTimer = Option<Timer>.None
    }

    func scrollerInit() {
        headerIsVisibleLoadMore = true
        headerHeight = smartModel.initHeaderHeight
        smartModel.headerHeight = headerHeight
        smartModel.refreshState = RefreshStateEnum.REFRESHING

        smartModel.refreshHeaderCallback()

        if (smartModel.getRefreshFinishStopDuration().toMilliseconds() > 0) {
            // 刷新结束过后停留一定时间
            scheduleRefreshFinish()
        }

        // 延迟之后关闭头部刷新效果
        scheduleRefreshClose(false)
    }

    private func scheduleRefreshFinish() {
        refreshFinishTimer?.cancel()
        refreshFinishTimer = Option<Timer>.None
        if (smartModel.getRefreshFinishStopDuration().toMilliseconds() > 0) {
            refreshFinishTimer = Timer.once(smartModel.refreshDuration) {
                =>
                launch {
                    smartModel.refreshState = RefreshStateEnum.REFRESH_FINISH
                    refreshFinishTimer = Option<Timer>.None
                }
            }
        }
    }

    private func scheduleRefreshClose(updateRefreshData: Bool) {
        refreshCloseTimer?.cancel()
        refreshCloseTimer = Option<Timer>.None
        refreshCloseTimer = Timer.once(
            smartModel.refreshDuration + smartModel.getRefreshFinishStopDuration()
        ) {
            =>
            launch {
                headerIsVisibleLoadMore = false
                refreshClose(RefreshLocationEnum.HEAD)
                if (updateRefreshData) {
                    smartModel.lastRefreshTime = DateTime.now()
                }
                closeHeaderRefresh()
                if (updateRefreshData) {
                    smartModel.refreshHeaderDataCallback()
                }
                refreshCloseTimer = Option<Timer>.None
            }
        }
    }

    func build() {
        Column() {
            if (smartModel.headerIsRefresh) {
                if (smartModel.fixedContent && !smartModel.flyRefreshHeaderIsShow) {
                    Flex() {
                        header()
                    }.height(px2vp(headerHeight.px)?.value).zIndex(
                        smartModel.zHeaderIndex).visibility(
                        if (headerIsVisibleLoadMore && smartModel.enableRefresh) {
                        Visibility.Visible
                    } else {
                        Visibility.None
                    }).backgroundColor(smartModel.getBackgroundShadowColor())
                }
            }

            Scroll(smartModel.scroller) {
                Column() {
                    mainContent()
                }.onAreaChange({
                    oldValue, newValue =>
                })
            }.enabled(scrollerIsEnableRollWhenRefreshing).height(scrollHeightPercentage).align(Alignment.Top).
                onScrollEdge(
                {
                side => match (side) {
                    case Edge.Top => // 滑动到顶部
                        smartModel.refreshHeaderCallbackState = true
                        smartModel.refreshBottomCallbackState = false
                        smartModel.scrollLocation = RefreshLocationEnum.HEAD
                    case Edge.Bottom => // 滑动到底部
                        smartModel.refreshHeaderCallbackState = false
                        smartModel.refreshBottomCallbackState = true
                        smartModel.scrollLocation = RefreshLocationEnum.FOOT
                    case _ => ()
                }
            }).onScroll(
                {
                offset => if (smartModel.disableContentWhenRefresh && (smartModel.refreshState == RefreshStateEnum.
                    REFRESHING || smartModel.refreshState == RefreshStateEnum.REFRESH_FINISH)) {
                // 设置下拉刷新过程中不可以拖动
                } else {
                    if (smartModel.fixedContent != smartModel.oldFixedContent) {
                        needScroller = true
                        smartModel.oldFixedContent = smartModel.fixedContent
                    }
                    smartModel.latestYOffset = smartModel.scroller.currentOffset().yOffset
                    scrollerEventFunction()
                }
            }).onTouch({
                event => contentEnableScroll(event)
            })

        // 尾部刷新

        }.height(100.percent).onAreaChange({oldValuem, newValue =>})
    }

    // 对头部刷新时可以滚动的情况单独增加处理
    func contentEnableScroll(event: TouchEvent) {
        if (smartModel.refreshState == RefreshStateEnum.REFRESHING
            || smartModel.refreshState == RefreshStateEnum.REFRESH_FINISH) {
            if (smartModel.scrollLocation == RefreshLocationEnum.HEAD && smartModel.disableContentWhenRefresh) {
                touchEventFunction(event)
            } else {
                scrollerIsEnableRollWhenRefreshingFunction()
            }

            if (smartModel.scrollLocation == RefreshLocationEnum.FOOT && smartModel.disableContentWhenRefresh) {
                // 尾部相关 暂时省略
            }
        } else {
            touchEventFunction(event)
        }
    }

    // 刷新过程中是否可以滚动列表
    func scrollerIsEnableRollWhenRefreshingFunction() {
        if (smartModel.refreshState == RefreshStateEnum.REFRESHING
            || smartModel.refreshState == RefreshStateEnum.REFRESH_FINISH) {
            if (smartModel.scrollLocation == RefreshLocationEnum.HEAD) {
                if (!smartModel.disableContentWhenRefresh) {
                    scrollerIsEnableRollWhenRefreshing = false
                } else {
                    scrollerIsEnableRollWhenRefreshing = true
                }
            }
            if (smartModel.scrollLocation == RefreshLocationEnum.FOOT) {
                // 尾部相关 暂时省略
            }
        } else {
            scrollerIsEnableRollWhenRefreshing = true
        }
    }

    // 滑动事件处理
    func scrollerEventFunction() {
        if (smartModel.scrollLocation == RefreshLocationEnum.HEAD && needScroller) {
            needScroller = false
            smartModel.scrollerEndYOffset = 0.0
            smartModel.scrollerEndState = true
            headerHeight = smartModel.initHeaderHeight
            smartModel.headerHeight = smartModel.initHeaderHeight
        } else if (smartModel.scrollLocation == RefreshLocationEnum.FOOT && needScroller) {
            // 尾部相关 暂时省略
        }
    }

    // 触摸事件处理
    func touchEventFunction(event: TouchEvent) {
        match (event.eventType) {
            case TouchType.Down => // 手指按下
                headerHeight = 0.0
                smartModel.headerHeight = 0.0
                smartModel.initScrollerYOffset = smartModel.scroller.currentOffset().yOffset
                // 记录按下的y坐标 这里的坐标是相当于当前触摸控件的左上角
                smartModel.downY = event.touches[0].y

            case TouchType.Move => // 手指移动
                smartModel.currentMouseX = event.touches[0].screenX
                smartModel.downYOffset = event.touches[0].y - smartModel.downY
                // 记录拖拽方向
                if (smartModel.downYOffset > 0.0) {
                    smartModel.dragDirection = true
                } else {
                    smartModel.dragDirection = false
                }
                // 到达底部，继续向下拖动，清除到达底部的标识
                if (smartModel.scrollLocation == RefreshLocationEnum.FOOT && smartModel.dragDirection) {
                    smartModel.scrollLocation = RefreshLocationEnum.MIDDER
                }
                // 下拉方向判断是否是头部刷新
                if (smartModel.dragDirection) {
                    if (smartModel.downYOffset > smartModel.initScrollerYOffset) {
                        headerIsVisibleLoadMore = true
                        footerIsVisibleLoadMore = false
                    }

                    var tmp = smartModel.headerHeight > (smartModel.initHeaderHeight / 2.0)
                    // 下拉头部刷新样式回调
                    if (smartModel.refreshHeaderCallbackState && smartModel.headerHeight > (smartModel.initHeaderHeight /
                        2.0) && smartModel.refreshHeaderFinishCallbackState) {
                        smartModel.refreshHeaderCallbackState = false
                        smartModel.refreshHeaderFinishCallbackState = false
                        smartModel.refreshHeaderCallback()
                    }
                    dragDownDirection_Move(event)
                } else { // 尾部刷新

                }
            case TouchType.Up => if (smartModel.dragDirection && headerIsVisibleLoadMore) {
                dragDownDirection_UP(smartModel.downYOffset)
            } else if (!smartModel.dragDirection && footerIsVisibleLoadMore) {
                // 尾部刷新暂时省略
            }
            case _ => ()
        }
    }

    // 下拉移动
    func dragDownDirection_Move(event: TouchEvent) {
        match (smartModel.refreshState) {
            case RefreshStateEnum.NONE => smartModel.refreshState = RefreshStateEnum.TO_REFRESH

            case RefreshStateEnum.TO_REFRESH =>
                let dragOffsetY = abs(event.touches[0].y - smartModel.downY) + smartModel.srlHeaderInsetStart
                if (headerHeight <= smartModel.initHeaderHeight) {
                    headerHeight = dragOffsetY
                    smartModel.headerHeight = dragOffsetY
                }
                if (dragOffsetY > smartModel.initHeaderHeight) { // 下拉超过默认值
                    headerHeight = smartModel.initHeaderHeight + (pow(dragOffsetY - smartModel.initHeaderHeight,
                        smartModel.dragRate))
                    smartModel.headerHeight = headerHeight
                }
                smartModel.refreshState = RefreshStateEnum.TO_REFRESH

            case RefreshStateEnum.REFRESHING => if ((event.touches[0].y - smartModel.downY) > 0.0) {
                headerHeight = smartModel.initHeaderHeight + (pow(event.touches[0].y - smartModel.downY,
                    smartModel.dragRate))
                smartModel.headerHeight = headerHeight
            }

            case RefreshStateEnum.REFRESH_FINISH => ()
        }
    }

    // 下拉结束
    func dragDownDirection_UP(downYOffsetParam: Float64) {
        if (smartModel.refreshState == RefreshStateEnum.NONE) {
            return
        }
        if (smartModel.refreshState == RefreshStateEnum.TO_REFRESH) {
            // 未下滑到指定位置则不刷新(头部高度小于默认高度)
            if (headerHeight < (smartModel.initHeaderHeight * smartModel.headerTriggerRate)) {
                headerIsVisibleLoadMore = false // 小于头部固定高度时，则隐藏头部
                closeHeaderRefresh() // 关闭头部刷新效果
                refreshClose(RefreshLocationEnum.HEAD)
            } else {
                headerHeight = smartModel.initHeaderHeight // 重置头部高度
                smartModel.headerHeight = smartModel.initHeaderHeight
                needScroller = true
                smartModel.refreshState = RefreshStateEnum.REFRESHING // 更改为刷新态
                if (refreshCloseTimer != Option<Timer>.None) {
                    return
                }

                scheduleRefreshFinish()
                scheduleRefreshClose(true)
            }
        } else if (smartModel.refreshState == RefreshStateEnum.REFRESHING) {
            headerHeight = smartModel.initHeaderHeight
            smartModel.headerHeight = smartModel.initHeaderHeight
        }
    }

    // 滚动结束，关闭头部刷新
    // 这里要加上滚动回顶部的效果
    func closeHeaderRefresh() {
        // 高度可能需要使用定时器逐步减小数值，并且要加一个判断，回滚过程中如果再次下拉就不在继续回滚
        headerHeight = 0.0
        smartModel.headerHeight = 0.0
        smartModel.refreshHeaderCallbackState = true
        smartModel.refreshBottomCallbackState = false
        // 结束刷新，设置scroll可以滚动
        scrollerIsEnableRollWhenRefreshing = true
        // 调用结束绘制方法
        smartModel.refreshHeaderFinishCallback()
    }
}

@Observed
public class SmartRefreshForStoreHouseModel {
    var scroller: Scroller = Scroller()

    @Publish
    var demand: StoreHouseDemandEnum = DEMAND_E

    @Publish
    var initRefreshing: Bool = true
    @Publish
    var refreshState: RefreshStateEnum = RefreshStateEnum.NONE
    @Publish
    var refreshDuration: Duration = 5000 * Duration.millisecond // 5000 * Duration.millisecond // 刷新态持续时间
    @Publish
    var refreshFinishStopDuration: Duration = 1000 * Duration.millisecond // 1000 * Duration.millisecond

    @Publish
    var textColor: Color = Color.RED
    @Publish
    var backgroundShadowColor: Color = Color.GRAY
    @Publish
    var color: Color = Color.GRAY

    @Publish
    var headerHeight: Float64 = 10.0 // 实际头部高度
    @Publish
    var initHeaderHeight: Float64 = 300.0 // 标准头部高度
    @Publish
    var latestYOffset: Float64 = 0.0 // y轴移动距离
    @Publish
    var currentMouseX: Float64 = 0.0 // 下拉中鼠标的X轴坐标

    @Publish
    var headerIsRefresh: Bool = true
    @Publish
    var footerIsRefresh: Bool = true
    @Publish
    var fixedContent: Bool = true
    @Publish
    var oldFixedContent: Bool = true
    @Publish
    var flyRefreshHeaderIsShow: Bool = false

    @Publish
    var enableRefresh: Bool = true // 是否开启下拉刷新功能（默认true）

    @Publish
    var scrollLocation: RefreshLocationEnum = RefreshLocationEnum.HEAD
    @Publish
    var scrollerEndYOffset: Float64 = 0.0 // 和scrollerEndState结合使用
    @Publish
    var scrollerEndState: Bool = false // 和scrollerEndYOffset结合使用
    @Publish
    var disableContentWhenRefresh: Bool = false // 下拉过程是否支持列表滚动

    @Publish
    var downY: Float64 = 0.0
    @Publish
    var downYOffset: Float64 = 0.0
    @Publish
    var initScrollerYOffset: Float64 = 0.0

    @Publish
    var dragDirection: Bool = true // true下拉  false上拉
    @Publish
    var dragRate: Float64 = 1.0 // 显示拖动高度/真实拖动高度（默认0.5，阻尼效果）
    @Publish
    var srlHeaderInsetStart: Float64 = 0.0 // Header的起始偏移量
    @Publish
    var srlFooterInsetStart: Float64 = 0.0 // Footer的起始偏移量
    @Publish
    var headerTriggerRate: Float64 = 1.0

    @Publish
    var zHeaderIndex: Int32 = 2
    @Publish
    var zMainIndex: Int32 = 2
    @Publish
    var zFooterIndex: Int32 = 2

    @Publish
    var refreshPosition: RefreshPositionEnum = RefreshPositionEnum.TOP_AND_BOTTOM

    // 头部刷新是否有回调方法
    @Publish
    var refreshHeaderCallbackState: Bool = false
    // 头部刷新是否结束
    @Publish
    var refreshHeaderFinishCallbackState: Bool = false
    // 头部刷新回调
    var refreshHeaderCallback: () -> Unit = {=>}
    // 头部刷新数据时的回调
    var refreshHeaderDataCallback: () -> Unit = {=>}
    // 头部刷新结束时回调
    var refreshHeaderFinishCallback: () -> Unit = {=>}

    // 尾部刷新是否有回调方法
    @Publish
    var refreshBottomCallbackState: Bool = false

    @Publish
    var lastRefreshTime: DateTime = DateTime.now()

    public func setDemand(demand: StoreHouseDemandEnum): SmartRefreshForStoreHouseModel {
        this.demand = demand
        return this
    }

    func getDemand(): StoreHouseDemandEnum {
        return demand
    }

    // 设置头部刷新时的回调
    func setRefreshHeaderCallback(callback: () -> Unit): SmartRefreshForStoreHouseModel {
        refreshHeaderCallback = callback
        return this
    }

    // 设置头部刷新数据时的回调
    func setRefreshHeaderDataCallback(callback: () -> Unit): SmartRefreshForStoreHouseModel {
        refreshHeaderDataCallback = callback
        return this
    }

    // 设置头部刷新结束时的回调
    func setRefreshHeaderFinishCallback(callback: () -> Unit): SmartRefreshForStoreHouseModel {
        refreshHeaderFinishCallback = callback
        return this
    }

    func isFinishRefresh(): Bool {
        return if (refreshState == RefreshStateEnum.REFRESHING) {
            true
        } else {
            false
        }
    }

    func getRefreshState(): RefreshStateEnum {
        return refreshState
    }

    public func setTextColor(color: Color): SmartRefreshForStoreHouseModel {
        this.textColor = color
        return this
    }

    func getTextColor(): Color {
        return textColor
    }

    func getOffset(): Float64 {
        if (headerHeight > initHeaderHeight) {
            return headerHeight / initHeaderHeight
        } else {
            return (headerHeight - latestYOffset) / initHeaderHeight
        }
    }

    func setInitHeaderHeight(initHeaderHeight: Float64): SmartRefreshForStoreHouseModel {
        this.initHeaderHeight = initHeaderHeight
        return this
    }

    func getInitHeaderHeight(): Float64 {
        return initHeaderHeight
    }

    func setRefreshFinishStopDuration(refreshFinishStopDuration: Duration): SmartRefreshForStoreHouseModel {
        this.refreshFinishStopDuration = refreshFinishStopDuration
        return this
    }

    func getRefreshFinishStopDuration(): Duration {
        return refreshFinishStopDuration
    }

    func setRefreshDuration(refreshDuration: Int64): SmartRefreshForStoreHouseModel {
        //        this.refreshDuration = refreshDuration * Duration.millisecond
        return this
    }

    func getRefreshDuration(): Int64 {
        //        return Int64(refreshDuration / Duration.millisecond)
        return 0
    }

    func getDownYOffset(): Float64 {
        return downYOffset
    }

    func setCurrentMouseX(currentMouseX: Float64): SmartRefreshForStoreHouseModel {
        this.currentMouseX = currentMouseX
        return this
    }

    func getCurrentMouseX(): Float64 {
        return currentMouseX
    }

    func setHeaderTriggerRate(headerTriggerRate: Float64): SmartRefreshForStoreHouseModel {
        this.headerTriggerRate = headerTriggerRate
        return this
    }

    // 获取上次刷新时间
    func getLastRefreshTime(): DateTime {
        return lastRefreshTime
    }

    func setRefreshPosition(refreshPosition: RefreshPositionEnum): SmartRefreshForStoreHouseModel {
        this.refreshPosition = refreshPosition
        if (refreshPosition == RefreshPositionEnum.TOP) {
            headerIsRefresh = true
            footerIsRefresh = false
        }
        if (refreshPosition == RefreshPositionEnum.BOTTOM) {
            headerIsRefresh = false
            footerIsRefresh = true
        }
        if (refreshPosition == RefreshPositionEnum.TOP_AND_BOTTOM) {
            headerIsRefresh = true
            footerIsRefresh = true
        }
        return this
    }

    func getRefreshPosition(): RefreshPositionEnum {
        return refreshPosition
    }

    func getFixedContent(): Bool {
        return fixedContent
    }

    func setFixedContent(fixedContent: Bool): SmartRefreshForStoreHouseModel {
        this.fixedContent = fixedContent
        return this
    }

    func setZHeaderIndex(zHeaderIndex: Int32): SmartRefreshForStoreHouseModel {
        this.zHeaderIndex = zHeaderIndex
        return this
    }

    func setZFooterIndex(zFooterIndex: Int32): SmartRefreshForStoreHouseModel {
        this.zFooterIndex = zFooterIndex
        return this
    }

    func setZMainIndex(zMainIndex: Int32): SmartRefreshForStoreHouseModel {
        this.zMainIndex = zMainIndex
        return this
    }

    func setBackgroundShadowColor(backgroundShadowColor: Color): SmartRefreshForStoreHouseModel {
        this.backgroundShadowColor = backgroundShadowColor
        return this
    }

    func getBackgroundShadowColor(): Color {
        return backgroundShadowColor
    }

    public func setColor(color: Color): SmartRefreshForStoreHouseModel {
        this.color = color
        return this
    }

    public func getColor(): Color {
        return color
    }
}
