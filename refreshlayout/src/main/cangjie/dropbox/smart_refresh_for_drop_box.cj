/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights reserved.
 */
package refreshlayout.dropbox

import ohos.state_macro_manage.*

@Component
public class SmartRefreshForDropBox {
    @Link
    var modelDropBox: SmartRefreshForDropBoxModel
    @BuilderParam
    var header: () -> Unit
    @BuilderParam
    var mainContent: () -> Unit
    @BuilderParam
    var footer: () -> Unit
    var needScroller: Bool = false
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
    var footerHeightPercentage: Length = 0.percent
    @State
    var scrollHeightPercentage: Length = 100.percent
    var scrollAreaChangeHeight: Float64 = 0.0
    var columnAreaChangeHeight: Float64 = 0.0
    var index: Int64 = 0

    /**
     * 刷新结束
     */
    func headerRefreshClose() {
        modelDropBox.refreshTimeOut = Timer.once(modelDropBox.getRefreshFinishStopDuration()) {
            =>
            headerHeight = 0.0
            modelDropBox.headerHeight = 0.0
            headerIsVisibleLoadMore = false
            refreshClose(RefreshLocationEnum.HEAD)
            modelDropBox.refreshTimeOut = Option<Timer>.None
            closeHeaderRefresh() //关闭头部刷新效果
        }
    }

    /**
     * 刷新结束
     */
    func footerRefreshClose() {
        modelDropBox.refreshTimeOut = Timer.once(modelDropBox.getRefreshFinishStopDuration()) {
            =>
            footerIsVisibleLoadMore = false
            refreshClose(RefreshLocationEnum.HEAD)
            modelDropBox.refreshTimeOut = Option<Timer>.None
            modelDropBox.lastRefreshTime = DateTime.now()
            closeFooterRefresh()
            modelDropBox.refreshBottomDataCallback()
        }
    }

    func refreshClose(location: RefreshLocationEnum) {
        needScroller = true
        modelDropBox.refreshState = RefreshStateEnum.NONE_REFRESH
    }

    protected override func aboutToAppear() {
        if (modelDropBox.initRefreshing) { //初始化刷新  头部允许刷新
            scrollerInit()
        }
    }

    func scrollerInit() {
        headerIsVisibleLoadMore = true
        headerHeight = modelDropBox.initHeaderHeight
        modelDropBox.headerHeight = headerHeight
        modelDropBox.refreshState = RefreshStateEnum.REFRESHING
        modelDropBox.refreshHeaderCallback()
        modelDropBox.headerDataCallback(
            {
                =>
                modelDropBox.refreshState = RefreshStateEnum.REFRESH_FINISH // 刷新状态更新 - 刷新结束
                headerRefreshClose()
            }
        )
        //        if (modelDropBox.getRefreshFinishStopDuration() > 0 * Duration.millisecond) { //刷新结束过后停留的时间
        //            Timer.once(modelDropBox.refreshDuration) {
        //                => modelDropBox.refreshState = RefreshStateEnum.REFRESH_FINISH
        //            }
        //        }
        //        modelDropBox.refreshTimeOut = Timer.once(
        //            modelDropBox.refreshDuration + modelDropBox.getRefreshFinishStopDuration()) {
        //            => launch {
        //                headerHeight = 0.0
        //                modelDropBox.headerHeight = 0.0
        //                headerIsVisibleLoadMore = false
        //                refreshClose(RefreshLocationEnum.HEAD)
        //                modelDropBox.refreshTimeOut = Option<Timer>.None
        //                closeHeaderRefresh() //关闭头部刷新效果
        //            }
        //        }
    }

    func binaryOperation(condition: Bool) {
        if (condition) {
            return Visibility.Visible
        }
        return Visibility.None
    }

    func build() {
        Column() {
            if (modelDropBox.headerIsRefresh) {
                if (modelDropBox.fixedContent && !modelDropBox.flyRefreshHeaderIsShow) {
                    Flex() {
                        header()
                    }
                        .height(headerHeight)
                        .zIndex(modelDropBox.zHeaderIndex)
                        .backgroundColor(modelDropBox.getBackgroundColor())
                        .visibility(binaryOperation(headerIsVisibleLoadMore && modelDropBox.enableRefresh))
                }
            }
            Scroll(modelDropBox.scroller) {
                Column() {
                    if (this.needScroller) { //重置Scroller
                        Text("0").visibility(Visibility.None)
                    } else {
                        Text("1").visibility(Visibility.None)
                    }
                    mainContent()
                }.onAreaChange({
                    oldValue, newValue => scrollAreaChangeHeight = Float64(newValue.height)
                })
            }
                .enabled(scrollerIsEnableRollWhenRefreshing)
                .height(scrollHeightPercentage)
                .align(Alignment.Top)
                .enabled(scrollerIsEnableRollWhenRefreshing)
                .onScrollEdge(
                    {
                        edge => match (edge) {
                            case Edge.Top =>
                                modelDropBox.refreshHeaderCallbackState = true
                                modelDropBox.refreshBottomCallbackState = false
                                modelDropBox.scrollLocation = RefreshLocationEnum.HEAD
                            case Edge.Bottom =>
                                modelDropBox.refreshBottomCallbackState = true
                                modelDropBox.refreshHeaderCallbackState = false
                                modelDropBox.firstArriveBottomEdgeOffsetY = modelDropBox
                                    .scroller
                                    .currentOffset()
                                    .yOffset
                                modelDropBox.scrollLocation = RefreshLocationEnum.FOOT
                            case _ => ()
                        }
                    })
                .onScroll(
                    {
                        position => if (!modelDropBox.disableContentWhenRefresh && (modelDropBox.refreshState == RefreshStateEnum
                            .REFRESHING || modelDropBox.refreshState == RefreshStateEnum.REFRESH_FINISH)) {
                        //do nothing->设置下拉刷新过程中不可以拖动
                        } else {
                            if (modelDropBox.fixedContent != modelDropBox.oldFixedContent) {
                                needScroller = true
                                modelDropBox.oldFixedContent = modelDropBox.fixedContent
                            }
                            modelDropBox.latestYOffset = modelDropBox
                                .scroller
                                .currentOffset()
                                .yOffset
                            scrollerEventFunction()
                        }
                    })
                .onTouch({
                    event: TouchEvent => contentEnableScroll(event)
                })

            if (modelDropBox.footerIsRefresh) {
                Flex(FlexParams(justifyContent: FlexAlign.Center, alignItems: ItemAlign.Center)) {
                    footer()
                }
                    .opacity(1)
                    .height(footerHeightPercentage)
                    .backgroundColor(modelDropBox.getBackgroundShadowColor())
                    .visibility(binaryOperation(footerIsVisibleLoadMore && modelDropBox.enableLoadMore))
            }
        }
            .height(100.percent)
            .onAreaChange({
                oldValue, newValue => columnAreaChangeHeight = Float64(newValue.height)
            })
    }

