/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights resvered.
 */
package smartrefresh.toprefresh

internal import ohos.base.*
internal import ohos.component.*
internal import ohos.state_manage.*
internal import ohos.display.*
import ohos.state_macro_manage.*
import std.time.*
import std.sync.*
import std.math.{abs, pow}

/**
 * Created on 2024/8/19
 */
@Component
public class SmartRefresh {
    @Link
    var model: SmartRefreshModel
    @BuilderParam
    var header: () -> Unit
    @BuilderParam
    var mainContent: () -> Unit
    @BuilderParam
    var footer: () -> Unit
    private var needScroller: Bool = false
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
    private var scrollAreaChangeHeight: Float64 = 0.0
    private var columnAreaChangeHeight: Float64 = 0.0

    func refreshClose(location: Int64) { //重置Scroller
        needScroller = true
        model.refreshState = 0
    }

    protected open func aboutToAppear() {
        if (model.initRefreshing) { //初始化刷新  头部允许刷新
            scrollerInit()
        }
    }

    func scrollerInit() {
        headerIsVisibleLoadMore = true
        headerHeight = model.initHeaderHeight
        model.headerHeight = headerHeight
        model.refreshState = 2
        model.refreshHeaderCallback() //初始化刷新的回调

        if (model.getRefreshFinishStopDuration() > 0 * Duration.millisecond) { //刷新结束过后停留的时间
            Timer.once(model.refreshDuration) {
                => model.refreshState = 3
            }
        }
        model.refreshTimeOut = Timer.once(
            model.refreshDuration + model.getRefreshFinishStopDuration(),
            {
                =>
                headerHeight = 0.0
                model.headerHeight = 0.0
                headerIsVisibleLoadMore = false
                refreshClose(0)
                model.refreshTimeOut = None
                closeHeaderRefresh() //关闭头部刷新效果
            }
        )
    }

    func build() {
        Column() {
            if (model.headerIsRefresh) {
                if (this.model.fixedContent && !this.model.flyRefreshHeaderIsShow) {
                    Flex() {
                        header()
                    }.height(headerHeight).zIndex(model.zHeaderIndex).backgroundColor(model.getBackgroundShadowColor()).
                        visibility(
                        if (headerIsVisibleLoadMore && model.enableRefresh) {
                        Visibility.Visible
                    } else {
                        Visibility.None
                    })
                }
                Scroll(model.scroller) {
                    Column() {
                        mainContent()
                    }.onAreaChange({old, new => scrollAreaChangeHeight = new.height})
                }.height(scrollHeightPercentage).align(Alignment.Top).enabled(scrollerIsEnableRollWhenRefreshing).
                    onScrollEdge(
                    {
                    edge => match (edge) {
                        case Edge.Top =>
                            model.refreshHeaderCallbackState = true
                            model.refreshBottomCallbackState = false
                            model.scrollLocation = 0
                        case Edge.Bottom =>
                            model.refreshHeaderCallbackState = false
                            model.refreshBottomCallbackState = true
                            model.firstArriveBottomEdgeOffsetY = model.scroller.currentOffset().yOffset
                            model.scrollLocation = 2
                        case _ => this.model.refreshHeaderCallbackState = true
                    }
                }).onScroll(
                    {
                    offset => if (!model.disableContentWhenRefresh && (model.refreshState == 2 || model.refreshState == 3)) {
                    //do nothing->设置下拉刷新过程中不可以拖动
                    } else {
                        if (model.fixedContent != model.oldFixedContent) { //内容固定
                            needScroller = true
                            model.oldFixedContent = model.fixedContent
                        }
                        model.latestYOffset = model.scroller.currentOffset().yOffset
                        scrollerEventFunction()
                    }
                }).onTouch({
                    event => contentEnableScroll(event)
                })
                if (model.footerIsRefresh) {
                    Flex(FlexParams(alignItems: ItemAlign.Center, justifyContent: FlexAlign.Center)) {
                        footer()
                    }.opacity(1).height(footerHeightPercentage).backgroundColor(model.getBackgroundShadowColor()).
                        visibility(
                        if (footerIsVisibleLoadMore && model.enableLoadMore) {
                        Visibility.Visible
                    } else {
                        Visibility.None
                    })
                }
            }
        }.height(100.percent).onAreaChange({old, new => columnAreaChangeHeight = new.height})
    }



