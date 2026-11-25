package smartrefresh.toprefresh

internal import ohos.base.*
internal import ohos.component.*
internal import ohos.state_manage.*
internal import ohos.display.*
import ohos.state_macro_manage.*
import std.time.*
import std.sync.*
import std.math.{abs, pow}
import std.unicode.*
import smartrefresh.utils.*
import ohos.concurrency.launch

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

    protected override func aboutToAppear() {
        // 设置头部刷新开始时调用的方法
        model.setRefreshHeaderStart({
            => startHeaderRefresh()
        })
        // 设置尾部刷新开始时调用的方法
        model.setRefreshBottomStart({
            => startFooterRefresh()
        })
        // 设置头部刷新完成时清理的方法
        model.setRefreshHeaderComplete({
            => closeHeaderRefresh()
        })
        // 设置尾部刷新完成时清理的方法
        model.setRefreshBottomComplete({
            => closeFooterRefresh()
        })
        if (model.initRefreshing) { //初始化刷新  头部允许刷新
            scrollerInit()
        }
    }

    protected override func aboutToDisappear() {
        model.refreshTimeOut?.cancel()
        model.refreshTimeOut = Option<Timer>.None
        model.headerRefreshId?.cancel()
        model.headerRefreshId = Option<Timer>.None
        model.bottomRefreshId?.cancel()
        model.bottomRefreshId = Option<Timer>.None
    }

    func scrollerInit() {
        headerIsVisibleLoadMore = true
        headerHeight = model.initHeaderHeight
        model.headerHeight = headerHeight
        model.refreshState = 2
        model.refreshHeaderCallback() //初始化刷新的回调
        model.refreshTimeOut = Timer.once(
            model.refreshDuration + model.getRefreshFinishStopDuration(),
            {
                =>
                    launch {
                        model.refreshState = 3
                    }
            }
        )
    }

    func build() {
        Column() {
            if (model.headerCanRefresh) {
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
                if (model.footerCanRefresh) {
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
            // HOVER_* 等扩展触摸类型不参与刷新手势。
            case _ => ()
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
                }
            } else if (model.refreshState == 2) {
                footerHeight = model.initFooterHeight //重置尾部高度
                model.footerHeight = footerHeight
            }
        }
    }

    // 在放手之后，由子组件触发获取数据的流程， 可以通过外部传递
    func startHeaderRefresh() {
        model.refreshTimeOut = Timer.once(model.refreshDuration + model.getRefreshFinishStopDuration()) {
            =>
            launch {
                model.refreshState = 3
            }
        }
    }

    //滚动结束，关闭刷新
    func closeHeaderRefresh() {
        headerHeight = 0.0
        model.headerHeight = 0.0
        headerIsVisibleLoadMore = false
        model.lastRefreshTime = DateTime.now()
        refreshClose(0)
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
        model.refreshHeaderDataCallback()
    }

    // 在放手之后，由子组件触发获取数据的流程
    func startFooterRefresh() {
        model.refreshTimeOut = Timer.once(model.refreshDuration + model.getRefreshFinishStopDuration()) {
            =>
            launch {
                model.refreshState = 3
            }
        }
    }

    func closeFooterRefresh() {
        footerIsVisibleLoadMore = false
        refreshClose(0)
        model.lastRefreshTime = DateTime.now()
        footerHeight = 0.0
        model.footerHeight = footerHeight
        footerHeightPercentage = 0.percent
        scrollHeightPercentage = 100.percent
        model.refreshHeaderCallbackState = false
        model.refreshBottomCallbackState = true
        scrollerIsEnableRollWhenRefreshing = true
        if(model.refreshTimeOut != Option<Timer>.None) {
            model.refreshTimeOut.getOrThrow().cancel()
            model.refreshTimeOut = Option<Timer>.None
        }
        if(model.bottomRefreshId.isSome()) {
            model.bottomRefreshId.getOrThrow().cancel()
            model.bottomRefreshId = Option<Timer>.None
        }
        model.refreshBottomDataCallback()
    }

}

@Observed
public class SmartRefreshModel {
    let scroller: Scroller = Scroller()
    @Publish public var headerHeight: Float64 = 10.0 //实际头部高度
    @Publish public var initHeaderHeight: Float64 = 200.0 //标准头部高度

    @Publish var downY: Float64 = 0.0
    @Publish var currentMouseX: Float64 = 0.0 //获取下拉中鼠标的X轴坐标
    @Publish var scrollLocation: Int64 = 0 //HEAD = 0 MIDDER = 1 FOOT = 2,
    @Publish public var refreshDuration: Duration = 3000 * Duration.millisecond //刷新态持续时间
    @Publish var toRefreshDuration: Duration = 100 * Duration.millisecond
    @Publish var refreshTimeOut: ?Timer = Option<Timer>.None
    @Publish var initRefreshing: Bool = true
    @Publish var latestYOffset: Float64 = 0.0
    @Publish public var refreshState: Int64 = 0 //刷新状态 | 0 NONE | 1 TOREFRESH | 2 REFRESHING | 3 REFRESHFINISH
    @Publish var zHeaderIndex: Int32 = 2 //首部zIndex
    @Publish var zMainIndex: Int32 = 2
    @Publish var zFooterIndex: Int32 = 2
    @Publish public var backgroundColor: Color = Color.GRAY //主题色
    var accentColor: Color = Color.WHITE //内容颜色
    @Publish public var lastRefreshTime: DateTime = DateTime.now() //上次刷新时间
    var refreshHeaderDataCallback: () -> Unit = {
        =>
    } //刷新头部数据回调
    var refreshBottomDataCallback: () -> Unit = {
        =>
    } //刷新头部数据回调
    var refreshHeaderCallback: () -> Unit = {
        =>
    } //刷新时的回调
    @Publish var refreshHeaderCallbackState: Bool = true
    var refreshBottomCallback: () -> Unit = {
        =>
    } //刷新时的回调