    func scrollerIsEnableRollWhenRefreshingFunction() {
        if (modelDropBox.refreshState == RefreshStateEnum.REFRESHING || modelDropBox.refreshState == RefreshStateEnum
            .REFRESH_FINISH) {
            if (modelDropBox.scrollLocation == RefreshLocationEnum.HEAD) {
                if (!modelDropBox.disableContentWhenRefresh) {
                    scrollerIsEnableRollWhenRefreshing = false
                } else {
                    scrollerIsEnableRollWhenRefreshing = true
                }
            }
            if (modelDropBox.scrollLocation == RefreshLocationEnum.FOOT) {
                if (!modelDropBox.disableContentWhenLoading) {
                    scrollerIsEnableRollWhenRefreshing = false
                } else {
                    scrollerIsEnableRollWhenRefreshing = true
                }
            }
        } else {
            scrollerIsEnableRollWhenRefreshing = true
        }
    }

    func scrollerEventFunction() {
        if (modelDropBox.scrollLocation == RefreshLocationEnum.HEAD && needScroller) {
            needScroller = false
            modelDropBox.scrollerEndYOffset = 0.0
            modelDropBox.scrollerEndState = true
            headerHeight = modelDropBox.initHeaderHeight
            modelDropBox.headerHeight = modelDropBox.initHeaderHeight
        } else if (modelDropBox.scrollLocation == RefreshLocationEnum.FOOT && needScroller) {
            needScroller = false
            modelDropBox.scrollerEndYOffset = modelDropBox.firstArriveBottomEdgeOffsetY
            modelDropBox.scrollerEndState = true
            if (modelDropBox.enableScrollContentWhenLoaded) { //是否在加载完成之后滚动内容显示新数据
                modelDropBox
                    .scroller
                    .scrollEdge(Edge.Bottom)
            } else {
                if (modelDropBox.refreshState == RefreshStateEnum.TO_REFRESH
                    || modelDropBox.refreshState == RefreshStateEnum.REFRESHING
                    || modelDropBox.refreshState == RefreshStateEnum.REFRESH_FINISH) {
                    modelDropBox
                        .scroller
                        .scrollEdge(Edge.Bottom)
                } else {
                    modelDropBox
                        .scroller
                        .scrollTo(xOffset: 0.0, yOffset: modelDropBox.firstArriveBottomEdgeOffsetY)
                }
            }
        }
    }

    func contentEnableScroll(event: TouchEvent) {
        //判断头部刷新时是否可以滚动
        //只能头部控制刷新时，不可以操作。底部加载时，设置列表不可以操作需要刷新页面设置scrollable，则内容会回到顶部。
        if (modelDropBox.refreshState == RefreshStateEnum.REFRESHING || modelDropBox.refreshState == RefreshStateEnum
            .REFRESH_FINISH) {
            if (modelDropBox.scrollLocation == RefreshLocationEnum.HEAD && modelDropBox.disableContentWhenRefresh) {
                touchEventFunction(event)
            } else {
                scrollerIsEnableRollWhenRefreshingFunction()
            }
            if (modelDropBox.scrollLocation == RefreshLocationEnum.FOOT && modelDropBox.disableContentWhenLoading) {
                touchEventFunction(event)
            } else {
                scrollerIsEnableRollWhenRefreshingFunction()
            }
        } else {
            touchEventFunction(event)
        }
    }