      //刷新过程中是否可以滚动列表
    func scrollerIsEnableRollWhenRefreshingFunction() {
        if (model.refreshState == 2 || model.refreshState == 3) {
            if (model.scrollLocation == 0) {
                if (!model.disableContentWhenRefresh) {
                    scrollerIsEnableRollWhenRefreshing = false
                } else {
                    scrollerIsEnableRollWhenRefreshing = true
                }
            }
            if (model.scrollLocation == 2) {
                if (!model.disableContentWhenLoading) {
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
        if (model.scrollLocation == 0 && needScroller) {
            needScroller = false
            model.scrollerEndYOffset = 0.0
            model.scrollerEndState = true
            headerHeight = model.initHeaderHeight
            model.headerHeight = model.initHeaderHeight
        } else if (model.scrollLocation == 2 && this.needScroller) {
            needScroller = false
            model.scrollerEndYOffset = model.firstArriveBottomEdgeOffsetY
            model.scrollerEndState = true
            if (model.enableScrollContentWhenLoaded) { //是否在加载完成之后滚动内容显示新数据
                model.scroller.scrollEdge(Edge.Bottom)
            } else {
                if (model.refreshState == 1
                    || model.refreshState == 2
                    || model.refreshState == 3) {
                    model.scroller.scrollEdge(Edge.Bottom)
                } else {
                    model.scroller.scrollTo(xOffset: 0.px, yOffset: model.firstArriveBottomEdgeOffsetY.px)
                }
            }
        }
    }

    func contentEnableScroll(event: TouchEvent) {
        //判断头部刷新时是否可以滚动
        //只能头部控制刷新时，不可以操作。底部加载时，设置列表不可以操作需要刷新页面设置scrollable，则内容会回到顶部。
        if (model.refreshState == 2 || model.refreshState == 3) {
            if (model.scrollLocation == 0 && model.disableContentWhenRefresh) {
                touchEventFunction(event)
            } else {
                scrollerIsEnableRollWhenRefreshingFunction()
            }
            if (model.scrollLocation == 2 && model.disableContentWhenLoading) {
                touchEventFunction(event)
            } else {
                scrollerIsEnableRollWhenRefreshingFunction()
            }
        } else {
            touchEventFunction(event)
        }
    }

    // touch事件
    func touchEventFunction(event: TouchEvent) {
        match (event.eventType) {
            case TouchType.Down => // 手指按下
                headerHeight = 0.0
                model.headerHeight = 0.0
                model.initScrollerYOffset = model.scroller.currentOffset().yOffset
                // 记录按下的y坐标
                model.downY = event.touches[0].y
            case TouchType.Move => // 手指移动
                model.currentMouseX = event.touches[0].screenX
                model.downYOffset = event.touches[0].y - model.downY
                //记录拖拽方向
                model.dragDirection = if (model.downYOffset > 0.0) {
                    true
                } else {
                    false
                }
                //到达底部，而向下拖动，则记录到达底部的标识
                if (model.scrollLocation == 2 && model.dragDirection) {
                    model.scrollLocation = 1
                }
                // 下拉方向判断头部刷新
                if (model.dragDirection) {
                    if (model.downYOffset > model.initScrollerYOffset) {
                        headerIsVisibleLoadMore = true
                        footerIsVisibleLoadMore = false
                    }
                    //下拉头部刷新样式回调
                    if (model.refreshHeaderCallbackState && model.headerRefreshId.isNone()) {
                        model.refreshHeaderCallbackState = false
                        model.refreshHeaderCallback()
                    }
                    dragDownDirection_Move(event)
                    return
                } else { // 尾部刷新
                    //scroll的高度小于整个屏幕的高度
                    if (columnAreaChangeHeight > scrollAreaChangeHeight) {
                        headerIsVisibleLoadMore = false
                        footerIsVisibleLoadMore = true
                        if (model.refreshBottomCallbackState && model.bottomRefreshId.isNone()) {
                            model.refreshBottomCallbackState = false
                            model.refreshBottomCallback()
                        }
                        dragUpDirection_Move(event)
                    } else { //scroll的高度大于、等于整个屏幕的高度
                        if (model.firstArriveBottomEdgeOffsetY == 0.0 || model.scrollLocation != 2) { //第一次进入，高度为默认高度0
                            headerIsVisibleLoadMore = false
                            footerIsVisibleLoadMore = false
                        } else {
                            //从点击到此刻共滑动的偏移量 大于 scroll(从点击到底部的偏移量)
                            if (abs(model.downYOffset) > (model.firstArriveBottomEdgeOffsetY - model.initScrollerYOffset)) {
                                headerIsVisibleLoadMore = false
                                footerIsVisibleLoadMore = true
                            }
                        }
                        if (model.scrollLocation == 2) {
                            footerIsVisibleLoadMore = true
                            if (model.refreshBottomCallbackState && model.bottomRefreshId.isNone()) {
                                model.refreshBottomCallbackState = false
                                model.refreshBottomCallback()
                            }
                            this.dragUpDirection_Move(event)
                        }
                    }
                }
            case TouchType.Up => // 手指抬起
                if (model.dragDirection && headerIsVisibleLoadMore) {
                dragDownDirection_UP(model.downYOffset)
            } else if (!model.dragDirection && footerIsVisibleLoadMore) {
                dragUpDirection_UP(abs(model.downYOffset))
            }
            case TouchType.Cancel => return
            case TouchType.Unknown => return
        }
    }

    func dragDownDirection_Move(event: TouchEvent) {
        if (model.refreshState == 0) {
            model.refreshState = 1
        }
        else if (model.refreshState == 1) {
            let dragOffsetY = abs(event.touches[0].y - model.downY) + Float64(model.srlHeaderInsetStart)
            if (headerHeight <= model.initHeaderHeight) {
              headerHeight = dragOffsetY
              model.headerHeight = dragOffsetY
            }
            if (dragOffsetY > model.initHeaderHeight) { //下拉超过默认值
              //下拉超出初始范围
              headerHeight = model.initHeaderHeight + pow(dragOffsetY - model.initHeaderHeight, model.dragRate)
              model.headerHeight = headerHeight
            }
            model.refreshState = 1
        }
         else if (model.refreshState == 2) {
            if ((event.touches[0].y - model.downY) > 0.0) { //刷新状态下拉
              headerHeight = Float64(model.initHeaderHeight) + pow(event.touches[0].y - model.downY, model.dragRate)
              model.headerHeight = headerHeight
            }
        }
    }

    func dragDownDirection_UP(downYOffsetParam: Float64) {
        if (model.refreshState != 0) {
            if (model.refreshState == 1) {
                if (headerHeight < (model.initHeaderHeight * Float64(model.headerTriggerRate))) { //未下滑到指定位置则不刷新(头部高度小于默认高度)
                    headerIsVisibleLoadMore = false //小于头部固定高度时，则隐藏头部
                    closeHeaderRefresh() //关闭头部刷新效果
                    refreshClose(0)
                } else {
                    headerHeight = model.initHeaderHeight //重置头部高度
                    model.headerHeight = model.initHeaderHeight
                    needScroller = true
                    model.refreshState = 2 //更改为刷新态
                    if (model.refreshTimeOut == Option<Timer>.None) {
                        if (model.getRefreshFinishStopDuration() > 0 * Duration.millisecond) { //刷新结束过后停留的时间
                            Timer.once(model.refreshDuration) {
                                => model.refreshState = 3
                            }
                        }
                        model.refreshTimeOut = Timer.once(model.refreshDuration + model.getRefreshFinishStopDuration()) {
                            =>
                            model.refreshTimeOut = Option<Timer>.None
                            headerIsVisibleLoadMore = false
                            refreshClose(0)
                            model.lastRefreshTime = DateTime.now()
                            closeHeaderRefresh() //关闭头部刷新效果
                            model.refreshHeaderDataCallback()
                        }
                    }
                }
            } else if (model.refreshState == 2) {
                headerHeight = model.initHeaderHeight //重置头部高度
                model.headerHeight = model.initHeaderHeight
            }
        }
    }

    func dragUpDirection_Move(event: TouchEvent) {
        let dragOffsetY = abs(event.touches[0].y - model.downY) + Float64(model.srlFooterInsetStart)
        if (footerHeight < model.initFooterHeight && model.refreshState != 2) {
            footerHeight = dragOffsetY
            scrollHeight = columnAreaChangeHeight - footerHeight
            footerHeightPercentage = (footerHeight / columnAreaChangeHeight * 100.0).percent
            scrollHeightPercentage = (scrollHeight / columnAreaChangeHeight * 100.0).percent
            model.footerHeight = footerHeight
        } else {
            if (model.refreshState != 2
                && (model.downY - event.touches[0].y) > 0.0 && dragOffsetY > model.initFooterHeight) { //非刷新状态上拉
                footerHeight = model.initFooterHeight + (pow(dragOffsetY - model.initFooterHeight, model.dragRate))
                model.footerHeight = footerHeight
                scrollHeight = columnAreaChangeHeight - footerHeight
                footerHeightPercentage = (footerHeight / columnAreaChangeHeight * 100.0).percent
                scrollHeightPercentage = (scrollHeight / columnAreaChangeHeight * 100.0).percent
                model.refreshState = 1
            }
            if (model.refreshState == 2 && dragOffsetY > 0.0) { //刷新状态下拉
                footerHeight = model.initFooterHeight + (pow(dragOffsetY, model.dragRate))
                model.footerHeight = footerHeight
            }
        }
    }

    func dragUpDirection_UP(downYOffsetParam: Float64) {
        if (model.refreshState != 0) {
            if (model.refreshState == 1) {
                if (downYOffsetParam <= (model.initFooterHeight * Float64(model.footerTriggerRate))) { //未下滑到指定位置则不刷新
                    footerIsVisibleLoadMore = false //小于尾部固定高度时，则隐藏尾部
                    refreshClose(0)
                    closeFooterRefresh()
                    footerHeight = 0.0
                    model.footerHeight = footerHeight
                    footerHeightPercentage = 0.percent
                    scrollHeightPercentage = 100.percent
                } else {
                    footerHeight = model.initFooterHeight //重置尾部高度
                    model.footerHeight = footerHeight
                    footerHeightPercentage = (footerHeight / columnAreaChangeHeight * 100.0).percent
                    scrollHeightPercentage = ((columnAreaChangeHeight - footerHeight) / columnAreaChangeHeight * 100.0).percent
                    needScroller = true
                    model.refreshState = 2 //更改为刷新态
                    if (model.refreshTimeOut == Option<Timer>.None) {
                        if (model.getRefreshFinishStopDuration() > 0 * Duration.millisecond) { //刷新结束过后停留的时间
                            Timer.once(model.refreshDuration) {
                                => model.refreshState = 3
                            }
                        }
                        model.refreshTimeOut = Timer.once(model.refreshDuration + model.getRefreshFinishStopDuration()) {
                            =>
                            footerIsVisibleLoadMore = false
                            refreshClose(0)
                            model.refreshTimeOut = Option<Timer>.None
                            model.lastRefreshTime = DateTime.now()
                            closeFooterRefresh()
                            model.refreshBottomDataCallback()
                        }
                    }
                }
            } else if (model.refreshState == 2) {
                footerHeight = model.initFooterHeight //重置尾部高度
                model.footerHeight = footerHeight
            }
        }
    }

    //滚动结束，关闭刷新
    func closeHeaderRefresh() {
        headerHeight = 0.0
        model.headerHeight = 0.0
        model.refreshHeaderCallbackState = true
        model.refreshBottomCallbackState = false
        scrollerIsEnableRollWhenRefreshing = true //结束刷新，设置scroll可以滚动
        if(model.refreshTimeOut.isSome()) {
            model.refreshTimeOut.getOrThrow().cancel()
            model.refreshTimeOut = Option<Timer>.None
        }
        if(model.headerRefreshId.isSome()) {
            model.headerRefreshId.getOrThrow().cancel()
            model.headerRefreshId = Option<Timer>.None
        }
    }

    func closeFooterRefresh() {
        footerHeight = 0.0
        model.footerHeight = footerHeight
        footerHeightPercentage = 0.percent
        scrollHeightPercentage = 100.percent
        model.refreshHeaderCallbackState = false
        model.refreshBottomCallbackState = true
        scrollerIsEnableRollWhenRefreshing = true
        if(model.refreshTimeOut != Option<Timer>.None) {
            model.refreshTimeOut.getOrThrow().cancel()
        }
        if(model.bottomRefreshId.isSome()) {
            model.bottomRefreshId.getOrThrow().cancel()
        }
    }

}

@Observed
public class SmartRefreshModel {
    let scroller: Scroller = Scroller()
    @Publish var headerHeight: Float64 = 10.0 //实际头部高度
    @Publish var initHeaderHeight: Float64 = 200.0 //标准头部高度

    @Publish var downY: Float64 = 0.0
    @Publish var currentMouseX: Float64 = 0.0 //获取下拉中鼠标的X轴坐标
    @Publish var scrollLocation: Int64 = 0 //HEAD = 0 MIDDER = 1 FOOT = 2,
    @Publish var refreshDuration: Duration = 5000 * Duration.millisecond //刷新态持续时间
    @Publish var toRefreshDuration: Duration = 100 * Duration.millisecond
    @Publish var refreshTimeOut: ?Timer = Option<Timer>.None
    @Publish var initRefreshing: Bool = true
    @Publish var latestYOffset: Float64 = 0.0
    @Publish var refreshState: Int64 = 0 //刷新状态 | 0 NONE | 1 TOREFRESH | 2 REFRESHING | 3 REFRESHFINISH
    @Publish var zHeaderIndex: Int32 = 2 //首部zIndex
    @Publish var zMainIndex: Int32 = 2;
    @Publish var zFooterIndex: Int32 = 2;
    @Publish  var backgroundColor: Color = Color.GRAY //主题色
    var accentColor: Color = Color.WHITE //内容颜色
    @Publish var lastRefreshTime: DateTime = DateTime.now() //上次刷新时间
    var refreshHeaderDataCallback: () -> Unit = {
        =>
    }; //刷新头部数据回调
    var refreshBottomDataCallback: () -> Unit = {
        =>
    }; //刷新头部数据回调
    var refreshHeaderCallback: () -> Unit = {
        =>
    } //刷新时的回调
    @Publish var refreshHeaderCallbackState: Bool = true
    var refreshBottomCallback: () -> Unit = {
        =>
    } //刷新时的回调
    @Publish var refreshBottomCallbackState: Bool = false
    @Publish var disableContentWhenRefresh: Bool = false //下拉过程是否支持列表滚动
    @Publish var disableContentWhenLoading: Bool = false //上拉过程是否支持列表滚动
    @Publish var enableLoadMoreWhenContentNotFull: Bool = false //在内容不满一页的时候，是否可以上拉加载更多
    @Publish var headerTriggerRate: Int32 = 1
    @Publish var refreshFinishStopDuration: Duration = 1000 * Duration.millisecond
    @Publish var enableScrollContentWhenLoaded: Bool = true //是否在加载完成之后滚动内容显示新数据

    //waveSwipe
    @Publish var downYOffset: Float64 = 0.0
    @Publish var fixedContent: Bool = true
    @Publish var oldFixedContent: Bool = true
    @Publish var waterDropYTopCoordinate = 0
    @Publish var waterDropYMiddleCoordinate = 400
    @Publish var waterDropYBottomCoordinate = 600

    //classics
    @Publish var classicsSpinnerStyle: Int64 = 2 //ClassicsSpinnerStyleEnum.FIXEDBEHIND
    @Publish var drawableSize: Int32 = 100
    @Publish var drawableArrow: Bool = true
    @Publish var drawableArrowSize: Int32 = 100
    @Publish var drawableProgress: Bool = true
    @Publish var drawableProgressSize: Int64 = 50
    @Publish var drawableMarginRight: Float64 = 130.0
    @Publish var timeShowState: Bool = true
    @Publish var headerRefreshId: ?Timer = Option<Timer>.None
    @Publish var bottomRefreshId: ?Timer = Option<Timer>.None
    @Publish var backgroundShadowColor: Color = Color.GRAY
    @Publish var refreshHeaderPullDown: String = "下拉刷新"
    @Publish var refreshHeaderRelease: String = "释放刷新"
    @Publish var refreshHeaderRefreshing: String = "正在刷新"
    @Publish var refreshHeaderRefreshFinish: String = "完成刷新"
    @Publish var refreshHeaderFailed: String = "刷新失败"
    @Publish var textSizeTitle: Length = 30.lpx //标题文字大小
    @Publish var textSizeTime: Length = 22.lpx //设置时间文字大小
    @Publish var textTimeMarginTop: Float64 = 10.0 //设置上边距

    //storeHouse
    @Publish var textColor: UInt32 = 0xE4080A

    //materialRefresh
    var progressBackgroundColorSchemeResource: Array<Color> = [Color(0x0856E6), Color(0xE4080A),Color(0x7DDA58)]

    //bottom
    @Publish var footerHeight: Float64 = 210.0 //实际头部高度
    @Publish var initFooterHeight: Float64 = 210.0
    @Publish var firstArriveBottomEdgeOffsetY: Float64 = 0.0
    @Publish var dragArriveBottomEdgeState: Bool = true
    @Publish var dragDirection: Bool = true //true：下拉  false上拉
    @Publish var initScrollerYOffset: Float64 = 0.0
    @Publish var tempTitleHeight: Float64 = 200.0
    @Publish var tempDownY: Float64 = -1.0
    @Publish var titleName: String = ''
    @Publish var expand: Bool = false
    @Publish var flyRefreshHeaderIsShow: Bool = false
    @Publish var scrollerEndYOffset: Float64 = 0.0 //和scrollerEndState结合使用
    @Publish var scrollerEndState: Bool = false //和scrollerEndYOffset结合使用
    @Publish var srlHeaderInsetStart: Int32 = 0 //Header的起始偏移量
    @Publish var srlFooterInsetStart: Int32 = 0 //Footer的起始偏移量
    @Publish var enableRefresh: Bool = true; //是否开启下拉刷新功能（默认true）
    @Publish var enableLoadMore: Bool = true; //是否开启上拉加载功能（默认true）
    @Publish var dragRate: Float64 = 0.8 //显示拖动高度/真实拖动高度（默认0.5，阻尼效果）
    @Publish var headerMaxDragRate: Float64 = 0.8 //阻尼效果（默认0.8，要求<=1）
    @Publish var footerMaxDragRate: Float64 = 0.8 //Footer阻尼效果（默认0.8，要求<=1）

    //bottomClassics
    @Publish var classicsBottomSpinnerStyle: Int64 = 0 //ClassicsSpinnerStyleEnum.FIXEDBEHIND
    @Publish var classicsBottomDrawableArrow: Bool = true
    @Publish var classicsBottomDrawableSize: Int32 = 100
    @Publish var classicsBottomDrawableArrowSize: Int32 = 100
    @Publish var classicsBottomDrawableMarginRight: Int32 = 130
    @Publish var classicsBottomRefreshPullDown: String = "上拉刷新"
    @Publish var classicsBottomRefreshRelease: String = "释放刷新"
    @Publish var classicsBottomRefreshRefreshing: String = "正在刷新"
    @Publish var classicsBottomRefreshFailed: String = "刷新失败"
    @Publish var classicsBottomTextSizeTitle: Int32 = 30 //标题文字大小
    @Publish var classicsBottomTextSizeTime: Int32 = 22 //设置时间文字大小
    @Publish var classicsBottomAccentColor: Color = Color.WHITE
    @Publish var footerTriggerRate: Int32 = 1

    @Publish var refreshPosition: Int64 = 0 // TOP = 0, BOTTOM = 1, TOPANDBOTTOM = 2
    @Publish var headerIsRefresh: Bool = true
    @Publish var footerIsRefresh: Bool = true

    func setEnableScrollContentWhenLoaded(enableScrollContentWhenLoaded: Bool): SmartRefreshModel {
        this.enableScrollContentWhenLoaded = enableScrollContentWhenLoaded
        return this
    }

    func setRefreshFinishStopDuration(refreshFinishStopDuration: Duration): SmartRefreshModel {
        this.refreshFinishStopDuration = refreshFinishStopDuration
        return this
    }

    public func getRefreshFinishStopDuration(): Duration {
        return refreshFinishStopDuration
    }

    func setHeaderTriggerRate(headerTriggerRate: Int32): SmartRefreshModel {
        this.headerTriggerRate = headerTriggerRate
        return this
    }

    func setFooterTriggerRate(footerTriggerRate: Int32): SmartRefreshModel {
        this.footerTriggerRate = footerTriggerRate
        return this
    }

    func setClassicsBottomAccentColor(classicsBottomAccentColor: Color): SmartRefreshModel {
        this.classicsBottomAccentColor = classicsBottomAccentColor
        return this
    }

    func getClassicsBottomAccentColor(): Color {
        return classicsBottomAccentColor
    }

    func setClassicsBottomSpinnerStyle(classicsBottomSpinnerStyle: Int64): SmartRefreshModel {
        this.classicsBottomSpinnerStyle = classicsBottomSpinnerStyle
        return this
    }

    public func setClassicsBottomDrawableArrow(classicsBottomDrawableArrow: Bool): SmartRefreshModel {
        this.classicsBottomDrawableArrow = classicsBottomDrawableArrow
        return this
    }

    public func getClassicsBottomDrawableArrow(): Bool {
        return classicsBottomDrawableArrow
    }

    public func setClassicsBottomDrawableSize(classicsBottomDrawableSize: Int32): SmartRefreshModel {
        this.classicsBottomDrawableSize = classicsBottomDrawableSize
        return this
    }

    public func setClassicsBottomDrawableArrowSize(classicsBottomDrawableArrowSize: Int32): SmartRefreshModel {
        this.classicsBottomDrawableArrowSize = classicsBottomDrawableArrowSize
        return this
    }

    public func setClassicsBottomDrawableMarginRight(classicsBottomDrawableMarginRight: Int32): SmartRefreshModel {
        this.classicsBottomDrawableMarginRight = classicsBottomDrawableMarginRight
        return this
    }

    public func setRefreshFooterPullDown(classicsBottomRefreshPullDown: String): SmartRefreshModel {
        this.classicsBottomRefreshPullDown = classicsBottomRefreshPullDown
        return this
    }

    public func setRefreshFooterRelease(classicsBottomRefreshRelease: String): SmartRefreshModel {
        this.classicsBottomRefreshRelease = classicsBottomRefreshRelease
        return this
    }

    public func setRefreshFooterRefreshing(classicsBottomRefreshRefreshing: String): SmartRefreshModel {
        this.classicsBottomRefreshRefreshing = classicsBottomRefreshRefreshing
        return this
    }

    public func setFefreshFooterFailed(classicsBottomRefreshFailed: String): SmartRefreshModel {
        this.classicsBottomRefreshFailed = classicsBottomRefreshFailed
        return this
    }

    public func setFooterTextSizeTitle(classicsBottomTextSizeTitle: Int32): SmartRefreshModel {
        this.classicsBottomTextSizeTitle = classicsBottomTextSizeTitle
        return this
    }

    public func setFooterTextSizeTime(classicsBottomTextSizeTime: Int32): SmartRefreshModel {
        this.classicsBottomTextSizeTime = classicsBottomTextSizeTime
        return this
    }

    public func setEnableLoadMoreWhenContentNotFull(enableLoadMoreWhenContentNotFull: Bool): SmartRefreshModel {
        this.enableLoadMoreWhenContentNotFull = enableLoadMoreWhenContentNotFull
        return this
    }

    public func getEnableLoadMoreWhenContentNotFull(): Bool {
        return enableLoadMoreWhenContentNotFull
    }

    public func setDisableContentWhenRefresh(disableContentWhenRefresh: Bool): SmartRefreshModel {
        this.disableContentWhenRefresh = disableContentWhenRefresh
        return this
    }

    public func getDisableContentWhenRefresh(): Bool {
        return disableContentWhenRefresh
    }

    public func setDisableContentWhenLoading(disableContentWhenLoading: Bool): SmartRefreshModel {
        this.disableContentWhenLoading = disableContentWhenLoading
        return this
    }

    public func getDisableContentWhenLoading(): Bool {
        return disableContentWhenLoading
    }

    public func setDrawableArrowSize(drawableArrowSize: Int32): SmartRefreshModel {
        if (this.drawableSize < this.drawableArrowSize) {
            this.drawableArrowSize = this.drawableSize
        } else {
            this.drawableArrowSize = drawableArrowSize
        }
        return this
    }

    public func setDrawableSize(drawableSize: Int32): SmartRefreshModel {
        this.drawableSize = drawableSize
        return this
    }

    public func setDrawableArrow(drawableArrow: Bool): SmartRefreshModel {
        this.drawableArrow = drawableArrow
        return this
    }

    public func getDrawableArrow(): Bool {
        return drawableArrow
    }

    public func setDrawableProgress(drawableProgress: Bool): SmartRefreshModel {
        this.drawableProgress = drawableProgress
        return this
    }

    public func getDrawableProgress(): Bool {
        return drawableProgress
    }

    public func setDrawableProgressSize(drawableProgressSize: Int64): SmartRefreshModel {
        this.drawableProgressSize = drawableProgressSize
        return this
    }

    func setClassicsSpinnerStyle(classicsSpinnerStyle: Int64): SmartRefreshModel {
        this.classicsSpinnerStyle = classicsSpinnerStyle
        return this
    }

    public func setDrawableMarginRight(drawableMarginRight: Float64): SmartRefreshModel {
        this.drawableMarginRight = drawableMarginRight
        return this
    }
    public func getDrawableMarginRight(): Float64 {
        return drawableMarginRight
    }

    public func setAccentColor(accentColor: Color): SmartRefreshModel {
        this.accentColor = accentColor
        return this
    }

    public func getAccentColor(): Color {
        return accentColor
    }

    public func setProgressBackgroundColorSchemeResource(resource: Array<Color>): SmartRefreshModel {
        progressBackgroundColorSchemeResource = resource
        return this
    }

    public func setTextColor(textColor: UInt32): SmartRefreshModel {
        this.textColor = textColor
        return this
    }

    public func setTextTimeMarginTop(textTimeMarginTop: Float64): SmartRefreshModel {
        this.textTimeMarginTop = textTimeMarginTop
        return this
    }
    public func setTextSizeTitle(textSizeTitle: Length): SmartRefreshModel {
        this.textSizeTitle = textSizeTitle
        return this
    }

    public func setTextSizeTime(textSizeTime: Length): SmartRefreshModel {
        this.textSizeTime = textSizeTime
        return this
    }

    public func setRefreshHeaderRelease(refreshHeaderRelease: String): SmartRefreshModel {
        this.refreshHeaderRelease = refreshHeaderRelease
        return this
    }

    public func setRefreshHeaderPullDown(refreshHeaderPullDown: String): SmartRefreshModel {
        this.refreshHeaderPullDown = refreshHeaderPullDown
        return this
    }

    public func setRefreshHeaderRefreshing(refreshHeaderRefreshing: String): SmartRefreshModel {
        this.refreshHeaderRefreshing = refreshHeaderRefreshing
        return this
    }

    public func setRefreshHeaderRefreshFinish(refreshHeaderRefreshFinish: String): SmartRefreshModel {
        this.refreshHeaderRefreshFinish = refreshHeaderRefreshFinish
        return this
    }

    public func setRefreshHeaderFailed(refreshHeaderFailed: String): SmartRefreshModel {
        this.refreshHeaderFailed = refreshHeaderFailed
        return this
    }

    public func setDragRate(dragRate: Float64): SmartRefreshModel {
        if (this.headerMaxDragRate <= dragRate) {
            this.dragRate = this.headerMaxDragRate
        }
        this.dragRate = dragRate
        return this
    }

    public func setHeaderMaxDragRate(headerDragRate: Float64): SmartRefreshModel {
        if (1.0 <= headerDragRate) {
            this.headerMaxDragRate
        }
        this.headerMaxDragRate = headerDragRate
        return this
    }

    public func setFooterMaxDragRate(footerDragRate: Float64): SmartRefreshModel {
        if (1.0 <= footerDragRate) {
            this.footerMaxDragRate = 1.0
        }
        this.footerMaxDragRate = footerDragRate
        return this
    }

    public func setReboundDuration(duration: Duration): SmartRefreshModel {
        this.refreshDuration = duration
        return this
    }

    public func setEnableRefresh(enableRefresh: Bool): SmartRefreshModel {
        this.enableRefresh = enableRefresh
        return this
    }

    public func getEnableRefresh(): Bool {
        return enableRefresh
    }

    public func setEnableLoadMore(enableLoadMore: Bool): SmartRefreshModel {
        this.enableLoadMore = enableLoadMore
        return this
    }

    public func getEnableLoadMore(): Bool {
        return enableLoadMore
    }

    public func setSrlHeaderInsetStart(srlHeaderInsetStart: Int32): SmartRefreshModel {
        this.srlHeaderInsetStart = srlHeaderInsetStart
        return this
    }

    public func getSrlHeaderInsetStart(): Int32 {
        return srlHeaderInsetStart
    }

    public func setSrlFooterInsetStart(srlFooterInsetStart: Int32): SmartRefreshModel {
        this.srlFooterInsetStart = srlFooterInsetStart
        return this
    }

    public func getSrlFooterInsetStart(): Int32 {
        return srlFooterInsetStart
    }

    func isFinishRefresh(): Bool {
        return if(refreshState ==1) {
             true
        } else {
            false
        }
    }

    func getState(): Int64 {
        return refreshState
    }

    func isFinishLoadMore(): Int64 {
        return refreshState
    }

    public func getDownYOffset(): Float64 {
        return downYOffset
    }

    public func setExpand(expand: Bool): SmartRefreshModel {
        this.expand = expand
        return this
    }

    public func setTitleName(titleName: String): SmartRefreshModel {
        this.titleName = titleName
        return this
    }

    public func setZHeaderIndex(zHeaderIndex: Int32): SmartRefreshModel {
        this.zHeaderIndex = zHeaderIndex
        return this;
    }

    public func setZFooterHeight(zFooterIndex: Int32): SmartRefreshModel {
        this.zFooterIndex = zFooterIndex
        return this;
    }

    public func setZMainIndex(zMainIndex: Int32): SmartRefreshModel {
        this.zMainIndex = zMainIndex
        return this;
    }

    public func setFooterHeight(footerHeight: Float64): SmartRefreshModel {
        this.footerHeight = footerHeight
        return this;
    }

    public func setCurrentMouseX(currentMouseX: Float64): SmartRefreshModel {
        this.currentMouseX = currentMouseX
        return this;
    }

    public func getCurrentMouseX(): Float64 {
        return currentMouseX;
    }

    func getBackgroundShadowColor(): Color {
        return backgroundShadowColor
    }

    public func setBackgroundShadowColor(backgroundShadowColor: Color): SmartRefreshModel {
        this.backgroundShadowColor = backgroundShadowColor
        return this
    }

    public func getTimeShowState(): Bool {
        return timeShowState
    }

    public func setTimeShowState(timeShowState: Bool): SmartRefreshModel {
        this.timeShowState = timeShowState
        return this
    }

    func getRefreshPosition(): Int64 {
        return refreshPosition
    }

    func setRefreshPosition(refreshPosition: Int64): SmartRefreshModel {
        this.refreshPosition = refreshPosition
        if (refreshPosition == 0) {
            headerIsRefresh = true
            footerIsRefresh = false
        } else if (refreshPosition == 1) {
            headerIsRefresh = false
            footerIsRefresh = true
        } else {
            headerIsRefresh = true
            footerIsRefresh = true
        }
        return this
    }

    public func getFixedContent(): Bool {
        return fixedContent
    }

    public func setFixedContent(fixedContent: Bool): SmartRefreshModel {
        this.fixedContent = fixedContent
        return this
    }

    public func getOffset(): Float64 { //下拉偏移量，标准为1
        if (headerHeight > initHeaderHeight) {
            return Float64(headerHeight / initHeaderHeight)
        } else {
            return (Float64(headerHeight) - latestYOffset) / Float64(initHeaderHeight)
        }
    }

    public func getLastRefreshTime(): DateTime { //获取上次刷新时间
        return lastRefreshTime
    }

    public func setBackgroundColor(color: Color): SmartRefreshModel { //设置主题色
        this.backgroundColor = color
        return this
    }

    public func setRefreshHeaderDataCallback(callback: () -> Unit): SmartRefreshModel { //设置头部刷新时的回调
        this.refreshHeaderDataCallback = callback
        return this
    }

    public func setRefreshBottomDataCallback(callback: () -> Unit): SmartRefreshModel { //设置头部刷新时的回调
        this.refreshBottomDataCallback = callback
        return this
    }

    public func setRefreshHeaderCallback(callback: () -> Unit): SmartRefreshModel { //设置头部刷新时的回调
        this.refreshHeaderCallback = callback
        return this
    }

    public func setRefreshBottomCallback(callback: () -> Unit): SmartRefreshModel { //设置尾部刷新时的回调
        this.refreshBottomCallback = callback
        return this
    }

    func getBackgroundColor(): Color {
        return backgroundColor
    }

    public func setNoInit(initRefreshing: Bool): SmartRefreshModel {
        this.initRefreshing = initRefreshing
        return this
    }

    public func setToRefreshDuration(toRefreshDuration: Duration): SmartRefreshModel {
        this.toRefreshDuration = toRefreshDuration
        return this
    }

    public func getToRefreshDuration(): Duration {
        return toRefreshDuration
    }

    public func setRefreshDuration(refreshDuration: Duration): SmartRefreshModel {
        this.refreshDuration = refreshDuration
        return this
    }

    public func getRefreshDuration(): Duration {
        return refreshDuration
    }

    public func setInitFooterHeight(initFooterHeight: Float64): SmartRefreshModel {
        this.initFooterHeight = initFooterHeight
        return this
    }

    public func getInitFooterHeight(): Float64 {
        return initFooterHeight
    }

    public func setInitHeaderHeight(initHeaderHeight: Float64): SmartRefreshModel {
        this.initHeaderHeight = initHeaderHeight
        return this
    }

    public func getInitHeaderHeight(): Float64 {
        return initHeaderHeight
    }

    public func setHeaderHeight(headerHeight: Float64): SmartRefreshModel {
        this.headerHeight = headerHeight
        return this
    }

    public func getHeaderHeight(): Float64 {
        return headerHeight
    }
}