    // 顶部刷新开始子组件调用
    var refreshHeaderStart: () -> Unit = {
        =>
    }
    // 顶部刷新结束后子组件调用
    var refreshHeaderComplete: () -> Unit = {
        =>
    }
    // 尾部刷新开始子组件调用
    var refreshBottomStart: () -> Unit = {
        =>
    }
    // 尾部刷新结束后子组件调用
    var refreshBottomComplete: () -> Unit = {
        =>
    }


    @Publish var refreshBottomCallbackState: Bool = false
    @Publish var disableContentWhenRefresh: Bool = false //下拉过程是否支持列表滚动
    @Publish var disableContentWhenLoading: Bool = false //上拉过程是否支持列表滚动
    @Publish var enableLoadMoreWhenContentNotFull: Bool = false //在内容不满一页的时候，是否可以上拉加载更多
    @Publish var headerTriggerRate: Int32 = 1
    @Publish var refreshFinishStopDuration: Duration = 1000 * Duration.millisecond
    @Publish var enableScrollContentWhenLoaded: Bool = true //是否在加载完成之后滚动内容显示新数据
    @Publish var refreshPosition: Int64 = 0 // TOP = 0, BOTTOM = 1, TOPANDBOTTOM = 2
    @Publish var headerCanRefresh: Bool = true
    @Publish var footerCanRefresh: Bool = true

    //waveSwipe
    @Publish var downYOffset: Float64 = 0.0
    @Publish var fixedContent: Bool = true
    @Publish var oldFixedContent: Bool = true
    @Publish var waterDropYTopCoordinate = 0
    @Publish var waterDropYMiddleCoordinate = 400
    @Publish var waterDropYBottomCoordinate = 600

    //classics
    @Publish var classicsSpinnerStyle: SpinnerStyleEnum = SpinnerStyleEnum.FIXED_BEHIND //ClassicsSpinnerStyleEnum.FIXEDBEHIND
    @Publish var drawableSize: Int32 = 100
    @Publish var drawableArrow: Bool = true
    @Publish public var drawableArrowSize: Int32 = 100
    @Publish var drawableProgress: Bool = true
    @Publish var drawableProgressSize: Int64 = 50
    @Publish var drawableMarginRight: Float64 = 130.0
    @Publish var timeShowState: Bool = true
    @Publish var headerRefreshId: ?Timer = Option<Timer>.None
    @Publish public var bottomRefreshId: ?Timer = Option<Timer>.None
    @Publish var backgroundShadowColor: Color = Color.GRAY
    @Publish var refreshHeaderPullDown: String = "下拉刷新"
    @Publish var refreshHeaderRelease: String = "释放刷新"
    @Publish var refreshHeaderRefreshing: String = "正在刷新"
    @Publish public var refreshHeaderRefreshFinish: String = "完成刷新"
    @Publish var refreshHeaderFailed: String = "刷新失败"
    @Publish var textSizeTitle: Length = 30.lpx //标题文字大小
    @Publish var textSizeTime: Length = 22.lpx //设置时间文字大小
    @Publish public var textTimeMarginTop: Float64 = 10.0 //设置上边距

    //storeHouse
    @Publish var textColor: UInt32 = 0xE4080A

    //materialRefresh
    var progressBackgroundColorSchemeResource: Array<Color> = [Color(0x0856E6), Color(0xE4080A),Color(0x7DDA58)]

    //bottom
    @Publish public var footerHeight: Float64 = 210.0 //实际头部高度
    @Publish public var initFooterHeight: Float64 = 210.0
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
    @Publish var enableRefresh: Bool = true //是否开启下拉刷新功能（默认true）
    @Publish var enableLoadMore: Bool = true //是否开启上拉加载功能（默认true）
    @Publish var dragRate: Float64 = 0.8 //显示拖动高度/真实拖动高度（默认0.5，阻尼效果）
    @Publish var headerMaxDragRate: Float64 = 0.8 //阻尼效果（默认0.8，要求<=1）
    @Publish var footerMaxDragRate: Float64 = 0.8 //Footer阻尼效果（默认0.8，要求<=1）

    //bottomClassics
    @Publish public var classicsBottomSpinnerStyle: Int64 = 0 //ClassicsSpinnerStyleEnum.FIXEDBEHIND
    @Publish var classicsBottomDrawableArrow: Bool = true
    @Publish var classicsBottomDrawableSize: Int32 = 100
    @Publish public var classicsBottomDrawableArrowSize: Int32 = 100
    @Publish public var classicsBottomDrawableMarginRight: Int32 = 130
    @Publish public var classicsBottomRefreshPullDown: String = "上拉刷新"
    @Publish public var classicsBottomRefreshRelease: String = "释放刷新"
    @Publish public var classicsBottomRefreshRefreshing: String = "正在刷新"
    @Publish var classicsBottomRefreshFailed: String = "刷新失败"
    @Publish public var classicsBottomTextSizeTitle: Int32 = 30 //标题文字大小
    @Publish var classicsBottomTextSizeTime: Int32 = 22 //设置时间文字大小
    @Publish var classicsBottomAccentColor: Color = Color.WHITE
    @Publish var footerTriggerRate: Int32 = 1