    func touchEventFunction(event: TouchEvent) {
        match (event.eventType) {
            case TouchType.Down =>
                headerHeight = 0.0
                modelDropBox.headerHeight = 0.0
                modelDropBox.initScrollerYOffset = this
                    .modelDropBox
                    .scroller
                    .currentOffset()
                    .yOffset
                modelDropBox.downY = event.touches[0].y
            case TouchType.Move =>
                modelDropBox.currentMouseX = event.touches[0].screenX
                modelDropBox.downYOffset = event.touches[0].y - modelDropBox.downY
                //记录拖拽方向
                if (modelDropBox.downYOffset > 0.0) {
                    modelDropBox.dragDirection = true
                } else {
                    modelDropBox.dragDirection = false
                }
                //到达底部，而向下拖动，则清楚到达底部的标识
                if (modelDropBox.scrollLocation == RefreshLocationEnum.FOOT && modelDropBox.dragDirection) {
                    modelDropBox.scrollLocation = RefreshLocationEnum.MIDDER
                }
                // 下拉方向判断头部刷新
                if (modelDropBox.dragDirection) {
                    if (modelDropBox.downYOffset > modelDropBox.initScrollerYOffset) {
                        headerIsVisibleLoadMore = true
                        footerIsVisibleLoadMore = false
                    }
                    //下拉头部刷新样式回调
                    if (modelDropBox.refreshHeaderCallbackState && modelDropBox.headerRefreshId == Option<Timer>.None &&
                        modelDropBox.headerHeight > (modelDropBox.initHeaderHeight / 2.0)) {
                        modelDropBox.refreshHeaderCallbackState = false
                        modelDropBox.refreshHeaderCallback()
                    }
                    dragDownDirection_Move(event)
                    return
                } else { // 尾部刷新
                    //scroll的高度小于整个屏幕的高度
                    if (columnAreaChangeHeight > scrollAreaChangeHeight) {
                        headerIsVisibleLoadMore = false
                        footerIsVisibleLoadMore = true
                        if (modelDropBox.refreshBottomCallbackState && modelDropBox.bottomRefreshId == Option<Timer>
                            .None) {
                            modelDropBox.refreshBottomCallbackState = false
                            modelDropBox.refreshBottomCallback()
                        }
                        dragUpDirection_Move(event)
                    } else { //scroll的高度大于、等于整个屏幕的高度
                        if (modelDropBox.firstArriveBottomEdgeOffsetY == 0.0 || modelDropBox.scrollLocation != RefreshLocationEnum
                            .FOOT) { //第一次进入，高度为默认高度0
                            headerIsVisibleLoadMore = false
                            footerIsVisibleLoadMore = false
                        } else {
                            if (abs(modelDropBox.downYOffset) > (modelDropBox.firstArriveBottomEdgeOffsetY - modelDropBox
                                .initScrollerYOffset)) {
                                headerIsVisibleLoadMore = false
                                footerIsVisibleLoadMore = true
                            }
                        }
                        if (modelDropBox.scrollLocation == RefreshLocationEnum.FOOT) {
                            footerIsVisibleLoadMore = true
                            if (modelDropBox.refreshBottomCallbackState && modelDropBox.bottomRefreshId == Option<Timer>
                                .None) {
                                modelDropBox.refreshBottomCallbackState = false
                                modelDropBox.refreshBottomCallback()
                            }
                            dragUpDirection_Move(event)
                        }
                    }
                }
            case TouchType.Up => // 手指抬起
                if (modelDropBox.dragDirection && headerIsVisibleLoadMore) {
                    dragDownDirection_UP(modelDropBox.downYOffset)
                } else if (!modelDropBox.dragDirection && footerIsVisibleLoadMore) {
                    dragUpDirection_UP(abs(modelDropBox.downYOffset))
                }
            case TouchType.Cancel => index = index
            case _ => index = index
        }
    }

    func dragDownDirection_Move(event: TouchEvent) {
        match (modelDropBox.refreshState) {
            case RefreshStateEnum.NONE_REFRESH => modelDropBox.refreshState = RefreshStateEnum.TO_REFRESH
            case RefreshStateEnum.TO_REFRESH =>
                var dragOffsetY: Float64 = abs(event.touches[0].y - modelDropBox.downY) + modelDropBox
                    .srlHeaderInsetStart
                if (headerHeight <= modelDropBox.initHeaderHeight) {
                    headerHeight = dragOffsetY
                    modelDropBox.headerHeight = dragOffsetY
                }
                if (dragOffsetY > modelDropBox.initHeaderHeight) { //下拉超过默认值
                    //下拉超出初始范围
                    headerHeight = modelDropBox.initHeaderHeight + pow(dragOffsetY - modelDropBox.initHeaderHeight,
                        modelDropBox.dragRate)
                    modelDropBox.headerHeight = headerHeight
                }
                modelDropBox.refreshState = RefreshStateEnum.TO_REFRESH
            case RefreshStateEnum.REFRESHING =>
                if ((event.touches[0].y - modelDropBox.downY) > 0.0) {
                    headerHeight = modelDropBox.initHeaderHeight + pow(event.touches[0].y - modelDropBox.downY,
                        modelDropBox.dragRate)
                    modelDropBox.headerHeight = headerHeight
                }
            case _ => index = index
        }
    }

    func dragDownDirection_UP(downYOffsetParam: Float64) {
        if (modelDropBox.refreshState != RefreshStateEnum.NONE_REFRESH) {
            if (modelDropBox.refreshState == RefreshStateEnum.TO_REFRESH) {
                if (headerHeight < (modelDropBox.initHeaderHeight * modelDropBox.headerTriggerRate)) {
                    launch { //未下滑到指定位置则不刷新(头部高度小于默认高度)
                        headerIsVisibleLoadMore = false //小于头部固定高度时，则隐藏头部
                        closeHeaderRefresh() //关闭头部刷新效果
                        refreshClose(RefreshLocationEnum.HEAD)
                    }
                } else {
                    headerHeight = modelDropBox.initHeaderHeight //重置头部高度
                    modelDropBox.headerHeight = modelDropBox.initHeaderHeight
                    needScroller = true
                    modelDropBox.refreshState = RefreshStateEnum.REFRESHING //更改为刷新态
                    if (modelDropBox.refreshTimeOut == Option<Timer>.None) {
                        modelDropBox.headerDataCallback(
                            {
                                =>
                                modelDropBox.refreshState = RefreshStateEnum.REFRESH_FINISH // 刷新状态更新 - 刷新结束
                                headerRefreshClose()
                            }
                        )
                        //                        if (modelDropBox.getRefreshFinishStopDuration() > Duration.Zero) {
                        //                            Timer.once(modelDropBox.refreshDuration) {
                        //                                => modelDropBox.refreshState = RefreshStateEnum.REFRESH_FINISH
                        //                            }
                        //                        }
                        //                        modelDropBox.refreshTimeOut = Timer.once(
                        //                            this
                        //                                .modelDropBox
                        //                                .refreshDuration + this
                        //                                .modelDropBox
                        //                                .getRefreshFinishStopDuration()) {
                        //                            launch {
                        //                                modelDropBox.refreshTimeOut = Option<Timer>.None
                        //                                headerIsVisibleLoadMore = false
                        //                                refreshClose(RefreshLocationEnum.HEAD)
                        //                                modelDropBox.lastRefreshTime = DateTime.now()
                        //                                closeHeaderRefresh() //关闭头部刷新效果
                        //                                modelDropBox.refreshHeaderDataCallback()
                        //                            }
                        //                        }
                    }
                }
            } else if (modelDropBox.refreshState == RefreshStateEnum.REFRESHING) {
                headerHeight = modelDropBox.initHeaderHeight //重置头部高度
                modelDropBox.headerHeight = modelDropBox.initHeaderHeight
            }
        }
    }

