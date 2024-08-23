/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights resvered.
 */
package smartrefresh.toprefresh

import ohos.base.*
import ohos.component.*
import ohos.state_manage.*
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
    var mainab: () -> Unit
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

    func refreshClose(location: LOCATION) { //重置Scroller
        needScroller = true
        model.refreshState = REFRESHSTATE.NONE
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
        model.refreshState = REFRESHSTATE.REFRESHING
        model.refreshHeaderCallback() //初始化刷新的回调

        if (model.getRefreshFinishStopDuration() > 0 * Duration.millisecond) { //刷新结束过后停留的时间
            Timer.once(model.refreshDuration) {
                => model.refreshState = REFRESHSTATE.REFRESHFINISH
            }
        }
        model.refreshTimeOut = Timer.once(model.refreshDuration + model.getRefreshFinishStopDuration()) {
            =>
            headerHeight = 0.0
            model.headerHeight = 0.0
            headerIsVisibleLoadMore = false
            refreshClose(LOCATION.HEAD)
            model.refreshTimeOut = None
            closeHeaderRefresh() //关闭头部刷新效果
        }
    }

    func build() {
        Column() {
            if (model.headerIsRefresh) {
                if (this.model.fixedContent && !this.model.flyRefreshHeaderIsShow) {
                    Flex() {
                        header()
                    }.height(headerHeight).zIndex(model.zHeaderIndex).backgroundColor( /*model.getBackgroundShadowColor()*/ Color(0x000000u32)).visibility(
                        if (headerIsVisibleLoadMore && model.enableRefresh) {
                        Visibility.Visible
                    } else {
                        Visibility.None
                    })
                }
                Scroll(model.scroller) {
                    Column() {
                        if (needScroller) { //重置Scroller
                            Text("0").visibility(Visibility.None)
                        } else {
                            Text("1").visibility(Visibility.None)
                        }
                        mainab()
                    }.onAreaChange({old, new => scrollAreaChangeHeight = new.height})
                }.height(scrollHeightPercentage).align(Alignment.Top).enabled(scrollerIsEnableRollWhenRefreshing)
                 .onScrollEdge({edge => match (edge) {
                        case Edge.Top =>
                            model.refreshHeaderCallbackState = true
                            model.refreshBottomCallbackState = false
                            model.scrollLocation = LOCATION.HEAD
                        case Edge.Bottom =>
                            model.refreshHeaderCallbackState = false
                            model.refreshBottomCallbackState = true
                            model.firstArriveBottomEdgeOffsetY = model.scroller.currentOffset().yOffset
                            model.scrollLocation = LOCATION.FOOT
                        case _ => this.model.refreshHeaderCallbackState = true
                    }
                }).onScroll({offset => if (!model.disableContentWhenRefresh && (model.refreshState == REFRESHSTATE.REFRESHING ||
                        model.refreshState == REFRESHSTATE.REFRESHFINISH)) {
                    //do nothing->设置下拉刷新过程中不可以拖动
                    } else {
                        if (model.fixedContent != model.oldFixedContent) { //内容固定
                            needScroller = true
                            model.oldFixedContent = model.fixedContent
                        }
                        model.latestYOffset = model.scroller.currentOffset().yOffset
                        this.scrollerEventFunction()
                    }
                }).onTouch({ event=>
                    contentEnableScroll(event)
                })
            }
        }
    }

      //刷新过程中是否可以滚动列表
    func scrollerIsEnableRollWhenRefreshingFunction() {
        if (model.refreshState == REFRESHSTATE.REFRESHING || model.refreshState == REFRESHSTATE.REFRESHFINISH) {
            if (model.scrollLocation == LOCATION.HEAD) {
                if (!model.disableContentWhenRefresh) {
                    scrollerIsEnableRollWhenRefreshing = false
                } else {
                    scrollerIsEnableRollWhenRefreshing = true
                }
            }
            if (model.scrollLocation == LOCATION.FOOT) {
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
        if (model.scrollLocation == LOCATION.HEAD && needScroller) {
            needScroller = false
            model.scrollerEndYOffset = 0.0
            model.scrollerEndState = true
            headerHeight = model.initHeaderHeight
            model.headerHeight = model.initHeaderHeight
        } else if (model.scrollLocation == LOCATION.FOOT && this.needScroller) {
            needScroller = false
            model.scrollerEndYOffset = model.firstArriveBottomEdgeOffsetY
            model.scrollerEndState = true
            if (model.enableScrollContentWhenLoaded) { //是否在加载完成之后滚动内容显示新数据
                model.scroller.scrollEdge(Edge.Bottom)
            } else {
                if (model.refreshState == REFRESHSTATE.TOREFRESH
                    || model.refreshState == REFRESHSTATE.REFRESHING
                    || model.refreshState == REFRESHSTATE.REFRESHFINISH) {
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
        if (model.refreshState == REFRESHSTATE.REFRESHING || model.refreshState == REFRESHSTATE.REFRESHFINISH) {
            if (model.scrollLocation == LOCATION.HEAD && model.disableContentWhenRefresh) {
                touchEventFunction(event)
            } else {
                scrollerIsEnableRollWhenRefreshingFunction()
            }
            if (model.scrollLocation == LOCATION.FOOT && model.disableContentWhenLoading) {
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
                if (model.scrollLocation == LOCATION.FOOT && model.dragDirection) {
                    model.scrollLocation = LOCATION.MIDDER
                }
                // 下拉方向判断头部刷新
                if (model.dragDirection) {
                    if (model.downYOffset > model.initScrollerYOffset) {
                        headerIsVisibleLoadMore = true
                        footerIsVisibleLoadMore = false
                    }
                    //下拉头部刷新样式回调
                    if (model.refreshHeaderCallbackState && model.headerRefreshId == -1) {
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
                        if (model.refreshBottomCallbackState && model.bottomRefreshId == -1) {
                            model.refreshBottomCallbackState = false
                            model.refreshBottomCallback()
                        }
                        dragUpDirection_Move(event)
                    } else { //scroll的高度大于、等于整个屏幕的高度
                        if (model.firstArriveBottomEdgeOffsetY == 0.0 || model.scrollLocation != LOCATION.FOOT) { //第一次进入，高度为默认高度0
                            headerIsVisibleLoadMore = false
                            footerIsVisibleLoadMore = false
                        } else {
                            //从点击到此刻共滑动的偏移量 大于 scroll(从点击到底部的偏移量)
                            if (abs(model.downYOffset) > (model.firstArriveBottomEdgeOffsetY - model.initScrollerYOffset)) {
                                headerIsVisibleLoadMore = false
                                footerIsVisibleLoadMore = true
                            }
                        }
                        if (model.scrollLocation == LOCATION.FOOT) {
                            footerIsVisibleLoadMore = true
                            if (model.refreshBottomCallbackState && model.bottomRefreshId == -1) {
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
        match(model.refreshState) {
          case REFRESHSTATE.NONE =>
            model.refreshState = REFRESHSTATE.TOREFRESH
          case REFRESHSTATE.TOREFRESH=>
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
            model.refreshState = REFRESHSTATE.TOREFRESH
          case REFRESHSTATE.REFRESHING=>
            if ((event.touches[0].y - model.downY) > 0.0) { //刷新状态下拉
              headerHeight = Float64(model.initHeaderHeight) + pow(event.touches[0].y - model.downY, model.dragRate)
              model.headerHeight = headerHeight
            }
            case REFRESHSTATE.REFRESHFINISH => return
        }
    }

    func dragDownDirection_UP(downYOffsetParam: Float64) {
        if (model.refreshState != REFRESHSTATE.NONE) {
            if (model.refreshState == REFRESHSTATE.TOREFRESH) {
                if (headerHeight < (model.initHeaderHeight * Float64(model.headerTriggerRate))) { //未下滑到指定位置则不刷新(头部高度小于默认高度)
                    headerIsVisibleLoadMore = false //小于头部固定高度时，则隐藏头部
                    closeHeaderRefresh() //关闭头部刷新效果
                    refreshClose(LOCATION.HEAD)
                } else {
                    headerHeight = model.initHeaderHeight //重置头部高度
                    model.headerHeight = model.initHeaderHeight
                    needScroller = true
                    model.refreshState = REFRESHSTATE.REFRESHING //更改为刷新态
                    if (model.refreshTimeOut == Option<Timer>.None) {
                        if (model.getRefreshFinishStopDuration() > 0 * Duration.millisecond) { //刷新结束过后停留的时间
                            Timer.once(model.refreshDuration) {
                                => model.refreshState = REFRESHSTATE.REFRESHFINISH
                            }
                        }
                        model.refreshTimeOut = Timer.once(model.refreshDuration + model.getRefreshFinishStopDuration()) {
                            =>
                            model.refreshTimeOut = None
                            headerIsVisibleLoadMore = false
                            refreshClose(LOCATION.HEAD)
                            model.lastRefreshTime = DateTime.now()
                            closeHeaderRefresh() //关闭头部刷新效果
                            model.refreshHeaderDataCallback()
                        }
                    }
                }
            } else if (model.refreshState == REFRESHSTATE.REFRESHING) {
                headerHeight = model.initHeaderHeight //重置头部高度
                model.headerHeight = model.initHeaderHeight
            }
        }
    }

    func dragUpDirection_Move(event: TouchEvent) {
        let dragOffsetY = abs(event.touches[0].y - model.downY) + Float64(model.srlFooterInsetStart)
        if (footerHeight < model.initFooterHeight && model.refreshState != REFRESHSTATE.REFRESHING) {
            footerHeight = dragOffsetY
            scrollHeight = columnAreaChangeHeight - footerHeight
            footerHeightPercentage = (footerHeight / columnAreaChangeHeight * 100.0).percent
            scrollHeightPercentage = (scrollHeight / columnAreaChangeHeight * 100.0).percent
            model.footerHeight = footerHeight
        } else {
            if (model.refreshState != REFRESHSTATE.REFRESHING
                && (model.downY - event.touches[0].y) > 0.0 && dragOffsetY > model.initFooterHeight) { //非刷新状态上拉
                footerHeight = model.initFooterHeight + (pow(dragOffsetY - model.initFooterHeight, model.dragRate))
                model.footerHeight = footerHeight
                scrollHeight = columnAreaChangeHeight - footerHeight
                footerHeightPercentage = (footerHeight / columnAreaChangeHeight * 100.0).percent
                scrollHeightPercentage = (scrollHeight / columnAreaChangeHeight * 100.0).percent
                model.refreshState = REFRESHSTATE.TOREFRESH
            }
            if (model.refreshState == REFRESHSTATE.REFRESHING && dragOffsetY > 0.0) { //刷新状态下拉
                footerHeight = model.initFooterHeight + (pow(dragOffsetY, model.dragRate))
                model.footerHeight = footerHeight
            }
        }
    }

    func dragUpDirection_UP(downYOffsetParam: Float64) {
        if (model.refreshState != REFRESHSTATE.NONE) {
            if (model.refreshState == REFRESHSTATE.TOREFRESH) {
                if (downYOffsetParam <= (model.initFooterHeight * Float64(model.footerTriggerRate))) { //未下滑到指定位置则不刷新
                    footerIsVisibleLoadMore = false //小于尾部固定高度时，则隐藏尾部
                    refreshClose(LOCATION.HEAD)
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
                    model.refreshState = REFRESHSTATE.REFRESHING //更改为刷新态
                    if (model.refreshTimeOut == Option<Timer>.None) {
                        if (model.getRefreshFinishStopDuration() > 0 * Duration.millisecond) { //刷新结束过后停留的时间
                            Timer.once(model.refreshDuration) {
                                => model.refreshState = REFRESHSTATE.REFRESHFINISH
                            }
                        }

                        model.refreshTimeOut = Timer.once(model.refreshDuration + model.getRefreshFinishStopDuration()) {
                            =>
                            footerIsVisibleLoadMore = false
                            refreshClose(LOCATION.HEAD)
                            model.refreshTimeOut = None
                            model.lastRefreshTime = DateTime.now()
                            closeFooterRefresh()
                            model.refreshBottomDataCallback()
                        }
                    }
                }
            } else if (model.refreshState == REFRESHSTATE.REFRESHING) {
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
        if(model.refreshTimeOut != Option<Timer>.None) {
            model.refreshTimeOut.getOrThrow().cancel()
        }
        model.headerRefreshId = -1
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
        model.bottomRefreshId = -1
    }

}

public class SmartRefreshModel {
    let scroller: Scroller = Scroller()
    var headerHeight: Float64 = 10.0 //实际头部高度
    var initHeaderHeight: Float64 = 200.0 //标准头部高度

    var downY: Float64 = 0.0
    var currentMouseX: Float64 = 0.0 //获取下拉中鼠标的X轴坐标
    var scrollLocation: LOCATION = LOCATION.HEAD
    var refreshDuration: Duration = 5000 * Duration.millisecond //刷新态持续时间
    var toRefreshDuration: Duration = 250 * Duration.millisecond
    var refreshTimeOut: ?Timer = None
    var refreshInterval: Int32 = 0
    var initRefreshing: Bool = true
    var latestYOffset: Float64 = 0.0
    var refreshState: REFRESHSTATE = REFRESHSTATE.NONE //刷新状态
    var zHeaderIndex: Int32 = 2 //首部zIndex
    var zMainIndex: Int32 = 2;
    var zFooterIndex: Int32 = 2;
    //TODO 联合类型修改 Color | String | Int32
    var backgroundColor: ColorType = ColorType.Gray //主题色
    var accentColor: Color = Color.GRAY //内容颜色
    var lastRefreshTime: DateTime = DateTime.now() //上次刷新时间
    var refreshHeaderDataCallback: () -> Unit = {
        =>
    }; //刷新头部数据回调
    var refreshBottomDataCallback: () -> Unit = {
        =>
    }; //刷新头部数据回调
    var refreshHeaderCallback: () -> Unit = {
        =>
    } //刷新时的回调
    var refreshHeaderCallbackState: Bool = true
    var refreshBottomCallback: () -> Unit = {
        =>
    } //刷新时的回调
    var refreshBottomCallbackState: Bool = false
    var disableContentWhenRefresh: Bool = false //下拉过程是否支持列表滚动
    var disableContentWhenLoading: Bool = false //上拉过程是否支持列表滚动
    var enableLoadMoreWhenContentNotFull: Bool = false //在内容不满一页的时候，是否可以上拉加载更多
    var headerTriggerRate: Int32 = 1
    var refreshFinishStopDuration: Duration = 1000 * Duration.millisecond
    var enableScrollContentWhenLoaded: Bool = true //是否在加载完成之后滚动内容显示新数据

    //waveSwipe
    var downYOffset: Float64 = 0.0
    var fixedContent: Bool = true
    var oldFixedContent: Bool = true
    var waterDropYTopCoordinate = 0
    var waterDropYMiddleCoordinate = 400
    var waterDropYBottomCoordinate = 600
    //classics
    var classicsSpinnerStyle: ClassicsSpinnerStyleEnum = ClassicsSpinnerStyleEnum.FIXEDBEHIND
    var drawableSize: Int32 = 100
    var drawableArrow: Bool = true
    var drawableArrowSize: Int32 = 100
    var drawableProgress: Bool = true
    var drawableProgressSize: Int32 = 50
    var drawableMarginRight: Int32 = 130
    var timeShowState: Bool = true
    var headerRefreshId: Int32 = 0
    var bottomRefreshId: Int32 = -1
    var backgroundShadowColor: ColorType = ColorType.Gray
    var refreshHeaderPullDown: String = "下拉刷新"
    var refreshHeaderRelease: String = "释放刷新"
    var refreshHeaderRefreshing: String = "正在刷新"
    var refreshHeaderRefreshFinish: String = "完成刷新"
    var refreshHeaderFailed: String = "刷新失败"
    var textSizeTitle: Int32 = 30 //标题文字大小
    var textSizeTime: Int32 = 22 //设置时间文字大小
    var textTimeMarginTop: Int32 = 10 //设置上边距

    //storeHouse
    var textColor: UInt32 = 0xE4080A

    //materialRefresh
    var progressBackgroundColorSchemeResource: Array<UInt32> = [0x0856E6, 0xE4080A, 0x7DDA58]

    //bottom
    var footerHeight: Float64 = 210.0 //实际头部高度
    var initFooterHeight: Float64 = 210.0
    var firstArriveBottomEdgeOffsetY: Float64 = 0.0
    var dragArriveBottomEdgeState: Bool = true
    var dragDirection: Bool = true //true：下拉  false上拉
    var initScrollerYOffset: Float64 = 0.0
    var tempTitleHeight: Float64 = initHeaderHeight
    var tempDownY: Float64 = -1.0
    var titleName: String = ''
    var expand: Bool = false
    var flyRefreshHeaderIsShow: Bool = false
    var scrollerEndYOffset: Float64 = 0.0 //和scrollerEndState结合使用
    var scrollerEndState: Bool = false //和scrollerEndYOffset结合使用
    var srlHeaderInsetStart: Int32 = 0 //Header的起始偏移量
    var srlFooterInsetStart: Int32 = 0 //Footer的起始偏移量
    var enableRefresh: Bool = true; //是否开启下拉刷新功能（默认true）
    var enableLoadMore: Bool = true; //是否开启上拉加载功能（默认true）
    var dragRate: Float64 = 0.8 //显示拖动高度/真实拖动高度（默认0.5，阻尼效果）
    var headerMaxDragRate: Float64 = 0.8 //阻尼效果（默认0.8，要求<=1）
    var footerMaxDragRate: Float64 = 0.8 //Footer阻尼效果（默认0.8，要求<=1）

    //bottomClassics
    var classicsBottomSpinnerStyle: ClassicsSpinnerStyleEnum = ClassicsSpinnerStyleEnum.FIXEDBEHIND
    var classicsBottomDrawableArrow: Bool = true
    var classicsBottomDrawableSize: Int32 = 100
    var classicsBottomDrawableArrowSize: Int32 = 100
    var classicsBottomDrawableMarginRight: Int32 = 130
    var classicsBottomRefreshPullDown: String = "上拉刷新"
    var classicsBottomRefreshRelease: String = "释放刷新"
    var classicsBottomRefreshRefreshing: String = "正在刷新"
    var classicsBottomRefreshFailed: String = "刷新失败"
    var classicsBottomTextSizeTitle: Int32 = 30 //标题文字大小
    var classicsBottomTextSizeTime: Int32 = 22 //设置时间文字大小
    var classicsBottomAccentColor: ColorType = ColorType.White
    var footerTriggerRate: Int32 = 1

    var refreshPosition: RefreshPositionEnum = RefreshPositionEnum.TOPANDBOTTOM
    var headerIsRefresh: Bool = true
    var footerIsRefresh: Bool = true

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

    func setClassicsBottomAccentColor(classicsBottomAccentColor: ColorType): SmartRefreshModel {
        this.classicsBottomAccentColor = classicsBottomAccentColor
        return this
    }

    func getClassicsBottomAccentColor(): ColorType {
        return classicsBottomAccentColor
    }

    func setClassicsBottomSpinnerStyle(classicsBottomSpinnerStyle: ClassicsSpinnerStyleEnum): SmartRefreshModel {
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

    public func setDrawableProgressSize(drawableProgressSize: Int32): SmartRefreshModel {
        this.drawableProgressSize = drawableProgressSize
        return this
    }

    func setClassicsSpinnerStyle(classicsSpinnerStyle: ClassicsSpinnerStyleEnum): SmartRefreshModel {
        this.classicsSpinnerStyle = classicsSpinnerStyle
        return this
    }

    public func setDrawableMarginRight(drawableMarginRight: Int32): SmartRefreshModel {
        this.drawableMarginRight = drawableMarginRight
        return this
    }
    public func getDrawableMarginRight(): Int32 {
        return drawableMarginRight
    }

    public func setAccentColor(accentColor: Color): SmartRefreshModel {
        this.accentColor = accentColor
        return this
    }

    public func getAccentColor(): Color {
        return accentColor
    }

    public func setProgressBackgroundColorSchemeResource(resource: Array<UInt32>): SmartRefreshModel {
        progressBackgroundColorSchemeResource = resource
        return this
    }

    public func setTextColor(textColor: UInt32): SmartRefreshModel {
        this.textColor = textColor
        return this
    }

    public func setTextTimeMarginTop(textTimeMarginTop: Int32): SmartRefreshModel {
        this.textTimeMarginTop = textTimeMarginTop
        return this
    }
    public func setTextSizeTitle(textSizeTitle: Int32): SmartRefreshModel {
        this.textSizeTitle = textSizeTitle
        return this
    }

    public func setTextSizeTime(textSizeTime: Int32): SmartRefreshModel {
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
        var value: Bool = false
        match (refreshState) {
            case REFRESHSTATE.REFRESHING => value = true
            case _ => value = false
        }
        return value
    }

    func getState(): REFRESHSTATE {
        return refreshState
    }

    func isFinishLoadMore(): REFRESHSTATE {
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

    func getBackgroundShadowColor(): ColorType {
        return backgroundShadowColor
    }

    func setBackgroundShadowColor(backgroundShadowColor: ColorType): SmartRefreshModel {
        this.backgroundShadowColor = backgroundShadowColor
        return this
    }

    public func getHeaderRefreshId(): Int32 {
        return headerRefreshId
    }

    public func setHeaderRefreshId(headerRefreshId: Int32): SmartRefreshModel {
        this.headerRefreshId = headerRefreshId
        return this
    }

    public func getBottomRefreshId(): Int32 {
        return bottomRefreshId
    }

    public func setBottomRefreshId(bottomRefreshId: Int32): SmartRefreshModel {
        this.bottomRefreshId = bottomRefreshId
        return this
    }

    public func getTimeShowState(): Bool {
        return timeShowState
    }

    public func setTimeShowState(timeShowState: Bool): SmartRefreshModel {
        this.timeShowState = timeShowState
        return this
    }

    func getRefreshPosition(): RefreshPositionEnum {
        return refreshPosition
    }

    func setRefreshPosition(refreshPosition: RefreshPositionEnum): SmartRefreshModel {
        this.refreshPosition = refreshPosition
        match (this.refreshPosition) {
            case RefreshPositionEnum.TOP =>
                headerIsRefresh = true
                footerIsRefresh = false
            case RefreshPositionEnum.BOTTOM =>
                headerIsRefresh = false
                footerIsRefresh = true
            case _ =>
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

    func setBackgroundColor(color: ColorType): SmartRefreshModel { //设置主题色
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

    func getBackgroundColor(): ColorType {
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