package smartrefresh.toprefresh

import ohos.state_macro_manage.*
import ohos.system_date_time.*
import std.sync.*
import std.time.*
import ohos.state_manage.*
import std.math.*
import smartrefresh.utils.*
import ohos.concurrency.launch

@Component
public class SmartRefreshForFlyRefresh {
    @Link
    var modelFly: SmartRefreshForFlyRefreshModel
    @BuilderParam
    var header: () -> Unit
    @BuilderParam
    var mainContent: () -> Unit
    @BuilderParam
    var footer: () -> Unit
    @State
    var needScroller: Bool = false
    @State
    var headerIsVisibleLoadMore: Bool = true
    @State
    var footerIsVisibleLoadMore: Bool = false
    var index: Int64 = 0

    func refreshClose(location: RefreshLocationEnum) {
        needScroller = true
        modelFly.refreshState = RefreshStateEnum.NONE
    }

    func binaryOperation(condition: Bool, leftOp: Float64, rightOp: Float64): Float64 {
        if (condition) {
            return leftOp
        }
        return rightOp
    }

    func binaryOperationVisibility(condition: Bool): Visibility {
        if (condition) {
            return Visibility.Visible
        }
        return Visibility.None
    }

    func build() {
        Column() {
            if (modelFly.expand) {
                Flex(FlexParams(alignItems: ItemAlign.End)) {
                    Text(modelFly.titleName).width(100.percent).fontColor(Color.WHITE).padding(30).fontSize(55)
                }.height(modelFly.tempTitleHeight).backgroundColor(modelFly.backgroundColor)
            }
            if (modelFly.flyRefreshHeaderIsShow) { // for FlyRefreshHeader
                Flex(FlexParams(alignItems: ItemAlign.End)) {
                    header()
                }.height(
                    binaryOperation(modelFly.headerHeight > modelFly.initHeaderHeight, modelFly.headerHeight,
                    modelFly.initHeaderHeight)).zIndex(modelFly.zHeaderIndex).backgroundColor(
                    modelFly.getBackgroundShadowColor())
            }
            Column() {
                Stack(Alignment.Top) {
                    if (!modelFly.fixedContent) {
                        Flex() {
                            header()
                        }.height(modelFly.headerHeight).zIndex(modelFly.zHeaderIndex).backgroundColor(
                            modelFly.getBackgroundShadowColor()).visibility(
                            binaryOperationVisibility(headerIsVisibleLoadMore))
                    }
                    Scroll(modelFly.scroller) {
                        Column() {
                            if (needScroller) { //重置Scroller
                                Text("0").visibility(Visibility.None)
                            } else {
                                Text("1").visibility(Visibility.None)
                            }
                            if (modelFly.fixedContent && !modelFly.flyRefreshHeaderIsShow) {
                                Flex() {
                                    header()
                                }.height(modelFly.headerHeight).zIndex(modelFly.zHeaderIndex).backgroundColor(
                                    modelFly.getBackgroundShadowColor()).visibility(
                                    binaryOperationVisibility(headerIsVisibleLoadMore))
                            }
                            Flex() {
                                mainContent()
                            }.zIndex(modelFly.zMainIndex)
                            Flex() {
                                footer()
                            }.height(modelFly.footerHeight).zIndex(modelFly.zFooterIndex).backgroundColor(
                                modelFly.getBackgroundShadowColor()).visibility(
                                binaryOperationVisibility(footerIsVisibleLoadMore))
                        }.width(100.percent)
                    }.scrollable(ScrollDirection.Vertical).scrollBar(BarState.Off).onScrollEdge(
                        {
                        edge => match (edge) {
                            case Edge.Top =>
                                modelFly.refreshHeaderCallbackState = true
                                modelFly.refreshBottomCallbackState = false
                                modelFly.scrollLocation = RefreshLocationEnum.HEAD
                            case Edge.Top =>
                                if (modelFly.dragArriveBottomEdgeState) {
                                    modelFly.dragArriveBottomEdgeState = false
                                    modelFly.refreshBottomCallbackState = true
                                    modelFly.refreshHeaderCallbackState = false
                                    modelFly.firstArriveBottomEdgeOffsetY = modelFly.scroller.currentOffset().yOffset
                                }
                                modelFly.scrollLocation = RefreshLocationEnum.FOOT
                            case _ => index++
                        }
                    }).onScroll(
                        {
                            offset =>
                            if (modelFly.fixedContent != modelFly.oldFixedContent) { //内容固定
                                needScroller = true
                                modelFly.oldFixedContent = modelFly.fixedContent
                            }
                            modelFly.latestYOffset = modelFly.scroller.currentOffset().yOffset
                            if (modelFly.initRefreshing) { //初始化刷新
                                scrollerInit()
                            }
                            scrollerEventFunction()
                        }
                    ).onScrollEnd(
                        {
                        => if (modelFly.scrollerEndState) {
                            modelFly.scrollerEndState = false
                            modelFly.scroller.scrollTo(
                                xOffset: 0.0,
                                yOffset: modelFly.scrollerEndYOffset,
                                duration: 10.0,
                                curve: Curve.Ease
                            )
                        }
                    }).onTouch({
                        event => touchEventFunction(event)
                    })
                }
            }
        }
    }