    func dragUpDirection_Move(event: TouchEvent) {
        var dragOffsetY: Float64 = abs(event.touches[0].y - modelDropBox.downY) + modelDropBox.srlFooterInsetStart
        if (footerHeight < modelDropBox.initFooterHeight && modelDropBox.refreshState != RefreshStateEnum.REFRESHING) {
            footerHeight = dragOffsetY
            scrollHeight = columnAreaChangeHeight - footerHeight
            footerHeightPercentage = (footerHeight / columnAreaChangeHeight * 100.0).percent
            scrollHeightPercentage = (scrollHeight / columnAreaChangeHeight * 100.0).percent
            modelDropBox.footerHeight = footerHeight
        } else {
            if (modelDropBox.refreshState != RefreshStateEnum.REFRESHING
                && (modelDropBox.downY - event.touches[0].y) > 0.0 && dragOffsetY > modelDropBox.initFooterHeight) { //非刷新状态上拉
                footerHeight = modelDropBox.initFooterHeight + pow(dragOffsetY - modelDropBox.initFooterHeight,
                    modelDropBox.dragRate)
                modelDropBox.footerHeight = footerHeight
                scrollHeight = columnAreaChangeHeight - footerHeight
                footerHeightPercentage = (footerHeight / columnAreaChangeHeight * 100.0).percent
                scrollHeightPercentage = (scrollHeight / columnAreaChangeHeight * 100.0).percent
                modelDropBox.refreshState = RefreshStateEnum.TO_REFRESH
            }
            if (modelDropBox.refreshState == RefreshStateEnum.REFRESHING && dragOffsetY > 0.0) {
                footerHeight = modelDropBox.initFooterHeight + pow(dragOffsetY, modelDropBox.dragRate)
                modelDropBox.footerHeight = footerHeight
            }
        }
    }

    func dragUpDirection_UP(downYOffsetParam: Float64) {
        if (modelDropBox.refreshState != RefreshStateEnum.NONE_REFRESH) {
            if (modelDropBox.refreshState == RefreshStateEnum.TO_REFRESH) {
                if (downYOffsetParam <= (modelDropBox.initFooterHeight * modelDropBox.footerTriggerRate)) { //未下滑到指定位置则不刷新
                    footerIsVisibleLoadMore = false //小于尾部固定高度时，则隐藏尾部
                    refreshClose(RefreshLocationEnum.HEAD)
                    footerHeight = 0.0
                    modelDropBox.footerHeight = footerHeight
                    footerHeightPercentage = 0.percent
                    scrollHeightPercentage = 100.percent
                } else {
                    footerHeight = modelDropBox.initFooterHeight //重置尾部高度
                    modelDropBox.footerHeight = footerHeight
                    footerHeightPercentage = (footerHeight / columnAreaChangeHeight * 100.0).percent
                    scrollHeightPercentage = ((columnAreaChangeHeight - footerHeight) / columnAreaChangeHeight * 100.0)
                        .percent
                    needScroller = true
                    modelDropBox.refreshState = RefreshStateEnum.REFRESHING //更改为刷新态
                    if (modelDropBox.refreshTimeOut == Option<Timer>.None) {
                        modelDropBox.footerDataCallback(
                            {
                                =>
                                modelDropBox.refreshState = RefreshStateEnum.REFRESH_FINISH // 刷新状态更新 - 刷新结束
                                footerRefreshClose()
                            }
                        )
                        //                        if (modelDropBox.getRefreshFinishStopDuration() > Duration.Zero) { //刷新结束过后停留的时间
                        //                            Timer.once(modelDropBox.refreshDuration) {
                        //                                => modelDropBox.refreshState = RefreshStateEnum.REFRESH_FINISH
                        //                            }
                        //                        }
                        //                        modelDropBox.refreshTimeOut = Timer.once(
                        //                            modelDropBox.refreshDuration + modelDropBox.getRefreshFinishStopDuration()) {
                        //                            launch {
                        //                                footerIsVisibleLoadMore = false
                        //                                refreshClose(RefreshLocationEnum.HEAD)
                        //                                modelDropBox.refreshTimeOut = Option<Timer>.None
                        //                                modelDropBox.lastRefreshTime = DateTime.now()
                        //                                closeFooterRefresh()
                        //                                modelDropBox.refreshBottomDataCallback()
                        //                            }
                        //                        }
                    }
                }
            } else if (modelDropBox.refreshState == RefreshStateEnum.REFRESHING) {
                footerHeight = modelDropBox.initFooterHeight //重置尾部高度
                modelDropBox.footerHeight = footerHeight
            }
        }
    }

    func closeHeaderRefresh() {
        headerHeight = 0.0
        modelDropBox.headerHeight = 0.0
        modelDropBox.refreshHeaderCallbackState = true
        modelDropBox.refreshBottomCallbackState = false
        scrollerIsEnableRollWhenRefreshing = true //结束刷新，设置scroll可以滚动
        modelDropBox.headerRefreshId?.cancel()
        modelDropBox.headerRefreshId = Option<Timer>.None
    }

    func closeFooterRefresh() {
        footerHeight = 0.0
        modelDropBox.footerHeight = footerHeight
        footerHeightPercentage = 0.percent
        scrollHeightPercentage = 100.percent
        modelDropBox.refreshHeaderCallbackState = false
        modelDropBox.refreshBottomCallbackState = true
        scrollerIsEnableRollWhenRefreshing = true
        modelDropBox.bottomRefreshId?.cancel()
        modelDropBox.bottomRefreshId = Option<Timer>.None
    }
}

@Observed
public class SmartRefreshForDropBoxModel {
    var scroller: Scroller = Scroller()
    @Publish
    public var headerHeight: Float64 = 10.0
    public var initHeaderHeight: Float64 = 200.0

