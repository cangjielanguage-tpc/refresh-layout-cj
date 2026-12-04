package smartrefresh.toprefresh

import ohos.state_macro_manage.*
import ohos.system_date_time.*
import std.sync.*
import std.time.*
import std.math.*
import ohos.concurrency.launch

import smartrefresh.utils.*

@Component
public class SmartRefreshForBezierRadar {
    @Link
    var smartModel: SmartRefreshForBezierRadarModel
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
    // 组件销毁后置为true，用于拦截已排队的launch任务，避免销毁后更新状态
    private var isDisposed: Bool = false
    // 保存刷新结束的一次性定时器，组件销毁时统一取消
    private var refreshFinishTimer: ?Timer = Option<Timer>.None
    private var refreshCloseTimer: ?Timer = Option<Timer>.None

    func refreshClose(location: RefreshLocationEnum) {
        needScroller = true
        smartModel.refreshState = RefreshStateEnum.NONE
    }

    protected override func aboutToAppear(): Unit {
        if (smartModel.initRefreshing) {
            scrollerInit()
        }
    }

    protected override func aboutToDisappear(): Unit {
        isDisposed = true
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
        smartModel.refreshHeaderDraw()

        if (smartModel.getRefreshFinishStopDuration().toMilliseconds() > 0) {
            refreshFinishTimer = Timer.once(smartModel.refreshDuration) {
                =>
                    launch {
                        if (isDisposed) {
                            return
                        }
                        smartModel.refreshState = RefreshStateEnum.REFRESH_FINISH
                    }
            }
        }

        refreshCloseTimer = Timer.once(smartModel.refreshDuration + smartModel.getRefreshFinishStopDuration()) {
            =>
                launch {
                    if (isDisposed) {
                        return
                    }
                    headerHeight = 0.0
                    smartModel.headerHeight = 0.0
                    headerIsVisibleLoadMore = false
                    refreshClose(RefreshLocationEnum.HEAD)
                    closeHeaderRefresh()
                }
        }
    }