    /**
     * Sets whether scrolling is possible during loading
     *
     * @param enableScrollContentWhenLoaded whenLoaded Whether to scroll during loading true: Yes false: No
     *
     * @return SmartRefreshModel Current SmartRefreshModel instance object
     */
   public func setEnableScrollContentWhenLoaded(enableScrollContentWhenLoaded: Bool): SmartRefreshModel {
        this.enableScrollContentWhenLoaded = enableScrollContentWhenLoaded
        return this
    }

    /**
     * Set the pause time after refreshing
     *
     * @param refreshFinishStopDuration pause time
     *
     * @return SmartRefreshModel Current SmartRefreshModel instance object
     */
   public func setRefreshFinishStopDuration(refreshFinishStopDuration: Duration): SmartRefreshModel {
        this.refreshFinishStopDuration = refreshFinishStopDuration
        return this
    }

    /**
     * Gets the pause time after the refresh is complete
     *
     * @return Duration pause time
     */
    public func getRefreshFinishStopDuration(): Duration {
        return refreshFinishStopDuration
    }

    /**
     * Sets the trigger rate of the header component
     *
     * @param headerTriggerRate trigger rate
     *
     * @return SmartRefreshModel Current SmartRefreshModel instance object
     */
   public func setHeaderTriggerRate(headerTriggerRate: Int32): SmartRefreshModel {
        this.headerTriggerRate = headerTriggerRate
        return this
    }

    /**
     * Set the trigger rate of the foot component
     *
     * @param footerTriggerRate trigger rate
     *
     * @return SmartRefreshModel Current SmartRefreshModel instance object
     */
   public func setFooterTriggerRate(footerTriggerRate: Int32): SmartRefreshModel {
        this.footerTriggerRate = footerTriggerRate
        return this
    }

    /**
     * Set the accent color of the foot component
     *
     * @param classicsBottomAccentColor accent color
     *
     * @return SmartRefreshModel Current SmartRefreshModel instance object
     */
   public func setClassicsBottomAccentColor(classicsBottomAccentColor: Color): SmartRefreshModel {
        this.classicsBottomAccentColor = classicsBottomAccentColor
        return this
    }

    /**
     * Gets the accent color of the foot component
     *
     * @return Color accent color
     */
    public func getClassicsBottomAccentColor(): Color {
        return classicsBottomAccentColor
    }

    /**
     * Gets the value corresponding to the foot pull style
     *
     * @param classicsBottomSpinnerStyle The value corresponding to the pull style
     *
     * @return SmartRefreshModel Current SmartRefreshModel instance object
     */
   public func setClassicsBottomSpinnerStyle(classicsBottomSpinnerStyle: Int64): SmartRefreshModel {
        this.classicsBottomSpinnerStyle = classicsBottomSpinnerStyle
        return this
    }

    /**
     * Sets whether to draw the arrow for the foot
     *
     * @param classicsBottomDrawableArrow whether to draw the arrow true: Yes; false: no
     *
     * @return SmartRefreshModel Current SmartRefreshModel instance object
     */
   public func setClassicsBottomDrawableArrow(classicsBottomDrawableArrow: Bool): SmartRefreshModel {
        this.classicsBottomDrawableArrow = classicsBottomDrawableArrow
        return this
    }

    /**
     * Gets the arrow for whether to draw the foot
     *
     * @return Bool whether to draw the arrow true: Yes; false: no
     */
    public func getClassicsBottomDrawableArrow(): Bool {
        return classicsBottomDrawableArrow
    }

    /**
     * Sets the size of the foot draw
     *
     * @param classicsBottomDrawableSize drawing size
     *
     * @return SmartRefreshModel Current SmartRefreshModel instance object
     */
   public func setClassicsBottomDrawableSize(classicsBottomDrawableSize: Int32): SmartRefreshModel {
        this.classicsBottomDrawableSize = classicsBottomDrawableSize
        return this
    }

    /**
     * Sets the drawing size of the foot arrow, range [0, 500]
     *
     * @param classicsBottomDrawableArrowSize drawing size
     *
     * @return SmartRefreshModel Current SmartRefreshModel instance object
     */
   public func setClassicsBottomDrawableArrowSize(classicsBottomDrawableArrowSize: Int32): SmartRefreshModel {
        if (classicsBottomDrawableArrowSize >= Int32(500)) {
        	this.classicsBottomDrawableArrowSize = 500
        } else if (classicsBottomDrawableArrowSize < 0) {
        	this.classicsBottomDrawableArrowSize = 0
        } else {
        	this.classicsBottomDrawableArrowSize = classicsBottomDrawableArrowSize
        }

        return this
    }

    /**
     * Set the right inner margin of the foot drawing
     *
     * @param classicsBottomDrawableMarginRight right inner margin
     *
     * @return SmartRefreshModel Current SmartRefreshModel instance object
     */
   public func setClassicsBottomDrawableMarginRight(classicsBottomDrawableMarginRight: Int32): SmartRefreshModel {
        this.classicsBottomDrawableMarginRight = classicsBottomDrawableMarginRight
        return this
    }

    /**
     * Set the prompts in the foot load drag
     *
     * @param classicsBottomRefreshPullDown prompts message
     *
     * @return SmartRefreshModel Current SmartRefreshModel instance object
     */
   public func setRefreshFooterPullDown(classicsBottomRefreshPullDown: String): SmartRefreshModel {
        if (!classicsBottomRefreshPullDown.isEmpty()) {
            this.classicsBottomRefreshPullDown = classicsBottomRefreshPullDown
        } else {
        	this.classicsBottomRefreshPullDown = "上拉刷新"
        }
        return this
    }