    var downY: Float64 = 0.0
    var currentMouseX: Float64 = 0.0 //获取下拉中鼠标的X轴坐标
    var scrollLocation: RefreshLocationEnum = RefreshLocationEnum.HEAD
    //    var refreshDuration: Duration = 5000 * Duration.millisecond //刷新态持续时间
    var toRefreshDuration: Duration = 250 * Duration.millisecond
    var refreshTimeOut: ?Timer = Option<Timer>.None
    var refreshInterval: Float64 = 0.0
    var initRefreshing: Bool = true
    var latestYOffset: Float64 = 0.0
    public var refreshState: RefreshStateEnum = RefreshStateEnum.NONE_REFRESH
    var zHeaderIndex: Int32 = 2 //首部zIndex
    var zMainIndex: Int32 = 2
    var zFooterIndex: Int32 = 2
    var backgroundColor: Color = Color.GRAY //主题色
    var accentColor: Color = Color.WHITE //内容颜色
    var lastRefreshTime: DateTime = DateTime.now() //上次刷新时间
    var refreshHeaderDataCallback: () -> Unit = {=>} //刷新头部数据回调
    var refreshBottomDataCallback: () -> Unit = {=>} //刷新头部数据回调
    var refreshHeaderCallback: () -> Unit = {=>} //刷新时的回调
    var refreshHeaderCallbackState: Bool = true
    var refreshBottomCallback: () -> Unit = {=>} //刷新时的回调
    var refreshBottomCallbackState: Bool = false
    var disableContentWhenRefresh: Bool = false //下拉过程是否支持列表滚动
    var disableContentWhenLoading: Bool = false //上拉过程是否支持列表滚动
    var enableLoadMoreWhenContentNotFull: Bool = false //在内容不满一页的时候，是否可以上拉加载更多
    var headerTriggerRate: Float64 = 1.0
    var refreshFinishStopDuration: Duration = 1000 * Duration.millisecond
    var enableScrollContentWhenLoaded: Bool = true //是否在加载完成之后滚动内容显示新数据

    var downYOffset: Float64 = 0.0
    var fixedContent: Bool = true
    var oldFixedContent: Bool = true
    var waterDropYTopCoordinate: Float64 = 0.0
    var waterDropYMiddleCoordinate: Float64 = 400.0
    var waterDropYBottomCoordinate: Float64 = 600.0
    var classicsSpinnerStyle: SpinnerStyleEnum = SpinnerStyleEnum.FIXED_BEHIND
    var drawableSize: Float64 = 100.0
    var drawableArrow: Bool = true
    var drawableArrowSize: Float64 = 100.0
    var drawableProgress: Bool = true
    var drawableProgressSize: Float64 = 50.0
    var drawableMarginRight: Float64 = 130.0
    var timeShowState: Bool = true
    var headerRefreshId: ?Timer = Option<Timer>.None
    public var bottomRefreshId: ?Timer = Option<Timer>.None
    var backgroundShadowColor: Color = Color.GRAY
    var refreshHeaderPullDown: String = "下拉刷新"
    var refreshHeaderRelease: String = "释放刷新"
    var refreshHeaderRefreshing: String = "正在刷新"
    var refreshHeaderRefreshFinish: String = "完成刷新"
    var refreshHeaderFailed: String = "刷新失败"
    var textSizeTitle: Float64 = 30.0 //标题文字大小
    var textSizeTime: Float64 = 22.0 //设置时间文字大小
    var textTimeMarginTop: Float64 = 10.0 //设置上边距

    var textColor: Color = Color.RED

    var progressBackgroundColorSchemeResource: Array<Color> = [Color.BLUE, Color.RED, Color.GREEN]

    public var footerHeight: Float64 = 210.0 //实际头部高度
    public var initFooterHeight: Float64 = 210.0
    var firstArriveBottomEdgeOffsetY: Float64 = 0.0
    var dragArriveBottomEdgeState: Bool = true
    var dragDirection: Bool = true //true：下拉  false上拉
    var initScrollerYOffset: Float64 = 0.0
    var tempTitleHeight: Float64 = this.initHeaderHeight
    var tempDownY: Float64 = -1.0
    var titleName: String = ''
    var expand: Bool = false
    var flyRefreshHeaderIsShow: Bool = false
    var scrollerEndYOffset: Float64 = 0.0 //和scrollerEndState结合使用
    var scrollerEndState: Bool = false //和scrollerEndYOffset结合使用
    var srlHeaderInsetStart: Float64 = 0.0 //Header的起始偏移量
    var srlFooterInsetStart: Float64 = 0.0 //Footer的起始偏移量
    var enableRefresh: Bool = true //是否开启下拉刷新功能（默认true）
    var enableLoadMore: Bool = true //是否开启上拉加载功能（默认true）
    var dragRate: Float64 = 0.8 //显示拖动高度/真实拖动高度（默认0.5，阻尼效果）
    var headerMaxDragRate: Float64 = 0.8 //阻尼效果（默认0.8，要求<=1）
    var footerMaxDragRate: Float64 = 0.8 //Footer阻尼效果（默认0.8，要求<=1）

    var classicsBottomSpinnerStyle: SpinnerStyleEnum = SpinnerStyleEnum.FIXED_BEHIND
    var classicsBottomDrawableArrow: Bool = true
    var classicsBottomDrawableSize: Float64 = 100.0
    var classicsBottomDrawableArrowSize: Float64 = 100.0
    var classicsBottomDrawableMarginRight: Float64 = 130.0
    var classicsBottomRefreshPullDown: String = "上拉刷新"
    var classicsBottomRefreshRelease: String = "释放刷新"
    var classicsBottomRefreshRefreshing: String = "正在刷新"
    var classicsBottomRefreshFailed: String = "刷新失败"
    var classicsBottomTextSizeTitle: Float64 = 30.0 //标题文字大小
    var classicsBottomTextSizeTime: Float64 = 22.0 //设置时间文字大小
    var classicsBottomAccentColor: Color = Color.WHITE
    @Publish
    var footerTriggerRate: Float64 = 1.0