    func build() {
        Column() {
            if (smartModel.headerIsRefresh) {
                if (smartModel.fixedContent && !smartModel.flyRefreshHeaderIsShow) {
                    Flex() {
                        header()
                    }.height(px2vp(headerHeight.px).getOrThrow().value).zIndex(smartModel.zHeaderIndex).visibility(
                        if (headerIsVisibleLoadMore && smartModel.enableRefresh) {
                        Visibility.Visible
                    } else {
                        Visibility.None
                    }).backgroundColor(smartModel.getBackgroundShadowColor()).width(100.percent)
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
                    case Edge.Top =>
                        smartModel.refreshHeaderDrawState = true
                        smartModel.refreshBottomDrawState = false
                        smartModel.scrollLocation = RefreshLocationEnum.HEAD
                    case Edge.Bottom =>
                        smartModel.refreshHeaderDrawState = false
                        smartModel.refreshBottomDrawState = true
                        smartModel.scrollLocation = RefreshLocationEnum.FOOT
                    case _ => ()
                }
            }).onScroll(
                {
                offset => if (smartModel.disableContentWhenRefresh && (smartModel.refreshState == RefreshStateEnum.
                    REFRESHING || smartModel.refreshState == RefreshStateEnum.REFRESH_FINISH)) {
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
        }.height(100.percent).onAreaChange({oldValuem, newValue =>})
    }

    func scrollerEventFunction() {
        if (smartModel.scrollLocation == RefreshLocationEnum.HEAD && needScroller) {
            needScroller = false
            smartModel.scrollerEndYOffset = 0.0
            smartModel.scrollerEndState = true
            headerHeight = smartModel.initHeaderHeight
            smartModel.headerHeight = smartModel.initHeaderHeight
        } else if (smartModel.scrollLocation == RefreshLocationEnum.FOOT && needScroller) {

        }
    }

    func contentEnableScroll(event: TouchEvent) {
        if (smartModel.refreshState == RefreshStateEnum.REFRESHING || smartModel.refreshState == RefreshStateEnum.
            REFRESH_FINISH) {
            if (smartModel.scrollLocation == RefreshLocationEnum.HEAD && smartModel.disableContentWhenRefresh) {
                touchEventFunction(event)
            } else {
                scrollerIsEnableRollWhenRefreshingFunction()
            }

            if (smartModel.scrollLocation == RefreshLocationEnum.FOOT && smartModel.disableContentWhenRefresh) {

            }
        } else {
            touchEventFunction(event)
        }
    }

    func scrollerIsEnableRollWhenRefreshingFunction() {
        if (smartModel.refreshState == RefreshStateEnum.REFRESHING || smartModel.refreshState == RefreshStateEnum.
            REFRESH_FINISH) {
            if (smartModel.scrollLocation == RefreshLocationEnum.HEAD) {
                if (!smartModel.disableContentWhenRefresh) {
                    scrollerIsEnableRollWhenRefreshing = false
                } else {
                    scrollerIsEnableRollWhenRefreshing = true
                }
            }
            if (smartModel.scrollLocation == RefreshLocationEnum.FOOT) {

            }
        } else {
            scrollerIsEnableRollWhenRefreshing = true
        }
    }

    func touchEventFunction(event: TouchEvent) {
        match (event.eventType) {
            case TouchType.Down =>
                headerHeight = 0.0
                smartModel.headerHeight = 0.0
                smartModel.initScrollerYOffset = smartModel.scroller.currentOffset().yOffset
                smartModel.downY = event.touches[0].y

            case TouchType.Move =>
                smartModel.currentMouseX = event.touches[0].screenX
                smartModel.downYOffset = event.touches[0].y - smartModel.downY

                if (smartModel.downYOffset > 0.0) {
                    smartModel.dragDirection = true
                } else {
                    smartModel.dragDirection = false
                }

                if (smartModel.scrollLocation == RefreshLocationEnum.FOOT && smartModel.dragDirection) {
                    smartModel.scrollLocation = RefreshLocationEnum.MIDDER
                }

                if (smartModel.dragDirection) {
                    if (smartModel.downYOffset > smartModel.initScrollerYOffset) {
                        headerIsVisibleLoadMore = true
                        footerIsVisibleLoadMore = false
                    }

                    if (smartModel.refreshHeaderDrawState && smartModel.headerHeight > (smartModel.initHeaderHeight /
                        2.0) && smartModel.refreshHeaderFinishState) {
                        smartModel.refreshHeaderDrawState = false
                        smartModel.refreshHeaderFinishState = false
                        smartModel.refreshHeaderDraw()
                    }
                    dragDownDirection_Move(event)
                }

            case TouchType.Up =>
                if (smartModel.dragDirection && headerIsVisibleLoadMore) {
                    dragDownDirection_UP(smartModel.downYOffset)
                } else if (!smartModel.dragDirection && footerIsVisibleLoadMore) {

                }
            case _ => ()
        }
    }

    func dragDownDirection_Move(event: TouchEvent) {
        match (smartModel.refreshState) {
            case RefreshStateEnum.NONE => smartModel.refreshState = RefreshStateEnum.TO_REFRESH

            case RefreshStateEnum.TO_REFRESH =>
                let dragOffsetY = abs(event.touches[0].y - smartModel.downY) + smartModel.srlHeaderInsetStart
                if (headerHeight <= smartModel.initHeaderHeight) {
                    headerHeight = dragOffsetY
                    smartModel.headerHeight = dragOffsetY
                }
                if (dragOffsetY > smartModel.initHeaderHeight) {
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

    func dragDownDirection_UP(downYOffsetParam: Float64) {
        if (smartModel.refreshState == RefreshStateEnum.NONE) {
            return
        }
        if (smartModel.refreshState == RefreshStateEnum.TO_REFRESH) {
            if (headerHeight < (smartModel.initHeaderHeight * smartModel.headerTriggerRate)) {
                headerIsVisibleLoadMore = false
                closeHeaderRefresh()
                refreshClose(RefreshLocationEnum.HEAD)
            } else {
                headerHeight = smartModel.initHeaderHeight
                smartModel.headerHeight = smartModel.initHeaderHeight
                needScroller = true
                smartModel.refreshState = RefreshStateEnum.REFRESHING

                if (smartModel.refreshTimeOut != 0) {
                    return
                }

                smartModel.refreshHeaderStartCallback()

                if (smartModel.getRefreshFinishStopDuration().toMilliseconds() > 0) {
                    refreshFinishTimer = Timer.once(smartModel.refreshDuration) {
                        =>
                            launch {
                                if (isDisposed) {
                                    return
                                }
                                smartModel.refreshState = RefreshStateEnum.REFRESH_FINISH
                            }
                    }
                }
                smartModel.setRefreshHeaderStopCallback({ => completeRefresh()})

                refreshCloseTimer = Timer.once(smartModel.refreshDuration + smartModel.getRefreshFinishStopDuration()) {
                    =>
                    launch {
                        if (isDisposed) {
                            return
                        }
                        smartModel.stopRefreshHeader()
                    }
                }
            }
        } else if (smartModel.refreshState == RefreshStateEnum.REFRESHING) {
            headerHeight = smartModel.initHeaderHeight
            smartModel.headerHeight = smartModel.initHeaderHeight
        }
    }

    func dragUpDirection_Move(event: TouchEvent) {}

    func dragUpDirection_UP(downYOffsetParam: Float64) {}

    func closeHeaderRefresh() {
        headerHeight = 0.0
        smartModel.headerHeight = 0.0
        smartModel.refreshHeaderDrawState = true
        smartModel.refreshBottomDrawState = false
        scrollerIsEnableRollWhenRefreshing = true
        smartModel.refreshHeaderFinish()
    }

    func closeFooterRefresh() {}

    func completeRefresh() {
        headerIsVisibleLoadMore = false
        refreshClose(RefreshLocationEnum.HEAD)
        smartModel.lastRefreshTime = DateTime.now()
        closeHeaderRefresh()
        smartModel.refreshHeaderDataCallback()
    }
}

@Observed
public class SmartRefreshForBezierRadarModel {
    let scroller: Scroller = Scroller()

    @Publish
    var headerHeight: Float64 = 10.0
    @Publish
    var initHeaderHeight: Float64 = 300.0

    @Publish
    var initRefreshing: Bool = true
    @Publish
    var refreshState: RefreshStateEnum = RefreshStateEnum.NONE
    @Publish
    var refreshDuration: Duration = 5000 * Duration.millisecond

    @Publish
    var latestYOffset: Float64 = 0.0
    @Publish
    var currentMouseX: Float64 = 0.0

    @Publish
    var enableHorizontalDrag: Bool = false
    @Publish
    var backWaveColor: Color = Color(0x0000FF)
    @Publish
    var radarFillColor: Color = Color(0xADD8E6)

    @Publish
    var refreshFinishStopDuration: Duration = 1000 * Duration.millisecond

    @Publish
    var refreshPosition: RefreshPositionEnum = RefreshPositionEnum.TOP_AND_BOTTOM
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
    var zHeaderIndex: Int32 = 2
    @Publish
    var zMainIndex: Int32 = 2
    @Publish
    var zFooterIndex: Int32 = 2

    @Publish
    var backgroundShadowColor: Color = Color.GRAY
    @Publish
    var enableRefresh: Bool = true
    @Publish
    var scrollLocation: RefreshLocationEnum = RefreshLocationEnum.HEAD
    @Publish
    var disableContentWhenRefresh: Bool = false
    @Publish
    var scrollerEndYOffset: Float64 = 0.0
    @Publish
    var scrollerEndState: Bool = false

    @Publish
    var dragDirection: Bool = true
    @Publish
    var srlHeaderInsetStart: Float64 = 0.0
    @Publish
    var srlFooterInsetStart: Float64 = 0.0
    @Publish
    var dragRate: Float64 = 1.0
    @Publish
    var headerMaxDragRate: Float64 = 0.8
    @Publish
    var headerTriggerRate: Float64 = 1.0

    @Publish
    var downY: Float64 = 0.0
    @Publish
    var downYOffset: Float64 = 0.0
    @Publish
    var initScrollerYOffset: Float64 = 0.0

    @Publish
    var refreshHeaderDrawState: Bool = false
    var refreshHeaderDraw: () -> Unit = {=>}

    @Publish
    var refreshHeaderFinishState: Bool = false
    var refreshHeaderFinish: () -> Unit = {=>}

    var refreshHeaderStartCallback: () -> Unit = {=>}
    var refreshHeaderStopCallback: () -> Unit = {=>}

    var refreshHeaderDataCallback: () -> Unit = {=>}
    var refreshHeaderFinishCallback: () -> Unit = {=>}

    @Publish
    var refreshBottomDrawState: Bool = false
    @Publish
    var refreshTimeOut: Int64 = 0
    @Publish
    var lastRefreshTime: DateTime = DateTime.now()

    /**
     * Automatically trigger this method when refreshing starts
     * (Methods suitable for incoming data requests)
     *
     * @param callback The method to trigger
     * @return SmartRefreshForBezierRadarModel Current SmartRefreshForBezierRadarModel instance object
     */
    public func setRefreshHeaderStartCallback(callback: () -> Unit): SmartRefreshForBezierRadarModel {
        refreshHeaderStartCallback = callback
        return this
    }

    /**
     * End the head refresh animation
     * (It is generally called after obtaining the refresh data)
     */
    public func stopRefreshHeader(): Unit {
        refreshHeaderStopCallback()
    }

    func setRefreshHeaderStopCallback(callback: () -> Unit): SmartRefreshForBezierRadarModel {
        refreshHeaderStopCallback = callback
        return this
    }

    func setEnableHorizontalDrag(enableHorizontalDrag: Bool): SmartRefreshForBezierRadarModel {
        this.enableHorizontalDrag = enableHorizontalDrag
        return this
    }

    func getEnableHorizontalDrag(): Bool {
        return this.enableHorizontalDrag
    }

    func setBackWaveColor(backWaveColor: Color): SmartRefreshForBezierRadarModel {
        this.backWaveColor = backWaveColor
        return this
    }

    func getBackWaveColor(): Color {
        return backWaveColor
    }

    func setRadarFillColor(radarFillColor: Color): SmartRefreshForBezierRadarModel {
        this.radarFillColor = radarFillColor
        return this
    }

    func getRadarFillColor(): Color {
        return radarFillColor
    }

    func setNoInit(initRefreshing: Bool): SmartRefreshForBezierRadarModel {
        this.initRefreshing = initRefreshing
        return this
    }
    
    func setRefreshHeaderDraw(callback: () -> Unit): SmartRefreshForBezierRadarModel {
        refreshHeaderDraw = callback
        return this
    }
    
    func setRefreshHeaderFinish(callback: () -> Unit): SmartRefreshForBezierRadarModel {
        refreshHeaderFinish = callback
        return this
    }

    func setRefreshHeaderDataCallback(callback: () -> Unit): SmartRefreshForBezierRadarModel {
        refreshHeaderDataCallback = callback
        return this
    }

    func setRefreshHeaderFinishCallback(callback: () -> Unit): SmartRefreshForBezierRadarModel {
        refreshHeaderFinishCallback = callback
        return this
    }

    func getRefreshState(): RefreshStateEnum {
        return refreshState
    }

    func setRefreshState(refreshState: RefreshStateEnum): SmartRefreshForBezierRadarModel {
        this.refreshState = refreshState
        return this
    }

    func isFinishRefresh(): Bool {
        if (refreshState == RefreshStateEnum.REFRESHING) {
            true
        } else {
            false
        }
    }

    func setRefreshDuration(refreshDuration: Int64): SmartRefreshForBezierRadarModel {
        this.refreshDuration = refreshDuration * Duration.millisecond
        return this
    }

    func getRefreshDuration(): Int64 {
        return Int64(refreshDuration / Duration.millisecond)
    }

    func getOffset(): Float64 {
        if (headerHeight > initHeaderHeight) {
            return headerHeight / initHeaderHeight
        } else {
            return (headerHeight - latestYOffset) / initHeaderHeight
        }
    }

    func setInitHeaderHeight(initHeaderHeight: Float64): SmartRefreshForBezierRadarModel {
        this.initHeaderHeight = initHeaderHeight
        return this
    }

    func getInitHeaderHeight(): Float64 {
        return initHeaderHeight
    }

    func setHeaderHeight(headerHeight: Float64): SmartRefreshForBezierRadarModel {
        this.headerHeight = headerHeight
        return this
    }

    func getHeaderHeight(): Float64 {
        return headerHeight
    }

    func setCurrentMouseX(currentMouseX: Float64): SmartRefreshForBezierRadarModel {
        this.currentMouseX = currentMouseX
        return this
    }

    func getCurrentMouseX(): Float64 {
        return currentMouseX
    }

    func setRefreshFinishStopDuration(refreshFinishStopDuration: Duration): SmartRefreshForBezierRadarModel {
        this.refreshFinishStopDuration = refreshFinishStopDuration
        return this
    }

    func getRefreshFinishStopDuration(): Duration {
        return refreshFinishStopDuration
    }

    func setRefreshPosition(refreshPosition: RefreshPositionEnum): SmartRefreshForBezierRadarModel {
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

    func setFixedContent(fixedContent: Bool): SmartRefreshForBezierRadarModel {
        this.fixedContent = fixedContent
        return this
    }

    func setZHeaderIndex(zHeaderIndex: Int32): SmartRefreshForBezierRadarModel {
        this.zHeaderIndex = zHeaderIndex
        return this
    }

    func setZFooterIndex(zFooterIndex: Int32): SmartRefreshForBezierRadarModel {
        this.zFooterIndex = zFooterIndex
        return this
    }

    func setZMainIndex(zMainIndex: Int32): SmartRefreshForBezierRadarModel {
        this.zMainIndex = zMainIndex
        return this
    }

    func setBackgroundShadowColor(backgroundShadowColor: Color): SmartRefreshForBezierRadarModel {
        this.backgroundShadowColor = backgroundShadowColor
        return this
    }

    func getBackgroundShadowColor(): Color {
        return backgroundShadowColor
    }

    func setEnableRefresh(enableRefresh: Bool): SmartRefreshForBezierRadarModel {
        this.enableRefresh = enableRefresh
        return this
    }

    func getEnableRefresh(): Bool {
        return enableRefresh
    }

    func setDisableContentWhenRefresh(disableContentWhenRefresh: Bool): SmartRefreshForBezierRadarModel {
        this.disableContentWhenRefresh = disableContentWhenRefresh
        return this
    }

    func getDisableContentWhenRefresh(): Bool {
        return this.disableContentWhenRefresh
    }

    func getDownYOffset(): Float64 {
        return downYOffset
    }

    func setHeaderTriggerRate(headerTriggerRate: Float64): SmartRefreshForBezierRadarModel {
        this.headerTriggerRate = headerTriggerRate
        return this
    }

    func getLastRefreshTime(): DateTime {
        return lastRefreshTime
    }
}