    func scrollerInit() {
        modelFly.initRefreshing = false
        headerIsVisibleLoadMore = true
        modelFly.headerHeight = modelFly.initHeaderHeight
        modelFly.refreshState = RefreshStateEnum.REFRESHING
        modelFly.scroller.scrollTo(
            xOffset: 0.px,
            yOffset: 0.px,
            duration: 10.0,
            curve: Curve.Ease
        )
        modelFly.refreshHeaderCallback()
        modelFly.refreshTimeOut = Timer.once(modelFly.refreshDuration) {
            =>
            launch {
                headerIsVisibleLoadMore = false
                refreshClose(RefreshLocationEnum.HEAD)
                modelFly.refreshTimeOut = Option<Timer>.None
            }
        }
    }

    func scrollerEventFunction() {
        if (modelFly.scrollLocation == RefreshLocationEnum.HEAD && needScroller) {
            closeHeaderRefresh()
            needScroller = false
            modelFly.scrollerEndYOffset = 0.0
            modelFly.scrollerEndState = true
            modelFly.scroller.scrollTo(
                xOffset: 0.px,
                yOffset: 0.px,
                duration: modelFly.toRefreshDuration,
                curve: Curve.Ease
            )
        }
    }

    func closeHeaderRefresh() {
        modelFly.refreshHeaderCallbackState = true
        modelFly.refreshBottomCallbackState = false
        modelFly.headerRefreshId?.cancel()
        modelFly.headerRefreshId = Option<Timer>.None
    }

    func closeFooterRefresh() {
        modelFly.refreshHeaderCallbackState = false
        modelFly.refreshBottomCallbackState = true
        modelFly.headerRefreshId?.cancel()
    }

    func binaryOperation(condition: Bool, leftOp: Bool, rightOp: Bool): Bool {
        if (condition) {
            return leftOp
        }
        return rightOp
    }

    func touchEventFunction(event: TouchEvent) {
        match (event.eventType) {
            case TouchType.Down =>
                modelFly.headerHeight = 210.0
                modelFly.initScrollerYOffset = modelFly.scroller.currentOffset().yOffset
                modelFly.scrollToEdgeStatus = true
                // 记录按下的y坐标
                modelFly.downY = event.touches[0].y
            case TouchType.Move =>
                modelFly.currentMouseX = event.touches[0].screenX
                modelFly.downYOffset = event.touches[0].y - modelFly.downY
                modelFly.dragDirection = binaryOperation(modelFly.downYOffset > 0.0, true, false)
                if (modelFly.dragDirection) {
                    if (modelFly.downYOffset > modelFly.initScrollerYOffset) {
                        headerIsVisibleLoadMore = true
                        footerIsVisibleLoadMore = false
                    }
                    if (modelFly.refreshHeaderCallbackState) {
                        modelFly.refreshHeaderCallbackState = false
                        modelFly.refreshHeaderCallback()
                    }
                    dragDownDirection_Move(event)
                } else { // 尾部刷新
                    if (modelFly.firstArriveBottomEdgeOffsetY == 0.0 || modelFly.scrollLocation != RefreshLocationEnum.
                        FOOT) { //第一次进入，高度为默认高度0
                        headerIsVisibleLoadMore = false
                        footerIsVisibleLoadMore = false
                    } else {
                        if (abs(modelFly.downYOffset) > (modelFly.firstArriveBottomEdgeOffsetY - modelFly.
                            initScrollerYOffset)) {
                            headerIsVisibleLoadMore = false
                            footerIsVisibleLoadMore = true
                        }
                    }
                    if (modelFly.refreshBottomCallbackState) {
                        modelFly.refreshBottomCallbackState = false
                        modelFly.refreshBottomCallback()
                    }
                    dragUpDirection_Move(event)
                }
            case TouchType.Up =>
                modelFly.downYOffset = event.touches[0].y - modelFly.downY
                if (modelFly.downYOffset > 0.0) {
                    dragDownDirection_UP(modelFly.downYOffset)
                } else if (modelFly.downYOffset < 0.0) {
                    dragUpDirection_UP(abs(modelFly.downYOffset))
                }
            case TouchType.Cancel => index++
            case _ => index--
        }
    }