    @Publish
    var refreshPosition: RefreshPositionEnum = RefreshPositionEnum.TOP_AND_BOTTOM
    @Publish
    var headerIsRefresh: Bool = true
    @Publish
    var footerIsRefresh: Bool = true
    var headerDataCallback: (() -> Unit) -> Unit = {
        getDateFinishCallback: () -> Unit => ()
    } // 用户设置数据获取方法，下拉刷新触发时会调用，数据获取完毕

    var footerDataCallback: (() -> Unit) -> Unit = {
        getDateFinishCallback: () -> Unit => ()
    } // 用户设置数据获取方法，上拉刷新触发时会调用，数据获取完毕

    func setEnableScrollContentWhenLoaded(enableScrollContentWhenLoaded: Bool): SmartRefreshForDropBoxModel {
        this.enableScrollContentWhenLoaded = enableScrollContentWhenLoaded
        return this
    }

    func setRefreshFinishStopDuration(refreshFinishStopDuration: Duration): SmartRefreshForDropBoxModel {
        this.refreshFinishStopDuration = refreshFinishStopDuration
        return this
    }

    func getRefreshFinishStopDuration(): Duration {
        return this.refreshFinishStopDuration
    }

    func setHeaderTriggerRate(headerTriggerRate: Float64): SmartRefreshForDropBoxModel {
        this.headerTriggerRate = headerTriggerRate
        return this
    }

    func setFooterTriggerRate(footerTriggerRate: Float64): SmartRefreshForDropBoxModel {
        this.footerTriggerRate = footerTriggerRate
        return this
    }

    func setClassicsBottomAccentColor(classicsBottomAccentColor: Color): SmartRefreshForDropBoxModel {
        this.classicsBottomAccentColor = classicsBottomAccentColor
        return this
    }

    func getClassicsBottomAccentColor(): Color {
        return this.classicsBottomAccentColor
    }

    func setClassicsBottomSpinnerStyle(classicsBottomSpinnerStyle: SpinnerStyleEnum): SmartRefreshForDropBoxModel {
        this.classicsBottomSpinnerStyle = classicsBottomSpinnerStyle
        return this
    }

    func setClassicsBottomDrawableArrow(classicsBottomDrawableArrow: Bool): SmartRefreshForDropBoxModel {
        this.classicsBottomDrawableArrow = classicsBottomDrawableArrow
        return this
    }

    func getClassicsBottomDrawableArrow(): Bool {
        return this.classicsBottomDrawableArrow
    }

    func setClassicsBottomDrawableSize(classicsBottomDrawableSize: Float64): SmartRefreshForDropBoxModel {
        this.classicsBottomDrawableSize = classicsBottomDrawableSize
        return this
    }

    func setClassicsBottomDrawableArrowSize(classicsBottomDrawableArrowSize: Float64): SmartRefreshForDropBoxModel {
        this.classicsBottomDrawableArrowSize = classicsBottomDrawableArrowSize
        return this
    }

    func setClassicsBottomDrawableMarginRight(classicsBottomDrawableMarginRight: Float64): SmartRefreshForDropBoxModel {
        this.classicsBottomDrawableMarginRight = classicsBottomDrawableMarginRight
        return this
    }

    func setRefreshFooterPullDown(classicsBottomRefreshPullDown: String): SmartRefreshForDropBoxModel {
        this.classicsBottomRefreshPullDown = classicsBottomRefreshPullDown
        return this
    }

    func setRefreshFooterRelease(classicsBottomRefreshRelease: String): SmartRefreshForDropBoxModel {
        this.classicsBottomRefreshRelease = classicsBottomRefreshRelease
        return this
    }

    func setRefreshFooterRefreshing(classicsBottomRefreshRefreshing: String): SmartRefreshForDropBoxModel {
        this.classicsBottomRefreshRefreshing = classicsBottomRefreshRefreshing
        return this
    }

    func setFefreshFooterFailed(classicsBottomRefreshFailed: String): SmartRefreshForDropBoxModel {
        this.classicsBottomRefreshFailed = classicsBottomRefreshFailed
        return this
    }

    func setFooterTextSizeTitle(classicsBottomTextSizeTitle: Float64): SmartRefreshForDropBoxModel {
        this.classicsBottomTextSizeTitle = classicsBottomTextSizeTitle
        return this
    }

    func setFooterTextSizeTime(classicsBottomTextSizeTime: Float64): SmartRefreshForDropBoxModel {
        this.classicsBottomTextSizeTime = classicsBottomTextSizeTime
        return this
    }

    func setEnableLoadMoreWhenContentNotFull(enableLoadMoreWhenContentNotFull: Bool): SmartRefreshForDropBoxModel {
        this.enableLoadMoreWhenContentNotFull = enableLoadMoreWhenContentNotFull
        return this
    }

    func getEnableLoadMoreWhenContentNotFull(): Bool {
        return this.enableLoadMoreWhenContentNotFull
    }

    func setDisableContentWhenRefresh(disableContentWhenRefresh: Bool): SmartRefreshForDropBoxModel {
        this.disableContentWhenRefresh = disableContentWhenRefresh
        return this
    }

    func getDisableContentWhenRefresh(): Bool {
        return this.disableContentWhenRefresh
    }

    func setDisableContentWhenLoading(disableContentWhenLoading: Bool): SmartRefreshForDropBoxModel {
        this.disableContentWhenLoading = disableContentWhenLoading
        return this
    }

    func getDisableContentWhenLoading(): Bool {
        return this.disableContentWhenLoading
    }

    func setDrawableArrowSize(drawableArrowSize: Float64): SmartRefreshForDropBoxModel {
        if (this.drawableSize < this.drawableArrowSize) {
            this.drawableArrowSize = this.drawableSize
        } else {
            this.drawableArrowSize = drawableArrowSize
        }
        return this
    }

    func setDrawableSize(drawableSize: Float64): SmartRefreshForDropBoxModel {
        this.drawableSize = drawableSize
        return this
    }

    func setDrawableArrow(drawableArrow: Bool): SmartRefreshForDropBoxModel {
        this.drawableArrow = drawableArrow
        return this
    }

    func getDrawableArrow(): Bool {
        return this.drawableArrow
    }