    /**
     * Set the prompt for foot release
     *
     * @param classicsBottomRefreshRelease prompts message
     *
     * @return SmartRefreshModel Current SmartRefreshModel instance object
     */
   public func setRefreshFooterRelease(classicsBottomRefreshRelease: String): SmartRefreshModel {
        if (!classicsBottomRefreshRelease.isEmpty()) {
            this.classicsBottomRefreshRelease = classicsBottomRefreshRelease
        } else {
        	this.classicsBottomRefreshRelease = "释放刷新"
        }
        return this
    }

    /**
     * Set the foot loading prompt
     *
     * @param classicsBottomRefreshRefreshing prompts message
     *
     * @return SmartRefreshModel Current SmartRefreshModel instance object
     */
   public func setRefreshFooterRefreshing(classicsBottomRefreshRefreshing: String): SmartRefreshModel {
        if (!classicsBottomRefreshRefreshing.isEmpty()) {
            this.classicsBottomRefreshRefreshing = classicsBottomRefreshRefreshing
        } else {
        	this.classicsBottomRefreshRefreshing = "正在刷新"
        }
        return this
    }

    /**
     * Set a foot loading failure message
     *
     * @param classicsBottomRefreshFailed prompts message
     *
     * @return SmartRefreshModel Current SmartRefreshModel instance object
     */
   public func setFefreshFooterFailed(classicsBottomRefreshFailed: String): SmartRefreshModel {
        if (!classicsBottomRefreshFailed.isEmpty()) {
            this.classicsBottomRefreshFailed = classicsBottomRefreshFailed
        } else {
        	this.classicsBottomRefreshFailed = "刷新失败"
        }
        return this
    }

    /**
     * Sets the text size of the foot title information
     *
     * @param classicsBottomTextSizeTitle text size
     *
     * @return SmartRefreshModel Current SmartRefreshModel instance object
     */
   public func setFooterTextSizeTitle(classicsBottomTextSizeTitle: Int32): SmartRefreshModel {
        this.classicsBottomTextSizeTitle = classicsBottomTextSizeTitle
        return this
    }

    /**
     * Set the text size of the foot time message
     *
     * @param classicsBottomTextSizeTime text size
     *
     * @return SmartRefreshModel Current SmartRefreshModel instance object
     */
   public func setFooterTextSizeTime(classicsBottomTextSizeTime: Int32): SmartRefreshModel {
        this.classicsBottomTextSizeTime = classicsBottomTextSizeTime
        return this
    }

    /**
     * Sets whether more content can be triggered when it is not full
     *
     * @param enableLoadMoreWhenContentNotFull whether more content can be triggered when it is not full
     *                                         true: Yes; false: no
     *
     * @return SmartRefreshModel Current SmartRefreshModel instance object
     */
   public func setEnableLoadMoreWhenContentNotFull(enableLoadMoreWhenContentNotFull: Bool): SmartRefreshModel {
        this.enableLoadMoreWhenContentNotFull = enableLoadMoreWhenContentNotFull
        return this
    }

    /**
     * Gets whether more content can be triggered when it is not full
     *
     * @return Bool whether more content can be triggered when it is not full true: Yes; false: no
     */
    public func getEnableLoadMoreWhenContentNotFull(): Bool {
        return enableLoadMoreWhenContentNotFull
    }

    /**
     * Set whether the content can be modified during refresh
     *
     * @param disableContentWhenLoading whether the content can be modified during refresh true: Yes; false: no
     *
     * @return SmartRefreshModel Current SmartRefreshModel instance object
     */
    public func setDisableContentWhenRefresh(disableContentWhenRefresh: Bool): SmartRefreshModel {
        this.disableContentWhenRefresh = disableContentWhenRefresh
        return this
    }

    /**
     * Get whether the content can be modified during refresh
     *
     * @return Bool whether the content can be modified during refresh true: Yes; false: no
     */
    public func getDisableContentWhenRefresh(): Bool {
        return disableContentWhenRefresh
    }

    /**
     * Sets whether content can be modified during loading
     *
     * @param disableContentWhenLoading whether content can be modified during loading true: Yes; false: no
     *
     * @return SmartRefreshModel Current SmartRefreshModel instance object
     */
    public func setDisableContentWhenLoading(disableContentWhenLoading: Bool): SmartRefreshModel {
        this.disableContentWhenLoading = disableContentWhenLoading
        return this
    }

    /**
     * Gets whether content can be modified during loading
     *
     * @return Bool whether content can be modified during loading true: Yes; false: no
     */
    public func getDisableContentWhenLoading(): Bool {
        return disableContentWhenLoading
    }

    /**
     * Sets the drawing size of the arrow
     *
     * @param drawableArrowSize drawing size
     *
     * @return SmartRefreshModel Current SmartRefreshModel instance object
     */
    public func setDrawableArrowSize(drawableArrowSize: Int32): SmartRefreshModel {
        if (drawableArrowSize <= 0 || drawableArrowSize > 300 || this.drawableSize < this.drawableArrowSize) {
            this.drawableArrowSize = this.drawableSize
        } else {
            this.drawableArrowSize = drawableArrowSize
        }
        return this
    }

    /**
     * Sets the drawing size
     *
     * @param drawableSize drawing size
     *
     * @return SmartRefreshModel Current SmartRefreshModel instance object
     */
   public func setDrawableSize(drawableSize: Int32): SmartRefreshModel {
        this.drawableSize = drawableSize
        return this
    }