    func dragDownDirection_Move(event: TouchEvent) {
        match (modelFly.refreshState) {
            case RefreshStateEnum.NONE => modelFly.refreshState = RefreshStateEnum.TO_REFRESH
            case RefreshStateEnum.TO_REFRESH =>
                if ((event.touches[0].y - modelFly.downY) > 0.0) { //下拉超过默认值
                    //下拉超出初始范围
                    modelFly.headerHeight = modelFly.initHeaderHeight + (pow(event.touches[0].y - modelFly.downY, 0.8))
                }
                modelFly.refreshState = RefreshStateEnum.TO_REFRESH
            case RefreshStateEnum.REFRESHING => if ((event.touches[0].y - modelFly.downY) > 0.0) { //刷新状态下拉
                modelFly.headerHeight = modelFly.initHeaderHeight + (pow(event.touches[0].y - modelFly.downY, 0.8))
            }
            case _ => index = 0
        }
    }

    func dragDownDirection_UP(downYOffsetParam: Float64) {
        if (modelFly.refreshState != RefreshStateEnum.NONE) {
            if (modelFly.refreshState == RefreshStateEnum.TO_REFRESH) {
                if (modelFly.headerHeight < modelFly.initHeaderHeight) { //未下滑到指定位置则不刷新(头部高度小于默认高度)
                    headerIsVisibleLoadMore = false //小于头部固定高度时，则隐藏头部
                    closeHeaderRefresh()
                    refreshClose(RefreshLocationEnum.HEAD)
                } else {
                    modelFly.headerHeight = modelFly.initHeaderHeight //重置头部高度
                    modelFly.scroller.scrollEdge(Edge.Start) //刷新，滑动至头部
                    modelFly.scrollerEndYOffset = 0.0
                    modelFly.scrollerEndState = true
                    modelFly.refreshState = RefreshStateEnum.REFRESHING //更改为刷新态
                    if (modelFly.refreshTimeOut == Option<Timer>.None) {
                        modelFly.refreshTimeOut = Timer.once(modelFly.refreshDuration) {
                            launch {
                                headerIsVisibleLoadMore = false
                                closeHeaderRefresh()
                                refreshClose(RefreshLocationEnum.HEAD)
                                modelFly.refreshTimeOut = Option<Timer>.None
                                modelFly.lastRefreshTime = DateTime.now()
                            }
                        }
                    }
                }
            } else if (modelFly.refreshState == RefreshStateEnum.REFRESHING) {
                modelFly.headerHeight = modelFly.initHeaderHeight //重置头部高度
            }
        }
    }

    func dragUpDirection_Move(event: TouchEvent) {
        var dragOffsetY = abs(event.touches[0].y - modelFly.downY)
        if (modelFly.footerHeight < modelFly.initFooterHeight && modelFly.refreshState != RefreshStateEnum.REFRESHING) {
            modelFly.footerHeight = dragOffsetY
        } else {
            if (modelFly.refreshState != RefreshStateEnum.REFRESHING
                && (modelFly.downY - event.touches[0].y) > 0.0 && dragOffsetY > modelFly.initFooterHeight) { //非刷新状态上拉
                modelFly.footerHeight = modelFly.initFooterHeight + pow(dragOffsetY - modelFly.initFooterHeight, 0.8)
                modelFly.refreshState = RefreshStateEnum.TO_REFRESH
            }
            if (modelFly.refreshState == RefreshStateEnum.REFRESHING && dragOffsetY > 0.0) { //刷新状态下拉
                modelFly.footerHeight = modelFly.initFooterHeight + pow(dragOffsetY, 0.8)
            }
        }
    }

