/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights reserved.
 */
package refreshlayout.delivery

import ohos.state_macro_manage.*
import ohos.hilog.Hilog

@Component
public class SmartRefreshForDeliverySample {
    @Link
    var modelDelivery: SmartRefreshForDeliverySampleModel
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
    func refreshClose() {
        modelDelivery.refreshTimeOut = Timer.once(modelDelivery.getRefreshFinishStopDuration()) {
            =>
            modelDelivery.refreshTimeOut = Option<Timer>.None
            headerIsVisibleLoadMore = false
            refreshClose(RefreshLocationEnum.HEAD)
            modelDelivery.lastRefreshTime = DateTime.now()
            closeHeaderRefresh() //关闭头部刷新效果
            modelDelivery.refreshHeaderDataCallback()
        }
    }

    func refreshClose(location: RefreshLocationEnum) {
        needScroller = true
        modelDelivery.refreshState = RefreshStateEnum.NONE_REFRESH
    }

    protected override func aboutToAppear() {
        if (modelDelivery.initRefreshing) { //初始化刷新  头部允许刷新
            scrollerInit()
        }
    }

    func scrollerInit() {
        headerIsVisibleLoadMore = true
        headerHeight = modelDelivery.initHeaderHeight
        modelDelivery.headerHeight = headerHeight
        modelDelivery.refreshState = RefreshStateEnum.REFRESHING
        modelDelivery.refreshHeaderCallback()
        //        if (modelDelivery.getRefreshFinishStopDuration() > 0 * Duration.millisecond) { //刷新结束过后停留的时间
        //            Timer.once(modelDelivery.refreshDuration) {
        //                => modelDelivery.refreshState = RefreshStateEnum.REFRESH_FINISH
        //            }
        //        }
        modelDelivery.headerDataCallback(
            {
                =>
                modelDelivery.refreshState = RefreshStateEnum.REFRESH_FINISH // 刷新状态更新 - 刷新结束
                refreshClose()
            }
        )
        //        modelDelivery.refreshTimeOut = Timer.once(
        //            modelDelivery.refreshDuration + modelDelivery.getRefreshFinishStopDuration()) {
        //            =>
        //            headerHeight = 0.0
        //            modelDelivery.headerHeight = 0.0
        //            headerIsVisibleLoadMore = false
        //            refreshClose(RefreshLocationEnum.HEAD)
        //            modelDelivery.refreshTimeOut = Option<Timer>.None
        //            closeHeaderRefresh() //关闭头部刷新效果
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
            if (modelDelivery.headerIsRefresh) {
                if (modelDelivery.fixedContent && !modelDelivery.flyRefreshHeaderIsShow) {
                    Flex() {
                        header()
                    }
                        .height(headerHeight)
                        .zIndex(modelDelivery.zHeaderIndex)
                        .backgroundColor(modelDelivery.getBackgroundShadowColor())
                        .visibility(binaryOperation(headerIsVisibleLoadMore && modelDelivery.enableRefresh))
                }
            }
            Scroll(modelDelivery.scroller) {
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
                                modelDelivery.refreshHeaderCallbackState = true
                                modelDelivery.refreshBottomCallbackState = false
                                modelDelivery.scrollLocation = RefreshLocationEnum.HEAD
                            case Edge.Bottom =>
                                modelDelivery.refreshBottomCallbackState = true
                                modelDelivery.refreshHeaderCallbackState = false
                                modelDelivery.firstArriveBottomEdgeOffsetY = modelDelivery
                                    .scroller
                                    .currentOffset()
                                    .yOffset
                                modelDelivery.scrollLocation = RefreshLocationEnum.FOOT
                            case _ => ()
                        }
                    })
                .onScroll(
                    {
                        position => if (!modelDelivery.disableContentWhenRefresh && (modelDelivery.refreshState == RefreshStateEnum
                            .REFRESHING || modelDelivery.refreshState == RefreshStateEnum.REFRESH_FINISH)) {
                        //do nothing->设置下拉刷新过程中不可以拖动
                        } else {
                            if (modelDelivery.fixedContent != modelDelivery.oldFixedContent) {
                                needScroller = true
                                modelDelivery.oldFixedContent = modelDelivery.fixedContent
                            }
                            modelDelivery.latestYOffset = modelDelivery
                                .scroller
                                .currentOffset()
                                .yOffset
                            scrollerEventFunction()
                        }
                    })
                .onTouch({
                    event: TouchEvent => contentEnableScroll(event)
                })

            if (modelDelivery.footerIsRefresh) {
                Flex(FlexParams(justifyContent: FlexAlign.Center, alignItems: ItemAlign.Center)) {
                    footer()
                }
                    .opacity(1)
                    .height(footerHeightPercentage)
                    .backgroundColor(modelDelivery.getBackgroundShadowColor())
                    .visibility(binaryOperation(footerIsVisibleLoadMore && modelDelivery.enableLoadMore))
            }
        }
            .height(100.percent)
            .onAreaChange({
                oldValue, newValue => columnAreaChangeHeight = Float64(newValue.height)
            })
    }

    func scrollerIsEnableRollWhenRefreshingFunction() {
        if (modelDelivery.refreshState == RefreshStateEnum.REFRESHING || modelDelivery.refreshState == RefreshStateEnum
            .REFRESH_FINISH) {
            if (modelDelivery.scrollLocation == RefreshLocationEnum.HEAD) {
                if (!modelDelivery.disableContentWhenRefresh) {
                    scrollerIsEnableRollWhenRefreshing = false
                } else {
                    scrollerIsEnableRollWhenRefreshing = true
                }
            }
            if (modelDelivery.scrollLocation == RefreshLocationEnum.FOOT) {
                if (!modelDelivery.disableContentWhenLoading) {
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
        if (modelDelivery.scrollLocation == RefreshLocationEnum.HEAD && needScroller) {
            needScroller = false
            modelDelivery.scrollerEndYOffset = 0.0
            modelDelivery.scrollerEndState = true
            headerHeight = modelDelivery.initHeaderHeight
            modelDelivery.headerHeight = modelDelivery.initHeaderHeight
        } else if (modelDelivery.scrollLocation == RefreshLocationEnum.FOOT && needScroller) {
            needScroller = false
            modelDelivery.scrollerEndYOffset = modelDelivery.firstArriveBottomEdgeOffsetY
            modelDelivery.scrollerEndState = true
            if (modelDelivery.enableScrollContentWhenLoaded) { //是否在加载完成之后滚动内容显示新数据
                modelDelivery
                    .scroller
                    .scrollEdge(Edge.Bottom)
            } else {
                if (modelDelivery.refreshState == RefreshStateEnum.TO_REFRESH
                    || modelDelivery.refreshState == RefreshStateEnum.REFRESHING
                    || modelDelivery.refreshState == RefreshStateEnum.REFRESH_FINISH) {
                    modelDelivery
                        .scroller
                        .scrollEdge(Edge.Bottom)
                } else {
                    modelDelivery
                        .scroller
                        .scrollTo(xOffset: 0.0, yOffset: modelDelivery.firstArriveBottomEdgeOffsetY)
                }
            }
        }
    }

    func contentEnableScroll(event: TouchEvent) {
        //判断头部刷新时是否可以滚动
        //只能头部控制刷新时，不可以操作。底部加载时，设置列表不可以操作需要刷新页面设置scrollable，则内容会回到顶部。
        if (modelDelivery.refreshState == RefreshStateEnum.REFRESHING || modelDelivery.refreshState == RefreshStateEnum
            .REFRESH_FINISH) {
            if (modelDelivery.scrollLocation == RefreshLocationEnum.HEAD && modelDelivery.disableContentWhenRefresh) {
                touchEventFunction(event)
            } else {
                scrollerIsEnableRollWhenRefreshingFunction()
            }
            if (modelDelivery.scrollLocation == RefreshLocationEnum.FOOT && modelDelivery.disableContentWhenLoading) {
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
                modelDelivery.headerHeight = 0.0
                modelDelivery.initScrollerYOffset = this
                    .modelDelivery
                    .scroller
                    .currentOffset()
                    .yOffset
                modelDelivery.downY = event.touches[0].y
            case TouchType.Move =>
                modelDelivery.currentMouseX = event.touches[0].screenX
                modelDelivery.downYOffset = event.touches[0].y - modelDelivery.downY
                //记录拖拽方向
                if (modelDelivery.downYOffset > 0.0) {
                    modelDelivery.dragDirection = true
                } else {
                    modelDelivery.dragDirection = false
                }
                //到达底部，而向下拖动，则清楚到达底部的标识
                if (modelDelivery.scrollLocation == RefreshLocationEnum.FOOT && modelDelivery.dragDirection) {
                    modelDelivery.scrollLocation = RefreshLocationEnum.MIDDER
                }
                // 下拉方向判断头部刷新
                if (modelDelivery.dragDirection) {
                    if (modelDelivery.downYOffset > modelDelivery.initScrollerYOffset) {
                        headerIsVisibleLoadMore = true
                        footerIsVisibleLoadMore = false
                    }
                    //下拉头部刷新样式回调
                    if (modelDelivery.refreshHeaderCallbackState && modelDelivery.headerRefreshId == Option<Timer>.None &&
                        modelDelivery.headerHeight > (modelDelivery.initHeaderHeight / 2.0)) {
                        modelDelivery.refreshHeaderCallbackState = false
                        modelDelivery.refreshHeaderCallback()
                    }
                    dragDownDirection_Move(event)
                    return
                } else { // 尾部刷新
                    //scroll的高度小于整个屏幕的高度
                    if (columnAreaChangeHeight > scrollAreaChangeHeight) {
                        headerIsVisibleLoadMore = false
                        footerIsVisibleLoadMore = true
                        if (modelDelivery.refreshBottomCallbackState && modelDelivery.bottomRefreshId == Option<Timer>
                            .None) {
                            modelDelivery.refreshBottomCallbackState = false
                            modelDelivery.refreshBottomCallback()
                        }
                        dragUpDirection_Move(event)
                    } else { //scroll的高度大于、等于整个屏幕的高度
                        if (modelDelivery.firstArriveBottomEdgeOffsetY == 0.0 || modelDelivery.scrollLocation != RefreshLocationEnum
                            .FOOT) { //第一次进入，高度为默认高度0
                            headerIsVisibleLoadMore = false
                            footerIsVisibleLoadMore = false
                        } else {
                            if (abs(modelDelivery.downYOffset) > (modelDelivery.firstArriveBottomEdgeOffsetY - modelDelivery
                                .initScrollerYOffset)) {
                                headerIsVisibleLoadMore = false
                                footerIsVisibleLoadMore = true
                            }
                        }
                        if (modelDelivery.scrollLocation == RefreshLocationEnum.FOOT) {
                            footerIsVisibleLoadMore = true
                            if (modelDelivery.refreshBottomCallbackState && modelDelivery.bottomRefreshId == Option<Timer>
                                .None) {
                                modelDelivery.refreshBottomCallbackState = false
                                modelDelivery.refreshBottomCallback()
                            }
                            dragUpDirection_Move(event)
                        }
                    }
                }
            case TouchType.Up => // 手指抬起
                if (modelDelivery.dragDirection && headerIsVisibleLoadMore) {
                    dragDownDirection_UP(modelDelivery.downYOffset)
                } else if (!modelDelivery.dragDirection && footerIsVisibleLoadMore) {
                    dragUpDirection_UP(abs(modelDelivery.downYOffset))
                }
            case TouchType.Cancel => index = index
            case _ => index = index
        }
    }

    func dragDownDirection_Move(event: TouchEvent) {
        match (modelDelivery.refreshState) {
            case RefreshStateEnum.NONE_REFRESH => modelDelivery.refreshState = RefreshStateEnum.TO_REFRESH
            case RefreshStateEnum.TO_REFRESH =>
                var dragOffsetY: Float64 = abs(event.touches[0].y - modelDelivery.downY) + modelDelivery
                    .srlHeaderInsetStart
                if (headerHeight <= modelDelivery.initHeaderHeight) {
                    headerHeight = dragOffsetY
                    modelDelivery.headerHeight = dragOffsetY
                }
                if (dragOffsetY > modelDelivery.initHeaderHeight) { //下拉超过默认值
                    //下拉超出初始范围
                    headerHeight = modelDelivery.initHeaderHeight + pow(dragOffsetY - modelDelivery.initHeaderHeight,
                        modelDelivery.dragRate)
                    modelDelivery.headerHeight = headerHeight
                }
                modelDelivery.refreshState = RefreshStateEnum.TO_REFRESH
            case RefreshStateEnum.REFRESHING =>
                if ((event.touches[0].y - modelDelivery.downY) > 0.0) {
                    headerHeight = modelDelivery.initHeaderHeight + pow(event.touches[0].y - modelDelivery.downY,
                        modelDelivery.dragRate)
                    modelDelivery.headerHeight = headerHeight
                }
            case _ => index = index
        }
    }

    func dragDownDirection_UP(downYOffsetParam: Float64) {
        if (modelDelivery.refreshState != RefreshStateEnum.NONE_REFRESH) {
            if (modelDelivery.refreshState == RefreshStateEnum.TO_REFRESH) {
                if (headerHeight < (modelDelivery.initHeaderHeight * modelDelivery.headerTriggerRate)) { //未下滑到指定位置则不刷新(头部高度小于默认高度)
                    headerIsVisibleLoadMore = false //小于头部固定高度时，则隐藏头部
                    closeHeaderRefresh() //关闭头部刷新效果
                    refreshClose(RefreshLocationEnum.HEAD)
                } else {
                    headerHeight = modelDelivery.initHeaderHeight //重置头部高度
                    modelDelivery.headerHeight = modelDelivery.initHeaderHeight
                    needScroller = true
                    modelDelivery.refreshState = RefreshStateEnum.REFRESHING //更改为刷新态
                    if (modelDelivery.refreshTimeOut == Option<Timer>.None) {
                        modelDelivery.headerDataCallback(
                            {
                                =>
                                modelDelivery.refreshState = RefreshStateEnum.REFRESH_FINISH // 刷新状态更新 - 刷新结束
                                refreshClose()
                            }
                        )
                        //                        if (modelDelivery.getRefreshFinishStopDuration() > Duration.Zero) {
                        //                            Timer.once(modelDelivery.refreshDuration) {
                        //                                => modelDelivery.refreshState = RefreshStateEnum.REFRESH_FINISH
                        //                            }
                        //                        }
                        //                        modelDelivery.refreshTimeOut = Timer.once(
                        //                            this
                        //                                .modelDelivery
                        //                                .refreshDuration + this
                        //                                .modelDelivery
                        //                                .getRefreshFinishStopDuration()) {
                        //                            modelDelivery.refreshTimeOut = Option<Timer>.None
                        //                            headerIsVisibleLoadMore = false
                        //                            refreshClose(RefreshLocationEnum.HEAD)
                        //                            modelDelivery.lastRefreshTime = DateTime.now()
                        //                            closeHeaderRefresh() //关闭头部刷新效果
                        //                            modelDelivery.refreshHeaderDataCallback()
                        //                        }
                    }
                }
            } else if (modelDelivery.refreshState == RefreshStateEnum.REFRESHING) {
                headerHeight = modelDelivery.initHeaderHeight //重置头部高度
                modelDelivery.headerHeight = modelDelivery.initHeaderHeight
            }
        }
    }

    func dragUpDirection_Move(event: TouchEvent) {
        var dragOffsetY: Float64 = abs(event.touches[0].y - modelDelivery.downY) + modelDelivery.srlFooterInsetStart
        if (footerHeight < modelDelivery.initFooterHeight && modelDelivery.refreshState != RefreshStateEnum.REFRESHING) {
            footerHeight = dragOffsetY
            scrollHeight = columnAreaChangeHeight - footerHeight
            footerHeightPercentage = (footerHeight / columnAreaChangeHeight * 100.0).percent
            scrollHeightPercentage = (scrollHeight / columnAreaChangeHeight * 100.0).percent
            modelDelivery.footerHeight = footerHeight
        } else {
            if (modelDelivery.refreshState != RefreshStateEnum.REFRESHING
                && (modelDelivery.downY - event.touches[0].y) > 0.0 && dragOffsetY > modelDelivery.initFooterHeight) { //非刷新状态上拉
                footerHeight = modelDelivery.initFooterHeight + pow(dragOffsetY - modelDelivery.initFooterHeight,
                    modelDelivery.dragRate)
                modelDelivery.footerHeight = footerHeight
                scrollHeight = columnAreaChangeHeight - footerHeight
                footerHeightPercentage = (footerHeight / columnAreaChangeHeight * 100.0).percent
                scrollHeightPercentage = (scrollHeight / columnAreaChangeHeight * 100.0).percent
                modelDelivery.refreshState = RefreshStateEnum.TO_REFRESH
            }
            if (modelDelivery.refreshState == RefreshStateEnum.REFRESHING && dragOffsetY > 0.0) {
                footerHeight = modelDelivery.initFooterHeight + pow(
                    dragOffsetY,
                    this
                        .modelDelivery
                        .dragRate
                )
                modelDelivery.footerHeight = footerHeight
            }
        }
    }

    func dragUpDirection_UP(downYOffsetParam: Float64) {
        if (modelDelivery.refreshState != RefreshStateEnum.NONE_REFRESH) {
            if (this
                .modelDelivery
                .refreshState == RefreshStateEnum.TO_REFRESH) {
                if (downYOffsetParam <= (modelDelivery.initFooterHeight * modelDelivery.footerTriggerRate)) { //未下滑到指定位置则不刷新
                    footerIsVisibleLoadMore = false //小于尾部固定高度时，则隐藏尾部
                    refreshClose(RefreshLocationEnum.HEAD)
                    footerHeight = 0.0
                    modelDelivery.footerHeight = footerHeight
                    footerHeightPercentage = 0.percent
                    scrollHeightPercentage = 100.percent
                } else {
                    footerHeight = modelDelivery.initFooterHeight //重置尾部高度
                    modelDelivery.footerHeight = footerHeight
                    footerHeightPercentage = (footerHeight / columnAreaChangeHeight * 100.0).percent
                    scrollHeightPercentage = ((columnAreaChangeHeight - footerHeight) / columnAreaChangeHeight * 100.0)
                        .percent
                    needScroller = true
                    modelDelivery.refreshState = RefreshStateEnum.REFRESHING //更改为刷新态
                    if (modelDelivery.refreshTimeOut == Option<Timer>.None) {
                        modelDelivery.headerDataCallback(
                            {
                                =>
                                modelDelivery.refreshState = RefreshStateEnum.REFRESH_FINISH // 刷新状态更新 - 刷新结束
                                refreshClose()
                            }
                        )
                        //                        if (modelDelivery.getRefreshFinishStopDuration() > Duration.Zero) { //刷新结束过后停留的时间
                        //                            Timer.once(modelDelivery.refreshDuration) {
                        //                                => modelDelivery.refreshState = RefreshStateEnum.REFRESH_FINISH
                        //                            }
                        //                        }
                        //                        modelDelivery.refreshTimeOut = Timer.once(
                        //                            modelDelivery.refreshDuration + modelDelivery.getRefreshFinishStopDuration()) {
                        //                            footerIsVisibleLoadMore = false
                        //                            refreshClose(RefreshLocationEnum.HEAD)
                        //                            modelDelivery.refreshTimeOut = Option<Timer>.None
                        //                            modelDelivery.lastRefreshTime = DateTime.now()
                        //                            closeFooterRefresh()
                        //                            modelDelivery.refreshBottomDataCallback()
                        //                        }
                    }
                }
            } else if (modelDelivery.refreshState == RefreshStateEnum.REFRESHING) {
                footerHeight = modelDelivery.initFooterHeight //重置尾部高度
                modelDelivery.footerHeight = footerHeight
            }
        }
    }

    func closeHeaderRefresh() {
        launch {
            headerHeight = 0.0
            modelDelivery.headerHeight = 0.0
            modelDelivery.refreshHeaderCallbackState = true
            modelDelivery.refreshBottomCallbackState = false
            scrollerIsEnableRollWhenRefreshing = true //结束刷新，设置scroll可以滚动
            modelDelivery.headerRefreshId?.cancel()
            modelDelivery.headerRefreshId = Option<Timer>.None
        }
    }

    func closeFooterRefresh() {
        launch {
            footerHeight = 0.0
            modelDelivery.footerHeight = footerHeight
            footerHeightPercentage = 0.percent
            scrollHeightPercentage = 100.percent
            modelDelivery.refreshHeaderCallbackState = false
            modelDelivery.refreshBottomCallbackState = true
            scrollerIsEnableRollWhenRefreshing = true
            modelDelivery.bottomRefreshId?.cancel()
            modelDelivery.bottomRefreshId = Option<Timer>.None
        }
    }
}

@Observed
public class SmartRefreshForDeliverySampleModel {
    var scroller: Scroller = Scroller()
    var headerHeight: Float64 = 10.0 //实际头部高度
    var initHeaderHeight: Float64 = 200.0 //标准头部高度

    var downY: Float64 = 0.0
    var currentMouseX: Float64 = 0.0 //获取下拉中鼠标的X轴坐标
    var scrollLocation: RefreshLocationEnum = RefreshLocationEnum.HEAD
    //    var refreshDuration: Duration = 5000 * Duration.millisecond //刷新态持续时间
    var toRefreshDuration: Duration = 250 * Duration.millisecond
    var refreshTimeOut: ?Timer = Option<Timer>.None
    var refreshInterval: Float64 = 0.0
    var initRefreshing: Bool = true
    var latestYOffset: Float64 = 0.0
    var refreshState: RefreshStateEnum = RefreshStateEnum.NONE_REFRESH //刷新状态
    var zHeaderIndex: Int32 = 2 //首部zIndex
    var zMainIndex: Int32 = 2;
    var zFooterIndex: Int32 = 2;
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

    //waveSwipe
    var downYOffset: Float64 = 0.0
    var fixedContent: Bool = true
    var oldFixedContent: Bool = true
    var waterDropYTopCoordinate: Float64 = 0.0
    var waterDropYMiddleCoordinate: Float64 = 400.0
    var waterDropYBottomCoordinate: Float64 = 600.0
    //classics
    var classicsSpinnerStyle: SpinnerStyleEnum = SpinnerStyleEnum.FIXED_BEHIND
    var drawableSize: Float64 = 100.0
    var drawableArrow: Bool = true
    var drawableArrowSize: Float64 = 100.0
    var drawableProgress: Bool = true
    var drawableProgressSize: Float64 = 50.0
    var drawableMarginRight: Float64 = 130.0
    var timeShowState: Bool = true
    var headerRefreshId: ?Timer = Option<Timer>.None
    var bottomRefreshId: ?Timer = Option<Timer>.None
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

    //bottom
    var footerHeight: Float64 = 210.0 //实际头部高度
    var initFooterHeight: Float64 = 210.0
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

    //bottomClassics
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
    var footerTriggerRate: Float64 = 1.0
    var headerDataCallback: (() -> Unit) -> Unit = {
        getDateFinishCallback: () -> Unit => ()
    } // 用户设置数据获取方法，下拉刷新触发时会调用，数据获取完毕，调用getDateFinishCallback方法通知头部组件结束

    @Publish
    var refreshPosition: RefreshPositionEnum = RefreshPositionEnum.TOP_AND_BOTTOM
    @Publish
    var headerIsRefresh: Bool = true
    @Publish
    var footerIsRefresh: Bool = true

    public func setEnableScrollContentWhenLoaded(enableScrollContentWhenLoaded: Bool): SmartRefreshForDeliverySampleModel {
        this.enableScrollContentWhenLoaded = enableScrollContentWhenLoaded
        return this
    }

    public func setRefreshFinishStopDuration(refreshFinishStopDuration: Duration): SmartRefreshForDeliverySampleModel {
        this.refreshFinishStopDuration = refreshFinishStopDuration
        return this
    }

    public func getRefreshFinishStopDuration(): Duration {
        return this.refreshFinishStopDuration
    }

    public func setHeaderTriggerRate(headerTriggerRate: Float64): SmartRefreshForDeliverySampleModel {
        this.headerTriggerRate = headerTriggerRate
        return this
    }

    public func setFooterTriggerRate(footerTriggerRate: Float64): SmartRefreshForDeliverySampleModel {
        this.footerTriggerRate = footerTriggerRate
        return this
    }

    public func setClassicsBottomAccentColor(classicsBottomAccentColor: Color): SmartRefreshForDeliverySampleModel {
        this.classicsBottomAccentColor = classicsBottomAccentColor
        return this
    }

    public func getClassicsBottomAccentColor(): Color {
        return this.classicsBottomAccentColor
    }

    public func setClassicsBottomSpinnerStyle(classicsBottomSpinnerStyle: SpinnerStyleEnum): SmartRefreshForDeliverySampleModel {
        this.classicsBottomSpinnerStyle = classicsBottomSpinnerStyle
        return this
    }

    public func setClassicsBottomDrawableArrow(classicsBottomDrawableArrow: Bool): SmartRefreshForDeliverySampleModel {
        this.classicsBottomDrawableArrow = classicsBottomDrawableArrow
        return this
    }

    public func getClassicsBottomDrawableArrow(): Bool {
        return this.classicsBottomDrawableArrow
    }

    public func setClassicsBottomDrawableSize(classicsBottomDrawableSize: Float64): SmartRefreshForDeliverySampleModel {
        this.classicsBottomDrawableSize = classicsBottomDrawableSize
        return this
    }

    public func setClassicsBottomDrawableArrowSize(classicsBottomDrawableArrowSize: Float64): SmartRefreshForDeliverySampleModel {
        this.classicsBottomDrawableArrowSize = classicsBottomDrawableArrowSize
        return this
    }

    public func setClassicsBottomDrawableMarginRight(classicsBottomDrawableMarginRight: Float64): SmartRefreshForDeliverySampleModel {
        this.classicsBottomDrawableMarginRight = classicsBottomDrawableMarginRight
        return this
    }

    public func setRefreshFooterPullDown(classicsBottomRefreshPullDown: String): SmartRefreshForDeliverySampleModel {
        this.classicsBottomRefreshPullDown = classicsBottomRefreshPullDown
        return this
    }

    public func setRefreshFooterRelease(classicsBottomRefreshRelease: String): SmartRefreshForDeliverySampleModel {
        this.classicsBottomRefreshRelease = classicsBottomRefreshRelease
        return this
    }

    public func setRefreshFooterRefreshing(classicsBottomRefreshRefreshing: String): SmartRefreshForDeliverySampleModel {
        this.classicsBottomRefreshRefreshing = classicsBottomRefreshRefreshing
        return this
    }

    public func setFefreshFooterFailed(classicsBottomRefreshFailed: String): SmartRefreshForDeliverySampleModel {
        this.classicsBottomRefreshFailed = classicsBottomRefreshFailed
        return this
    }

    public func setFooterTextSizeTitle(classicsBottomTextSizeTitle: Float64): SmartRefreshForDeliverySampleModel {
        this.classicsBottomTextSizeTitle = classicsBottomTextSizeTitle
        return this
    }

    public func setFooterTextSizeTime(classicsBottomTextSizeTime: Float64): SmartRefreshForDeliverySampleModel {
        this.classicsBottomTextSizeTime = classicsBottomTextSizeTime
        return this
    }

    public func setEnableLoadMoreWhenContentNotFull(enableLoadMoreWhenContentNotFull: Bool): SmartRefreshForDeliverySampleModel {
        this.enableLoadMoreWhenContentNotFull = enableLoadMoreWhenContentNotFull
        return this
    }

    public func getEnableLoadMoreWhenContentNotFull(): Bool {
        return this.enableLoadMoreWhenContentNotFull
    }

    public func setDisableContentWhenRefresh(disableContentWhenRefresh: Bool): SmartRefreshForDeliverySampleModel {
        this.disableContentWhenRefresh = disableContentWhenRefresh
        return this
    }

    public func getDisableContentWhenRefresh(): Bool {
        return this.disableContentWhenRefresh
    }

    public func setDisableContentWhenLoading(disableContentWhenLoading: Bool): SmartRefreshForDeliverySampleModel {
        this.disableContentWhenLoading = disableContentWhenLoading
        return this
    }

    public func getDisableContentWhenLoading(): Bool {
        return this.disableContentWhenLoading
    }

    public func setDrawableArrowSize(drawableArrowSize: Float64): SmartRefreshForDeliverySampleModel {
        if (this.drawableSize < this.drawableArrowSize) {
            this.drawableArrowSize = this.drawableSize
        } else {
            this.drawableArrowSize = drawableArrowSize
        }
        return this
    }

    public func setDrawableSize(drawableSize: Float64): SmartRefreshForDeliverySampleModel {
        this.drawableSize = drawableSize
        return this
    }

    public func setDrawableArrow(drawableArrow: Bool): SmartRefreshForDeliverySampleModel {
        this.drawableArrow = drawableArrow
        return this
    }

    public func getDrawableArrow(): Bool {
        return this.drawableArrow
    }

    public func setDrawableProgress(drawableProgress: Bool): SmartRefreshForDeliverySampleModel {
        this.drawableProgress = drawableProgress
        return this
    }

    public func getDrawableProgress(): Bool {
        return this.drawableProgress
    }

    public func setDrawableProgressSize(drawableProgressSize: Float64): SmartRefreshForDeliverySampleModel {
        this.drawableProgressSize = drawableProgressSize
        return this
    }

    public func setClassicsSpinnerStyle(classicsSpinnerStyle: SpinnerStyleEnum): SmartRefreshForDeliverySampleModel {
        this.classicsSpinnerStyle = classicsSpinnerStyle
        return this
    }

    public func setDrawableMarginRight(drawableMarginRight: Float64): SmartRefreshForDeliverySampleModel {
        this.drawableMarginRight = drawableMarginRight
        return this
    }

    public func getDrawableMarginRight(): Float64 {
        return this.drawableMarginRight
    }

    public func setAccentColor(accentColor: Color): SmartRefreshForDeliverySampleModel {
        this.accentColor = accentColor
        return this
    }

    public func getAccentColor(): Color {
        return this.accentColor
    }

    public func setProgressBackgroundColorSchemeResource(resource: Array<Color>): SmartRefreshForDeliverySampleModel {
        this.progressBackgroundColorSchemeResource = resource
        return this
    }

    public func setTextColor(textColor: Color): SmartRefreshForDeliverySampleModel {
        this.textColor = textColor
        return this
    }

    public func setTextTimeMarginTop(textTimeMarginTop: Float64): SmartRefreshForDeliverySampleModel {
        this.textTimeMarginTop = textTimeMarginTop
        return this
    }

    public func setTextSizeTitle(textSizeTitle: Float64): SmartRefreshForDeliverySampleModel {
        this.textSizeTitle = textSizeTitle
        return this
    }

    public func setTextSizeTime(textSizeTime: Float64): SmartRefreshForDeliverySampleModel {
        this.textSizeTime = textSizeTime
        return this
    }

    public func setRefreshHeaderRelease(refreshHeaderRelease: String): SmartRefreshForDeliverySampleModel {
        this.refreshHeaderRelease = refreshHeaderRelease
        return this
    }

    public func setRefreshHeaderPullDown(refreshHeaderPullDown: String): SmartRefreshForDeliverySampleModel {
        this.refreshHeaderPullDown = refreshHeaderPullDown
        return this
    }

    public func setRefreshHeaderRefreshing(refreshHeaderRefreshing: String): SmartRefreshForDeliverySampleModel {
        this.refreshHeaderRefreshing = refreshHeaderRefreshing
        return this
    }

    public func setRefreshHeaderRefreshFinish(refreshHeaderRefreshFinish: String): SmartRefreshForDeliverySampleModel {
        this.refreshHeaderRefreshFinish = refreshHeaderRefreshFinish
        return this
    }

    public func setRefreshHeaderFailed(refreshHeaderFailed: String): SmartRefreshForDeliverySampleModel {
        this.refreshHeaderFailed = refreshHeaderFailed
        return this
    }

    public func setDragRate(dragRate: Float64): SmartRefreshForDeliverySampleModel {
        var dragRateTemp = dragRate
        if (this.headerMaxDragRate <= dragRate) {
            dragRateTemp = this.headerMaxDragRate
        }
        this.dragRate = dragRateTemp
        return this
    }

    public func setHeaderMaxDragRate(headerDragRate: Float64): SmartRefreshForDeliverySampleModel {
        var headerDragRateTemp = dragRate
        if (1.0 <= headerDragRate) {
            headerDragRateTemp = 1.0
        }
        this.headerMaxDragRate = headerDragRateTemp
        return this
    }

    public func setFooterMaxDragRate(footerDragRate: Float64): SmartRefreshForDeliverySampleModel {
        var footerDragRateTemp = footerDragRate
        if (1.0 <= footerDragRate) {
            footerDragRateTemp = 1.0
        }
        this.footerMaxDragRate = footerDragRateTemp
        return this
    }

    //    public func setReboundDuration(duration: Duration): SmartRefreshForDeliverySampleModel {
    //        this.refreshDuration = duration
    //        return this
    //    }

    public func setEnableRefresh(enableRefresh: Bool): SmartRefreshForDeliverySampleModel {
        this.enableRefresh = enableRefresh
        return this
    }

    public func getEnableRefresh(): Bool {
        return this.enableRefresh
    }

    public func setEnableLoadMore(enableLoadMore: Bool): SmartRefreshForDeliverySampleModel {
        this.enableLoadMore = enableLoadMore
        return this
    }

    public func getEnableLoadMore(): Bool {
        return this.enableLoadMore
    }

    public func setSrlHeaderInsetStart(srlHeaderInsetStart: Float64): SmartRefreshForDeliverySampleModel {
        this.srlHeaderInsetStart = srlHeaderInsetStart
        return this
    }

    public func getSrlHeaderInsetStart(): Float64 {
        return this.srlHeaderInsetStart
    }

    public func setSrlFooterInsetStart(srlFooterInsetStart: Float64): SmartRefreshForDeliverySampleModel {
        this.srlFooterInsetStart = srlFooterInsetStart
        return this
    }

    public func getSrlFooterInsetStart(): Float64 {
        return this.srlFooterInsetStart
    }

    public func isFinishRefresh(): Bool {
        if (refreshState == RefreshStateEnum.REFRESHING) {
            return true
        } else {
            return false
        }
    }

    public func getState(): RefreshStateEnum {
        return this.refreshState
    }

    public func isFinishLoadMore(): RefreshStateEnum {
        return this.refreshState
    }

    public func getDownYOffset(): Float64 {
        return this.downYOffset
    }

    public func setExpand(expand: Bool): SmartRefreshForDeliverySampleModel {
        this.expand = expand
        return this
    }

    public func setTitleName(titleName: String): SmartRefreshForDeliverySampleModel {
        this.titleName = titleName
        return this
    }

    public func setZHeaderIndex(zHeaderIndex: Int32): SmartRefreshForDeliverySampleModel {
        this.zHeaderIndex = zHeaderIndex
        return this
    }

    public func setZFooterHeight(zFooterIndex: Int32): SmartRefreshForDeliverySampleModel {
        this.zFooterIndex = zFooterIndex
        return this
    }

    public func setZMainIndex(zMainIndex: Int32): SmartRefreshForDeliverySampleModel {
        this.zMainIndex = zMainIndex
        return this
    }

    public func setFooterHeight(footerHeight: Float64): SmartRefreshForDeliverySampleModel {
        this.footerHeight = footerHeight
        return this
    }

    public func setCurrentMouseX(currentMouseX: Float64): SmartRefreshForDeliverySampleModel {
        this.currentMouseX = currentMouseX
        return this
    }

    public func getCurrentMouseX(): Float64 {
        return this.currentMouseX
    }

    public func getBackgroundShadowColor(): Color {
        return this.backgroundShadowColor
    }

    public func setBackgroundShadowColor(backgroundShadowColor: Color): SmartRefreshForDeliverySampleModel {
        this.backgroundShadowColor = backgroundShadowColor
        return this
    }

    public func getHeaderRefreshId(): ?Timer {
        return this.headerRefreshId
    }

    public func setHeaderRefreshId(headerRefreshId: Timer): SmartRefreshForDeliverySampleModel {
        this.headerRefreshId = headerRefreshId
        return this
    }

    public func getBottomRefreshId(): ?Timer {
        return this.bottomRefreshId
    }

    public func setBottomRefreshId(bottomRefreshId: Timer): SmartRefreshForDeliverySampleModel {
        this.bottomRefreshId = bottomRefreshId
        return this
    }

    public func getTimeShowState(): Bool {
        return this.timeShowState
    }

    public func setTimeShowState(timeShowState: Bool): SmartRefreshForDeliverySampleModel {
        this.timeShowState = timeShowState
        return this
    }

    public func getRefreshPosition(): RefreshPositionEnum {
        return this.refreshPosition
    }

    public func setRefreshPosition(refreshPosition: RefreshPositionEnum): SmartRefreshForDeliverySampleModel {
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

    public func getFixedContent(): Bool {
        return this.fixedContent
    }

    public func setFixedContent(fixedContent: Bool): SmartRefreshForDeliverySampleModel {
        this.fixedContent = fixedContent
        return this
    }

    public func getOffset(): Float64 { //下拉偏移量，标准为1
        if (this.headerHeight > this.initHeaderHeight) {
            return this.headerHeight / this.initHeaderHeight
        } else {
            return (this.headerHeight - this.latestYOffset) / this.initHeaderHeight
        }
    }

    public func getLastRefreshTime(): DateTime { //获取上次刷新时间
        return this.lastRefreshTime
    }

    public func setBackgroundColor(color: Color): SmartRefreshForDeliverySampleModel { //设置主题色
        this.backgroundColor = color
        return this
    }

    public func setRefreshHeaderDataCallback(callback: () -> Unit): SmartRefreshForDeliverySampleModel { //设置头部刷新时的回调
        this.refreshHeaderDataCallback = callback
        return this
    }

    public func setRefreshBottomDataCallback(callback: () -> Unit): SmartRefreshForDeliverySampleModel { //设置头部刷新时的回调
        this.refreshBottomDataCallback = callback
        return this
    }

    public func setRefreshHeaderCallback(callback: () -> Unit): SmartRefreshForDeliverySampleModel { //设置头部刷新时的回调
        this.refreshHeaderCallback = callback
        return this
    }

    public func setRefreshBottomCallback(callback: () -> Unit): SmartRefreshForDeliverySampleModel { //设置尾部刷新时的回调
        this.refreshBottomCallback = callback
        return this
    }

    public func getBackgroundColor(): Color {
        return this.backgroundColor
    }

    public func setNoInit(initRefreshing: Bool): SmartRefreshForDeliverySampleModel {
        this.initRefreshing = initRefreshing
        return this
    }

    public func setToRefreshDuration(toRefreshDuration: Duration): SmartRefreshForDeliverySampleModel {
        this.toRefreshDuration = toRefreshDuration
        return this
    }

    public func getToRefreshDuration(): Duration {
        return this.toRefreshDuration
    }

    //    public func setRefreshDuration(refreshDuration: Duration): SmartRefreshForDeliverySampleModel {
    //        this.refreshDuration = refreshDuration
    //        return this
    //    }

    //    public func getRefreshDuration(): Duration {
    //        return this.refreshDuration
    //    }

    public func setInitFooterHeight(initFooterHeight: Float64): SmartRefreshForDeliverySampleModel {
        this.initFooterHeight = initFooterHeight
        return this
    }

    public func getInitFooterHeight(): Float64 {
        return this.initFooterHeight
    }

    public func setInitHeaderHeight(initHeaderHeight: Float64): SmartRefreshForDeliverySampleModel {
        this.initHeaderHeight = initHeaderHeight
        return this
    }

    public func getInitHeaderHeight(): Float64 {
        return this.initHeaderHeight
    }

    public func setHeaderHeight(headerHeight: Float64): SmartRefreshForDeliverySampleModel {
        this.headerHeight = headerHeight
        return this
    }

    public func getHeaderHeight(): Float64 {
        return this.headerHeight
    }

    /**
     * 用户设置数据获取方法，下拉刷新触发时会调用，数据获取完毕，调用回调方法通知头部组件结束
     *
     * @param headerDataCallback 下拉刷新接口回调
     * @return StoreHouseModel 当前对象
     */
    public func setHeaderDataCallback(headerDataCallback: (() -> Unit) -> Unit): SmartRefreshForDeliverySampleModel {
        this.headerDataCallback = headerDataCallback
        return this
    }
}