    /**
     * Sets whether to draw arrow marks
     *
     * @param drawableArrow whether to draw arrow marks true: Yes; false: no
     *
     * @return SmartRefreshModel Current SmartRefreshModel instance object
     */
    public func setDrawableArrow(drawableArrow: Bool): SmartRefreshModel {
        this.drawableArrow = drawableArrow
        return this
    }

    /**
     * Gets whether to draw arrow marks
     *
     * @return Bool whether to draw arrow marks true: Yes; false: no
     */
    public func getDrawableArrow(): Bool {
        return drawableArrow
    }

    /**
     * Sets whether to draw a progress bar
     *
     * @param drawableProgress whether to draw a progress bar true: Yes; false: no
     *
     * @return SmartRefreshModel Current SmartRefreshModel instance object
     */
    public func setDrawableProgress(drawableProgress: Bool): SmartRefreshModel {
        this.drawableProgress = drawableProgress
        return this
    }

    /**
     * Gets whether to draw a progress bar
     *
     * @return Bool whether to draw a progress bar true: Yes; false: no
     */
    public func getDrawableProgress(): Bool {
        return drawableProgress
    }

    /**
     * Sets the size of the drawing progress bar
     *
     * @param drawableProgressSize drawing size
     *
     * @return SmartRefreshModel Current SmartRefreshModel instance object
     */
    public func setDrawableProgressSize(drawableProgressSize: Int64): SmartRefreshModel {
        this.drawableProgressSize = drawableProgressSize
        return this
    }

    /**
     * Sets the value for the classic drop-down style
     *
     * @param classicsSpinnerStyle the value for the classic drop-down style
     *
     * @return SmartRefreshModel Current SmartRefreshModel instance object
     */
    public func setClassicsSpinnerStyle(classicsSpinnerStyle: SpinnerStyleEnum): SmartRefreshModel {
        this.classicsSpinnerStyle = classicsSpinnerStyle
        return this
    }

    /**
     * Sets the right margin of the drawing
     *
     * @param drawableMarginRight right margin
     *
     * @return SmartRefreshModel Current SmartRefreshModel instance object
     */
    public func setDrawableMarginRight(drawableMarginRight: Float64): SmartRefreshModel {
        this.drawableMarginRight = drawableMarginRight
        return this
    }

    /**
     * Gets the right margin of the drawing
     *
     * @return Float64 right margin
     */
    public func getDrawableMarginRight(): Float64 {
        return drawableMarginRight
    }

    /**
     * Set accent color
     *
     * @param accentColor accent color
     *
     * @return SmartRefreshModel Current SmartRefreshModel instance object
     */
    public func setAccentColor(accentColor: Color): SmartRefreshModel {
        this.accentColor = accentColor
        return this
    }

    /**
     * Get accent color
     *
     * @return Color accent color
     */
    public func getAccentColor(): Color {
        return accentColor
    }

    /**
     * Set the progress bar background color scheme resource
     *
     * @param resource color array
     *
     * @return SmartRefreshModel Current SmartRefreshModel instance object
     */
    public func setProgressBackgroundColorSchemeResource(resource: Array<Color>): SmartRefreshModel {
        progressBackgroundColorSchemeResource = resource
        return this
    }

    /**
     * Set text color
     *
     * @param textColor text color
     *
     * @return SmartRefreshModel Current SmartRefreshModel instance object
     */
   public func setTextColor(textColor: UInt32): SmartRefreshModel {
        this.textColor = textColor
        return this
    }

    /**
     * Set the top margin of the title prompt
     *
     * @param textTimeMarginTop top margin
     *
     * @return SmartRefreshModel Current SmartRefreshModel instance object
     */
    public func setTextTimeMarginTop(textTimeMarginTop: Float64): SmartRefreshModel {
        this.textTimeMarginTop = textTimeMarginTop
        return this
    }

    /**
     * Sets the text size of the title prompt
     *
     * @param textSizeTitle text size
     *
     * @return SmartRefreshModel Current SmartRefreshModel instance object
     */
    public func setTextSizeTitle(textSizeTitle: Length): SmartRefreshModel {
        this.textSizeTitle = textSizeTitle
        return this
    }

    /**
     * Set the text size of the time prompt
     *
     * @param textSizeTime text size
     *
     * @return SmartRefreshModel Current SmartRefreshModel instance object
     */
    public func setTextSizeTime(textSizeTime: Length): SmartRefreshModel {
        this.textSizeTime = textSizeTime
        return this
    }

    /**
     * Set the prompt message when you drop down to let go
     *
     * @param refreshHeaderRelease prompt message
     *
     * @return SmartRefreshModel Current SmartRefreshModel instance object
     */
    public func setRefreshHeaderRelease(refreshHeaderRelease: String): SmartRefreshModel {
        if (!refreshHeaderRelease.isEmpty()) {
            this.refreshHeaderRelease = refreshHeaderRelease
        } else {
        	this.refreshHeaderRelease = "释放刷新"
        }
        return this
    }

    /**
     * Set the prompt for the drop-down
     *
     * @param refreshHeaderPullDown prompt message
     *
     * @return SmartRefreshModel Current SmartRefreshModel instance object
     */
    public func setRefreshHeaderPullDown(refreshHeaderPullDown: String): SmartRefreshModel {
        if (!refreshHeaderPullDown.isEmpty()) {
            this.refreshHeaderPullDown = refreshHeaderPullDown
        } else {
        	this.refreshHeaderPullDown = "下拉刷新"
        }
        return this
    }