    func dragUpDirection_UP(downYOffsetParam: Float64) {
        if (modelFly.refreshState != RefreshStateEnum.NONE) {
            if (modelFly.refreshState == RefreshStateEnum.TO_REFRESH) {
                if (downYOffsetParam <= modelFly.initFooterHeight / 2.0) { //未下滑到指定位置则不刷新
                    footerIsVisibleLoadMore = false //小于尾部固定高度时，则隐藏尾部
                    refreshClose(RefreshLocationEnum.HEAD)
                } else {
                    modelFly.footerHeight = modelFly.initFooterHeight //重置尾部高度
                    modelFly.scroller.scrollEdge(Edge.Bottom)
                    modelFly.refreshState = RefreshStateEnum.REFRESHING //更改为刷新态
                    if (modelFly.refreshTimeOut == Option<Timer>.None) {
                        modelFly.refreshTimeOut = Timer.once(modelFly.refreshDuration) {
                            launch {
                                footerIsVisibleLoadMore = false
                                refreshClose(RefreshLocationEnum.HEAD)
                                modelFly.refreshTimeOut = Option<Timer>.None
                                modelFly.lastRefreshTime = DateTime.now()
                            }
                        }
                    }
                }
            } else if (modelFly.refreshState == RefreshStateEnum.REFRESHING) {
                modelFly.footerHeight = modelFly.initFooterHeight //重置尾部高度
            }
        }
    }
}

@Observed
public class SmartRefreshForFlyRefreshModel {
    @Publish var scroller: Scroller = Scroller()
    @Publish var headerHeight: Float64 = 210.0 //实际头部高度
    var initHeaderHeight: Float64 = 210.0 //标准头部高度
    @Publish var downY: Float64 = 0.0
    @Publish var currentMouseX: Float64 = 0.0 //获取下拉中鼠标的X轴坐标
    @Publish var scrollLocation: RefreshLocationEnum = RefreshLocationEnum.HEAD
    @Publish var refreshDuration: Duration = 5000 * Duration.millisecond //刷新态持续时间
    @Publish var toRefreshDuration: Float64 = 250.0 //
    @Publish var refreshTimeOut: ?Timer = Option<Timer>.None
    @Publish var refreshInterval: Float64 = 0.0
    @Publish var initRefreshing: Bool = true
    @Publish var latestYOffset: Float64 = 0.0
    @Publish var refreshState: RefreshStateEnum = RefreshStateEnum.NONE //刷新状态
    @Publish var zHeaderIndex: Int32 = 2 //首部zIndex
    @Publish var zMainIndex: Int32 = 2
    @Publish var zFooterIndex: Int32 = 2
    @Publish var backgroundColor: Color = Color.GRAY //主题色
    @Publish var lastRefreshTime: DateTime = DateTime.now() //上次刷新时间
    @Publish var refreshCallback: () -> Unit = {=>} //刷新时的回调
    @Publish var refreshHeaderCallback: () -> Unit = {=>} //刷新时的回调
    @Publish var refreshHeaderCallbackState: Bool = true
    @Publish var refreshBottomCallback: () -> Unit = {=>} //刷新时的回调
    @Publish var refreshBottomCallbackState: Bool = false
    //waveSwipe
    @Publish var downYOffset: Float64 = 0.0
    @Publish var fixedContent: Bool = true
    @Publish var oldFixedContent: Bool = true
    @Publish var waterDropYTopCoordinate: Float64 = 0.0
    @Publish var waterDropYMiddleCoordinate: Float64 = 400.0 //
    @Publish var waterDropYBottomCoordinate: Float64 = 600.0 //

    //class
    @Publish var refreshPosition: RefreshPositionEnum = RefreshPositionEnum.TOP
    @Publish var timeShowState: Bool = true
    @Publish var headerRefreshId: ?Timer = Option<Timer>.None
    @Publish var backgroundShadowColor: Color = Color.GRAY

    //bottom
    @Publish var footerHeight: Float64 = 210.0 //实际头部高度
    @Publish var initFooterHeight: Float64 = 210.0
    @Publish var firstArriveBottomEdgeOffsetY: Float64 = 0.0
    @Publish var dragArriveBottomEdgeState: Bool = true
    @Publish var dragDirection: Bool = true //true：下拉  false上拉
    @Publish var scrollToEdgeStatus: Bool = false //滚动事件是否结束
    @Publish var initScrollerYOffset: Float64 = 0.0
    @Publish var tempTitleHeight: Float64 = this.initHeaderHeight
    @Publish var tempDownY: Float64 = -1.0
    @Publish var titleName: String = ''
    @Publish var expand: Bool = false
    @Publish var flyRefreshHeaderIsShow: Bool = false
    @Publish var scrollerEndYOffset: Float64 = 0.0 //和scrollerEndState结合使用
    @Publish var scrollerEndState: Bool = false //和scrollerEndYOffset结合使用

    func getDownYOffset(): Float64 {
        return this.downYOffset
    }
    func setExpand(expand: Bool) {
        this.expand = expand
    }

    func setTitleName(titleName: String) {
        this.titleName = titleName
    }