    func setDrawableProgress(drawableProgress: Bool): SmartRefreshForDropBoxModel {
        this.drawableProgress = drawableProgress
        return this
    }

    func getDrawableProgress(): Bool {
        return this.drawableProgress
    }

    func setDrawableProgressSize(drawableProgressSize: Float64): SmartRefreshForDropBoxModel {
        this.drawableProgressSize = drawableProgressSize
        return this
    }

    func setClassicsSpinnerStyle(classicsSpinnerStyle: SpinnerStyleEnum): SmartRefreshForDropBoxModel {
        this.classicsSpinnerStyle = classicsSpinnerStyle
        return this
    }

    func setDrawableMarginRight(drawableMarginRight: Float64): SmartRefreshForDropBoxModel {
        this.drawableMarginRight = drawableMarginRight
        return this
    }

    func getDrawableMarginRight(): Float64 {
        return this.drawableMarginRight
    }

    func setAccentColor(accentColor: Color): SmartRefreshForDropBoxModel {
        this.accentColor = accentColor
        return this
    }

    func getAccentColor(): Color {
        return this.accentColor
    }

    func setProgressBackgroundColorSchemeResource(resource: Array<Color>): SmartRefreshForDropBoxModel {
        this.progressBackgroundColorSchemeResource = resource
        return this
    }

    func setTextColor(textColor: Color): SmartRefreshForDropBoxModel {
        this.textColor = textColor
        return this
    }

    func setTextTimeMarginTop(textTimeMarginTop: Float64): SmartRefreshForDropBoxModel {
        this.textTimeMarginTop = textTimeMarginTop
        return this
    }

    func setTextSizeTitle(textSizeTitle: Float64): SmartRefreshForDropBoxModel {
        this.textSizeTitle = textSizeTitle
        return this
    }

    func setTextSizeTime(textSizeTime: Float64): SmartRefreshForDropBoxModel {
        this.textSizeTime = textSizeTime
        return this
    }

    func setRefreshHeaderRelease(refreshHeaderRelease: String): SmartRefreshForDropBoxModel {
        this.refreshHeaderRelease = refreshHeaderRelease
        return this
    }

    func setRefreshHeaderPullDown(refreshHeaderPullDown: String): SmartRefreshForDropBoxModel {
        this.refreshHeaderPullDown = refreshHeaderPullDown
        return this
    }

    func setRefreshHeaderRefreshing(refreshHeaderRefreshing: String): SmartRefreshForDropBoxModel {
        this.refreshHeaderRefreshing = refreshHeaderRefreshing
        return this
    }

    func setRefreshHeaderRefreshFinish(refreshHeaderRefreshFinish: String): SmartRefreshForDropBoxModel {
        this.refreshHeaderRefreshFinish = refreshHeaderRefreshFinish
        return this
    }

    func setRefreshHeaderFailed(refreshHeaderFailed: String): SmartRefreshForDropBoxModel {
        this.refreshHeaderFailed = refreshHeaderFailed
        return this
    }

    func setDragRate(dragRate: Float64): SmartRefreshForDropBoxModel {
        var dragRateTemp = dragRate
        if (this.headerMaxDragRate <= dragRate) {
            dragRateTemp = this.headerMaxDragRate
        }
        this.dragRate = dragRateTemp
        return this
    }

    func setHeaderMaxDragRate(headerDragRate: Float64): SmartRefreshForDropBoxModel {
        var headerDragRateTemp = dragRate
        if (1.0 <= headerDragRate) {
            headerDragRateTemp = 1.0
        }
        this.headerMaxDragRate = headerDragRateTemp
        return this
    }

    func setFooterMaxDragRate(footerDragRate: Float64): SmartRefreshForDropBoxModel {
        var footerDragRateTemp = footerDragRate
        if (1.0 <= footerDragRate) {
            footerDragRateTemp = 1.0
        }
        this.footerMaxDragRate = footerDragRateTemp
        return this
    }

    //    func setReboundDuration(duration: Duration): SmartRefreshForDropBoxModel {
    //        this.refreshDuration = duration
    //        return this
    //    }

    func setEnableRefresh(enableRefresh: Bool): SmartRefreshForDropBoxModel {
        this.enableRefresh = enableRefresh
        return this
    }

    func getEnableRefresh(): Bool {
        return this.enableRefresh
    }

    func setEnableLoadMore(enableLoadMore: Bool): SmartRefreshForDropBoxModel {
        this.enableLoadMore = enableLoadMore
        return this
    }

    func getEnableLoadMore(): Bool {
        return this.enableLoadMore
    }

    func setSrlHeaderInsetStart(srlHeaderInsetStart: Float64): SmartRefreshForDropBoxModel {
        this.srlHeaderInsetStart = srlHeaderInsetStart
        return this
    }

    func getSrlHeaderInsetStart(): Float64 {
        return this.srlHeaderInsetStart
    }

    func setSrlFooterInsetStart(srlFooterInsetStart: Float64): SmartRefreshForDropBoxModel {
        this.srlFooterInsetStart = srlFooterInsetStart
        return this
    }

    func getSrlFooterInsetStart(): Float64 {
        return this.srlFooterInsetStart
    }

    func isFinishRefresh(): Bool {
        if (refreshState == RefreshStateEnum.REFRESHING) {
            return true
        } else {
            return false
        }
    }

    func getState(): RefreshStateEnum {
        return this.refreshState
    }

    func isFinishLoadMore(): RefreshStateEnum {
        return this.refreshState
    }

    func getDownYOffset(): Float64 {
        return this.downYOffset
    }

    func setExpand(expand: Bool): SmartRefreshForDropBoxModel {
        this.expand = expand
        return this
    }

    func setTitleName(titleName: String): SmartRefreshForDropBoxModel {
        this.titleName = titleName
        return this
    }

    func setZHeaderIndex(zHeaderIndex: Int32): SmartRefreshForDropBoxModel {
        this.zHeaderIndex = zHeaderIndex
        return this
    }