    /**
     * Set the prompt when refreshing
     *
     * @param refreshHeaderRefreshing prompt message
     *
     * @return SmartRefreshModel Current SmartRefreshModel instance object
     */
    public func setRefreshHeaderRefreshing(refreshHeaderRefreshing: String): SmartRefreshModel {
        if (!refreshHeaderRefreshing.isEmpty()) {
            this.refreshHeaderRefreshing = refreshHeaderRefreshing
        } else {
        	this.refreshHeaderRefreshing = "正在刷新"
        }
        return this
    }

    /**
     * Set the refreshing end prompt
     *
     * @param refreshHeaderRefreshFinish prompt message
     *
     * @return SmartRefreshModel Current SmartRefreshModel instance object
     */
    public func setRefreshHeaderRefreshFinish(refreshHeaderRefreshFinish: String): SmartRefreshModel {
        if (!refreshHeaderRefreshFinish.isEmpty()) {
            this.refreshHeaderRefreshFinish = refreshHeaderRefreshFinish
        } else {
        	this.refreshHeaderRefreshFinish = "完成刷新"
        }
        return this
    }

    /**
     * Set the failure to refresh error message
     *
     * @param refreshHeaderFailed prompt message
     *
     * @return SmartRefreshModel Current SmartRefreshModel instance object
     */
    public func setRefreshHeaderFailed(refreshHeaderFailed: String): SmartRefreshModel {
        if (!refreshHeaderFailed.isEmpty()) {
            this.refreshHeaderFailed = refreshHeaderFailed
        } else {
        	this.refreshHeaderFailed = "刷新失败"
        }
        return this
    }

    /**
     * Set the drag rate
     *
     * @param dragRate drag rate
     *
     * @return SmartRefreshModel Current SmartRefreshModel instance object
     */
   public func setDragRate(dragRate: Float64): SmartRefreshModel {
        if (this.headerMaxDragRate <= dragRate) {
            this.dragRate = this.headerMaxDragRate
        }
        this.dragRate = dragRate
        return this
    }

    /**
     * Sets the maximum drag rate for the header assembly
     *
     * @param headerDragRate drag rate
     *
     * @return SmartRefreshModel Current SmartRefreshModel instance object
     */
   public func setHeaderMaxDragRate(headerDragRate: Float64): SmartRefreshModel {
        if (1.0 <= headerDragRate) {
            this.headerMaxDragRate
        }
        this.headerMaxDragRate = headerDragRate
        return this
    }

    /**
     * Sets the maximum drag rate of the foot assembly
     *
     * @param footerDragRate drag rate
     *
     * @return SmartRefreshModel Current SmartRefreshModel instance object
     */
   public func setFooterMaxDragRate(footerDragRate: Float64): SmartRefreshModel {
        if (1.0 <= footerDragRate) {
            this.footerMaxDragRate = 1.0
        }
        this.footerMaxDragRate = footerDragRate
        return this
    }

    /**
     * Set whether to refresh by drop-down
     *
     * @param enableRefresh drop-down refreshed status true: can be refreshed. false: cannot be refreshed
     *
     * @return SmartRefreshModel Current SmartRefreshModel instance object
     */
    public func setEnableRefresh(enableRefresh: Bool): SmartRefreshModel {
        this.enableRefresh = enableRefresh
        return this
    }

    /**
     * Get whether to refresh by drop-down
     *
     * @return Bool drop-down refreshed status true: can be refreshed. false: cannot be refreshed
     */
    public func getEnableRefresh(): Bool {
        return enableRefresh
    }

    /**
     * Sets whether more can be loaded
     *
     * @param enableLoadMore load more states true: it can be loaded. false: it cannot be loaded
     *
     * @return SmartRefreshModel Current SmartRefreshModel instance object
     */
   public func setEnableLoadMore(enableLoadMore: Bool): SmartRefreshModel {
        this.enableLoadMore = enableLoadMore
        return this
    }

    /**
     * Gets whether more can be loaded
     *
     * @return Bool load more states true: it can be loaded. false: it cannot be loaded
     */
    func getEnableLoadMore(): Bool {
        return enableLoadMore
    }

    /**
     * Sets the starting offset of the header assembly
     *
     * @param srlHeaderInsetStart offset value
     *
     * @return SmartRefreshModel Current SmartRefreshModel instance object
     */
   public func setSrlHeaderInsetStart(srlHeaderInsetStart: Int32): SmartRefreshModel {
        this.srlHeaderInsetStart = srlHeaderInsetStart
        return this
    }

    /**
     * Gets the starting offset of the header assembly
     *
     * @return Int32 offset value
     */
    func getSrlHeaderInsetStart(): Int32 {
        return srlHeaderInsetStart
    }

    /**
     * Sets the starting offset of the foot assembly
     *
     * @param srlFooterInsetStart offset value
     *
     * @return SmartRefreshModel Current SmartRefreshModel instance object
     */
   public func setSrlFooterInsetStart(srlFooterInsetStart: Int32): SmartRefreshModel {
        this.srlFooterInsetStart = srlFooterInsetStart
        return this
    }

    /**
     * Gets the starting offset of the foot assembly
     *
     * @return Int32 offset value
     */
    func getSrlFooterInsetStart(): Int32 {
        return srlFooterInsetStart
    }

    /**
     * Whether refresh is complete
     *
     * @return Bool Whether refresh is complete true: complete. false: Incomplete
     */
    func isFinishRefresh(): Bool {
        return if(refreshState ==1) {
             true
        } else {
            false
        }
    }

    /**
     * Get refresh status
     *
     * @return Int64 refresh status
     */
    func getState(): Int64 {
        return refreshState
    }

    /**
     * Gets the load completion status
     *
     * @return Int64 load completion status
     */
    func isFinishLoadMore(): Int64 {
        return refreshState
    }