    func setZHeaderIndex(zHeaderIndex: Int32): SmartRefreshForFlyRefreshModel {
        this.zHeaderIndex = zHeaderIndex
        return this;
    }

    func setZFooterHeight(zFooterIndex: Int32): SmartRefreshForFlyRefreshModel {
        this.zFooterIndex = zFooterIndex
        return this;
    }

    func setZMainIndex(zMainIndex: Int32): SmartRefreshForFlyRefreshModel {
        this.zMainIndex = zMainIndex
        return this;
    }

    func setFooterHeight(footerHeight: Float64): SmartRefreshForFlyRefreshModel {
        this.footerHeight = footerHeight
        return this;
    }

    func setCurrentMouseX(currentMouseX: Float64): SmartRefreshForFlyRefreshModel {
        this.currentMouseX = currentMouseX
        return this;
    }

    func getCurrentMouseX(): Float64 {
        return this.currentMouseX;
    }

    func getBackgroundShadowColor(): Color {
        return this.backgroundShadowColor
    }

    func setBackgroundShadowColor(backgroundShadowColor: Color): SmartRefreshForFlyRefreshModel {
        this.backgroundShadowColor = backgroundShadowColor
        return this
    }

    func getHeaderRefreshId(): ?Timer {
        return this.headerRefreshId
    }

    func setHeaderRefreshId(headerRefreshId: ?Timer): SmartRefreshForFlyRefreshModel {
        this.headerRefreshId = headerRefreshId
        return this
    }

    func getTimeShowState(): Bool {
        return this.timeShowState
    }

    func setTimeShowState(timeShowState: Bool): SmartRefreshForFlyRefreshModel {
        this.timeShowState = timeShowState
        return this
    }

    func getRefreshPosition(): RefreshPositionEnum {
        return this.refreshPosition
    }

    func setRefreshPosition(refreshPosition: RefreshPositionEnum): SmartRefreshForFlyRefreshModel {
        this.refreshPosition = refreshPosition
        return this
    }

    func getFixedContent(): Bool {
        return this.fixedContent
    }

    func setFixedContent(fixedContent: Bool): SmartRefreshForFlyRefreshModel {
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

    func getLastRefreshTime(): DateTime { //获取上次刷新时间
        return this.lastRefreshTime
    }

    public func setBackgroundColor(color: Color): SmartRefreshForFlyRefreshModel { //设置主题色
        this.backgroundColor = color
        return this
    }

    public func setRefreshCallback(callback: () -> Unit): SmartRefreshForFlyRefreshModel { //设置头部刷新时的回调
        this.refreshHeaderCallback = callback
        return this
    }

    func setRefreshHeaderCallback(callback: () -> Unit): SmartRefreshForFlyRefreshModel { //设置头部刷新时的回调
        this.refreshHeaderCallback = callback
        return this
    }

    func setRefreshBottomCallback(callback: () -> Unit): SmartRefreshForFlyRefreshModel { //设置尾部刷新时的回调
        this.refreshBottomCallback = callback
        return this
    }

    func getBackgroundColor(): Color {
        return this.backgroundColor
    }

    public func setNoInit(initRefreshing: Bool): SmartRefreshForFlyRefreshModel {
        this.initRefreshing = initRefreshing
        return this
    }

    func setToRefreshDuration(toRefreshDuration: Float64): SmartRefreshForFlyRefreshModel {
        this.toRefreshDuration = toRefreshDuration
        return this
    }

    func getToRefreshDuration(): Float64 {
        return this.toRefreshDuration
    }

    func setRefreshDuration(refreshDuration: Duration): SmartRefreshForFlyRefreshModel {
        this.refreshDuration = refreshDuration
        return this
    }

    func getRefreshDuration(): Duration {
        return this.refreshDuration
    }

    func setInitFooterHeight(initFooterHeight: Float64): SmartRefreshForFlyRefreshModel {
        this.initFooterHeight = initFooterHeight
        return this
    }

    func getInitFooterHeight(): Float64 {
        return this.initFooterHeight
    }

    func setInitHeaderHeight(initHeaderHeight: Float64): SmartRefreshForFlyRefreshModel {
        this.initHeaderHeight = initHeaderHeight
        return this
    }

    func getInitHeaderHeight(): Float64 {
        return this.initHeaderHeight
    }

    func setHeaderHeight(headerHeight: Float64): SmartRefreshForFlyRefreshModel {
        this.headerHeight = headerHeight
        return this
    }

    func getHeaderHeight(): Float64 {
        return this.headerHeight
    }
}