    func setZFooterHeight(zFooterIndex: Int32): SmartRefreshForDropBoxModel {
        this.zFooterIndex = zFooterIndex
        return this
    }

    func setZMainIndex(zMainIndex: Int32): SmartRefreshForDropBoxModel {
        this.zMainIndex = zMainIndex
        return this
    }

    func setFooterHeight(footerHeight: Float64): SmartRefreshForDropBoxModel {
        this.footerHeight = footerHeight
        return this
    }

    func setCurrentMouseX(currentMouseX: Float64): SmartRefreshForDropBoxModel {
        this.currentMouseX = currentMouseX
        return this
    }

    func getCurrentMouseX(): Float64 {
        return this.currentMouseX
    }

    func getBackgroundShadowColor(): Color {
        return this.backgroundShadowColor
    }

    func setBackgroundShadowColor(backgroundShadowColor: Color): SmartRefreshForDropBoxModel {
        this.backgroundShadowColor = backgroundShadowColor
        return this
    }

    func getHeaderRefreshId(): ?Timer {
        return this.headerRefreshId
    }

    func setHeaderRefreshId(headerRefreshId: Timer): SmartRefreshForDropBoxModel {
        this.headerRefreshId = headerRefreshId
        return this
    }

    func getBottomRefreshId(): ?Timer {
        return this.bottomRefreshId
    }

    func setBottomRefreshId(bottomRefreshId: Timer): SmartRefreshForDropBoxModel {
        this.bottomRefreshId = bottomRefreshId
        return this
    }

    func getTimeShowState(): Bool {
        return this.timeShowState
    }

    func setTimeShowState(timeShowState: Bool): SmartRefreshForDropBoxModel {
        this.timeShowState = timeShowState
        return this
    }

    func getRefreshPosition(): RefreshPositionEnum {
        return this.refreshPosition
    }

    func setRefreshPosition(refreshPosition: RefreshPositionEnum): SmartRefreshForDropBoxModel {
        this.refreshPosition = refreshPosition
        if (this.refreshPosition == RefreshPositionEnum.TOP) {
            this.headerIsRefresh = true
            this.footerIsRefresh = false
        }
        if (this.refreshPosition == RefreshPositionEnum.BOTTOM) {
            this.headerIsRefresh = false
            this.footerIsRefresh = true
        }
        if (this.refreshPosition == RefreshPositionEnum.TOP_AND_BOTTOM) {
            this.headerIsRefresh = true
            this.footerIsRefresh = true
        }
        return this
    }

    func getFixedContent(): Bool {
        return this.fixedContent
    }

    func setFixedContent(fixedContent: Bool): SmartRefreshForDropBoxModel {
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

    public func setBackgroundColor(color: Color): SmartRefreshForDropBoxModel { //设置主题色
        this.backgroundColor = color
        return this
    }

    func setRefreshHeaderDataCallback(callback: () -> Unit): SmartRefreshForDropBoxModel { //设置头部刷新时的回调
        this.refreshHeaderDataCallback = callback
        return this
    }

    func setRefreshBottomDataCallback(callback: () -> Unit): SmartRefreshForDropBoxModel { //设置头部刷新时的回调
        this.refreshBottomDataCallback = callback
        return this
    }

    public func setRefreshHeaderCallback(callback: () -> Unit): SmartRefreshForDropBoxModel { //设置头部刷新时的回调
        this.refreshHeaderCallback = callback
        return this
    }

    public func setRefreshBottomCallback(callback: () -> Unit): SmartRefreshForDropBoxModel { //设置尾部刷新时的回调
        this.refreshBottomCallback = callback
        return this
    }

    func getBackgroundColor(): Color {
        return this.backgroundColor
    }

    func setNoInit(initRefreshing: Bool): SmartRefreshForDropBoxModel {
        this.initRefreshing = initRefreshing
        return this
    }

    func setToRefreshDuration(toRefreshDuration: Duration): SmartRefreshForDropBoxModel {
        this.toRefreshDuration = toRefreshDuration
        return this
    }

    func getToRefreshDuration(): Duration {
        return this.toRefreshDuration
    }

    //    public func setRefreshDuration(refreshDuration: Duration): SmartRefreshForDropBoxModel {
    //        this.refreshDuration = refreshDuration
    //        return this
    //    }
    //
    //    func getRefreshDuration(): Duration {
    //        return this.refreshDuration
    //    }

    func setInitFooterHeight(initFooterHeight: Float64): SmartRefreshForDropBoxModel {
        this.initFooterHeight = initFooterHeight
        return this
    }

    func getInitFooterHeight(): Float64 {
        return this.initFooterHeight
    }

    func setInitHeaderHeight(initHeaderHeight: Float64): SmartRefreshForDropBoxModel {
        this.initHeaderHeight = initHeaderHeight
        return this
    }

    func getInitHeaderHeight(): Float64 {
        return this.initHeaderHeight
    }

    func setHeaderHeight(headerHeight: Float64): SmartRefreshForDropBoxModel {
        this.headerHeight = headerHeight
        return this
    }

    func getHeaderHeight(): Float64 {
        return this.headerHeight
    }

    /**
     * 用户设置数据获取方法，下拉刷新触发时会调用，数据获取完毕，调用回调方法通知头部组件结束
     *
     * @param headerDataCallback 下拉刷新接口回调
     * @return SmartRefreshForDropBoxModel 当前对象
     */
    public func setHeaderDataCallback(headerDataCallback: (() -> Unit) -> Unit): SmartRefreshForDropBoxModel {
        this.headerDataCallback = headerDataCallback
        return this
    }

    /**
     * 用户设置数据获取方法，上拉刷新触发时会调用，数据获取完毕，调用回调方法通知底部组件结束
     *
     * @param footerDataCallback 下拉刷新接口回调
     * @return SmartRefreshForDropBoxModel 当前对象
     */
    public func setFooterDataCallback(footerDataCallback: (() -> Unit) -> Unit): SmartRefreshForDropBoxModel {
        this.footerDataCallback = footerDataCallback
        return this
    }
}