    /**
     * Gets the travel distance of the drop-down in the y direction
     *
     * @return Float64 travel distance
     */
    public func getDownYOffset(): Float64 {
        return downYOffset
    }

    /**
     * Set whether to extend
     *
     * @param expand whether to extend true: yes false: No
     *
     * @return SmartRefreshModel Current SmartRefreshModel instance object
     */
   public func setExpand(expand: Bool): SmartRefreshModel {
        this.expand = expand
        return this
    }

    /**
     * Set title name
     *
     * @param titleName title name
     *
     * @return SmartRefreshModel Current SmartRefreshModel instance object
     */
   public func setTitleName(titleName: String): SmartRefreshModel {
        this.titleName = titleName
        return this
    }

    /**
     * Sets the zIndex of the header component
     *
     * @param zHeaderIndex priority value
     *
     * @return SmartRefreshModel Current SmartRefreshModel instance object
     */
   public func setZHeaderIndex(zHeaderIndex: Int32): SmartRefreshModel {
        this.zHeaderIndex = zHeaderIndex
        return this
    }

    /**
     * Sets the zIndex of the foot component
     *
     * @param zFooterIndex priority value
     *
     * @return SmartRefreshModel Current SmartRefreshModel instance object
     */
   public func setZFooterHeight(zFooterIndex: Int32): SmartRefreshModel {
        this.zFooterIndex = zFooterIndex
        return this
    }

    /**
     * Sets the zIndex
     *
     * @param zMainIndex priority value
     *
     * @return SmartRefreshModel Current SmartRefreshModel instance object
     */
    public func setZMainIndex(zMainIndex: Int32): SmartRefreshModel {
        this.zMainIndex = zMainIndex
        return this
    }

    /**
     * Set the height of the foot assembly
     *
     * @param footerHeight height value
     *
     * @return SmartRefreshModel Current SmartRefreshModel instance object
     */
   public func setFooterHeight(footerHeight: Float64): SmartRefreshModel {
        this.footerHeight = footerHeight
        return this
    }

    /**
     * Set the X-axis coordinates of the touch point in the drop down
     *
     * @param currentMouseX x coordinate value
     *
     * @return SmartRefreshModel Current SmartRefreshModel instance object
     */
   public func setCurrentMouseX(currentMouseX: Float64): SmartRefreshModel {
        this.currentMouseX = currentMouseX
        return this
    }

    /**
     * Get the X-axis coordinates of the touch point in the drop down
     *
     * @return Float64 x coordinate value
     */
    public func getCurrentMouseX(): Float64 {
        return currentMouseX
    }

    /**
     * Gets the background shadow color
     *
     * @return Color background shadow color
     */
    public func getBackgroundShadowColor(): Color {
        return backgroundShadowColor
    }

    /**
     * Sets the background shadow color
     *
     * @param backgroundShadowColor background shadow color
     *
     * @return SmartRefreshModel Current SmartRefreshModel instance object
     */
    public func setBackgroundShadowColor(backgroundShadowColor: Color): SmartRefreshModel {
        this.backgroundShadowColor = backgroundShadowColor
        return this
    }

    /**
     * Get whether to display time information
     *
     * @return Bool whether to display true: displays false: does not display
     */
    public func getTimeShowState(): Bool {
        return timeShowState
    }

    /**
     * Set whether to display time information
     *
     * @param timeShowState whether to display true: displays false: does not display
     *
     * @return SmartRefreshModel Current SmartRefreshModel instance object
     */
    public func setTimeShowState(timeShowState: Bool): SmartRefreshModel {
        this.timeShowState = timeShowState
        return this
    }

    /**
     * Gets the refreshed position
     *
     * @return Int64 the value corresponding to the position
     *                  0 indicates the top drop-down refresh
     *                  1 indicates the bottom pull-up to load more
     *                  2 means top and bottom together
     */
    func getRefreshPosition(): Int64 {
        return refreshPosition
    }

    /**
     * Sets the refreshed position
     *
     * @param refreshPosition the value corresponding to the position
     *                          0 indicates the top drop-down refresh
     *                          1 indicates the bottom pull-up to load more
     *                          2 means top and bottom together
     *
     * @return SmartRefreshModel Current SmartRefreshModel instance object
     */
   public func setRefreshPosition(refreshPosition: Int64): SmartRefreshModel {
        this.refreshPosition = refreshPosition
        if (refreshPosition == 0) {
            headerCanRefresh = true
            footerCanRefresh = false
        } else if (refreshPosition == 1) {
            headerCanRefresh = false
            footerCanRefresh = true
        } else {
            headerCanRefresh = true
            footerCanRefresh = true
        }
        return this
    }

    /**
     * Get whether to fix the content
     *
     * @return Bool whether to fix the content true: yes false: No
     */
    func getFixedContent(): Bool {
        return fixedContent
    }

    /**
     * Set whether to fix the content and restrict the ability to swipe the list when refreshing
     *
     * @param fixedContent whether to fix the content true: yes false: No
     *
     * @return SmartRefreshModel Current SmartRefreshModel instance object
     */
    public func setFixedContent(fixedContent: Bool): SmartRefreshModel {
        this.fixedContent = fixedContent
        return this
    }

    /**
     * Gets the pull-down offset, standard 1
     *
     * @return Float64 pull-down offset
     */
    public func getOffset(): Float64 {
        if (headerHeight > initHeaderHeight) {
            return Float64(headerHeight / initHeaderHeight)
        } else {
            return (Float64(headerHeight) - latestYOffset) / Float64(initHeaderHeight)
        }
    }

    /**
     * Gets the last refresh time
     *
     * @return DateTime last refresh time
     */
    public func getLastRefreshTime(): DateTime {
        return lastRefreshTime
    }

    /**
     * Set background color
     *
     * @param color background color
     *
     * @return SmartRefreshModel Current SmartRefreshModel instance object
     */
    public func setBackgroundColor(color: Color): SmartRefreshModel {
        this.backgroundColor = color
        return this
    }

    /**
     * Sets the callback for data refresh of the header component
     *
     * @param callback callback method
     *
     * @return SmartRefreshModel Current SmartRefreshModel instance object
     */
    public func setRefreshHeaderDataCallback(callback: () -> Unit): SmartRefreshModel {
        this.refreshHeaderDataCallback = callback
        return this
    }

    /**
     * Sets the callback for data refresh of the foot component
     *
     * @param callback callback method
     *
     * @return SmartRefreshModel Current SmartRefreshModel instance object
     */
   public func setRefreshBottomDataCallback(callback: () -> Unit): SmartRefreshModel {
        this.refreshBottomDataCallback = callback
        return this
    }

    /**
     * Sets the callback for the refresh of the header component
     *
     * @param callback callback method
     *
     * @return SmartRefreshModel Current SmartRefreshModel instance object
     */
    public func setRefreshHeaderCallback(callback: () -> Unit): SmartRefreshModel { //设置头部刷新时的回调
        this.refreshHeaderCallback = callback
        return this
    }
    //设置头部刷新开始的回调
    func setRefreshHeaderStart(callback: () -> Unit): SmartRefreshModel {
        this.refreshHeaderStart = callback
        return this
    }
    //设置头部刷新完成的回调
    func setRefreshHeaderComplete(callback: () -> Unit): SmartRefreshModel {
        this.refreshHeaderComplete = callback
        return this
    }

    /**
     * Sets the callback for the refresh of the foot component
     *
     * @param callback callback method
     *
     * @return SmartRefreshModel Current SmartRefreshModel instance object
     */
    public func setRefreshBottomCallback(callback: () -> Unit): SmartRefreshModel {
        this.refreshBottomCallback = callback
        return this
    }
    //设置尾部刷新开始的回调
    func setRefreshBottomStart(callback: () -> Unit): SmartRefreshModel {
        this.refreshBottomStart = callback
        return this
    }
    //设置尾部刷新完成的回调
    func setRefreshBottomComplete(callback: () -> Unit): SmartRefreshModel {
        this.refreshBottomComplete = callback
        return this
    }

    /**
     * Get background color
     *
     * @return Color background color
     */
    func getBackgroundColor(): Color {
        return backgroundColor
    }

    /**
     * Set whether to enable refresh on the screen
     *
     * @param initRefreshing whether to enable refresh on the screen true: enable false: disable
     *
     * @return SmartRefreshModel Current SmartRefreshModel instance object
     */
    public func setNoInit(initRefreshing: Bool): SmartRefreshModel {
        this.initRefreshing = initRefreshing
        return this
    }

    /**
     * Set the reset time for refresh
     *
     * @param toRefreshDuration reset time
     *
     * @return SmartRefreshModel Current SmartRefreshModel instance object
     */
   public func setToRefreshDuration(toRefreshDuration: Duration): SmartRefreshModel {
        this.toRefreshDuration = toRefreshDuration
        return this
    }

    /**
     * Get the reset time for refresh
     *
     * @return Duration reset time
     */
    func getToRefreshDuration(): Duration {
        return toRefreshDuration
    }

    /**
     * Set refresh duration
     *
     * @param refreshDuration refresh duration
     *
     * @return SmartRefreshModel Current SmartRefreshModel instance object
     */
    public func setRefreshDuration(refreshDuration: Duration): SmartRefreshModel {
        if(refreshDuration <= Duration.Zero) {
            this.refreshDuration = 1 * Duration.millisecond
        } else {
            this.refreshDuration = refreshDuration
        }
        return this
    }

    /**
     * Get refresh duration
     *
     * @return Duration refresh duration
     */
    public func getRefreshDuration(): Duration {
        return refreshDuration
    }

    /**
     * Set the initial height of the foot assembly
     *
     * @param initFooterHeight initial height
     *
     * @return SmartRefreshModel Current SmartRefreshModel instance object
     */
    public func setInitFooterHeight(initFooterHeight: Float64): SmartRefreshModel {
        this.initFooterHeight = initFooterHeight
        return this
    }

    /**
     * Get the initial height of the foot assembly
     *
     * @return Float64 initial height
     */
    func getInitFooterHeight(): Float64 {
        return initFooterHeight
    }

    /**
     * Set the initial height of the header assembly
     *
     * @param initHeaderHeight initial height
     *
     * @return SmartRefreshModel Current SmartRefreshModel instance object
     */
    public func setInitHeaderHeight(initHeaderHeight: Float64): SmartRefreshModel {
        this.initHeaderHeight = initHeaderHeight
        return this
    }

    /**
     * Get the initial height of the header assembly
     *
     * @return Float64 initial height
     */
    public func getInitHeaderHeight(): Float64 {
        return initHeaderHeight
    }

    /**
     * Sets the height of the head assembly
     *
     * @param headerHeight height value
     *
     * @return SmartRefreshModel Current SmartRefreshModel instance object
     */
    public func setHeaderHeight(headerHeight: Float64): SmartRefreshModel {
        this.headerHeight = headerHeight
        return this
    }

    /**
     * Gets the height of the head assembly
     *
     * @return Float64 height value
     */
    public func getHeaderHeight(): Float64 {
        return headerHeight
    }
}
