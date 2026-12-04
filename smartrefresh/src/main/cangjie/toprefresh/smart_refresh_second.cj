package smartrefresh.toprefresh

internal import ohos.base.*
internal import ohos.component.*
internal import ohos.state_manage.*
internal import ohos.display.*
import ohos.state_macro_manage.*
import ohos.hilog.*
import std.time.*
import std.sync.*
import std.math.{abs, pow}
import ohos.concurrency.launch

@Component
public class SmartRefreshSecond {
    @Link
    var model: SmartRefreshSecondModel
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

    func refreshClose() { //重置Scroller
        needScroller = true
        model.refreshState = 0
    }

    protected override func aboutToAppear() {
        if (model.initRefreshing) { //初始化刷新  头部允许刷新
            Hilog.info(0x0000, "RefreshSecond", "SmartRefreshSecond in:${model.initRefreshing}")
            scrollerInit()
        }
    }

    protected override func aboutToDisappear() {
        model.refreshTimeOut?.cancel()
        model.refreshTimeOut = Option<Timer>.None
        model.headerRefreshId?.cancel()
        model.headerRefreshId = Option<Timer>.None
    }

    func scrollerInit(): Unit {
        headerIsVisibleLoadMore = true
        model.headerHeight = model.initHeaderHeight
        model.refreshState = 2
        model.refreshHeaderCallback() //初始化刷新的回调

        model.refreshTimeOut = Timer.once(model.refreshDuration, {=>
                launch {
                    headerIsVisibleLoadMore = false
                    refreshClose()
                    model.refreshTimeOut = Option<Timer>.None
                    closeHeaderRefresh() //关闭头部刷新效果
                }
            }
        )
    }

    func testLog(msg:Bool):Bool {
    	headerIsVisibleLoadMore
        Hilog.info(0x0000, "RefreshSecond", "headerIsVisibleLoadMore:${msg}")
        return msg
    }

    func build() {
        Column() {
            if (model.expand) {
                Flex(FlexParams(alignItems: ItemAlign.End)) {
                    Text(model.titleName).width(100.percent).fontColor(Color.WHITE).padding(30).fontSize(55)
                }.height(model.tempTitleHeight).backgroundColor(model.backgroundColor)
            }
            Column() {
                Stack(Alignment.Top) {
                    //                if (isHeaderVisiable) {
                    if (model.fixedContent) {

                        Flex() {
                            header()
                        }.height(model.headerHeight).zIndex(model.zHeaderIndex).backgroundColor(Color.GRAY).visibility(
                            if (testLog(headerIsVisibleLoadMore)) {
                            Visibility.Visible
                        } else {
                            Visibility.None
                        })
                    }
                    //                }
                }
                Scroll(model.scroller) {
                    Column() {
                        //                    if (isHeaderVisiable) {
                        if (!model.fixedContent) {
                            Flex() {
                                header()
                            }.height(model.headerHeight).backgroundColor(Color.GRAY).visibility(
                                if (testLog(headerIsVisibleLoadMore)) {
                                Visibility.Visible
                            } else {
                                Visibility.None
                            })
                        }
                        //                    }
                        //                    if (isMainContentVisiable) {
                        Flex() {
                            mainContent()
                        }.zIndex(model.zMainIndex)
                        //                    }
                        //                    if (isFooterVisiable) {
                        Flex(FlexParams(alignItems: ItemAlign.Center, justifyContent: FlexAlign.Center)) {
                            footer()
                        }.height(model.footerHeight).zIndex(model.zFooterIndex).backgroundColor(
                            model.getBackgroundShadowColor()).visibility(
                            if (footerIsVisibleLoadMore) {
                            Visibility.Visible
                        } else {
                            Visibility.None
                        })
                    }
                //                }
                }.scrollable(ScrollDirection.Vertical).scrollBar(BarState.Off).onScrollEdge(
                    {edge => match (edge) {
                        case Edge.Top =>
                            model.refreshHeaderCallbackState = true
                            model.refreshBottomCallbackState = false
                            model.scrollLocation = 0
                        case Edge.Bottom =>
                            if (model.dragArriveBottomEdgeState) {
                                model.dragArriveBottomEdgeState = false
                                model.refreshBottomCallbackState = true
                                model.refreshHeaderCallbackState = false
                                model.firstArriveBottomEdgeOffsetY = model.scroller.currentOffset().yOffset
                            }
                            this.model.scrollLocation = 2
                        case _ => ()
                    }
                }).onScroll(
                    {
                        offset =>Hilog.info(0x0000, "RefreshSecond", "onScroll:${model.fixedContent}")
                        if (model.fixedContent != model.oldFixedContent) { //内容固定
                            needScroller = true
                            model.oldFixedContent = model.fixedContent
                        }
                        model.latestYOffset = model.scroller.currentOffset().yOffset
                    }
                ).onTouch({event => touchEventFunction(event)})
            }.width(100.percent)
        }
    }

    func scrollerEventFunction(): Unit {
        if (model.scrollLocation == 0 && needScroller) {
            needScroller = false
            model.scrollerEndYOffset = 0.0
        } else if (model.scrollLocation == 0 && needScroller) {
            needScroller = false
            model.scrollerEndYOffset = model.firstArriveBottomEdgeOffsetY
            model.scrollerEndState = true
            if (model.refreshState == 1 || model.refreshState == 2) {
                model.scroller.scrollEdge(Edge.Bottom)
            } else {
                model.scroller.scrollTo(xOffset: 0.0, yOffset: model.firstArriveBottomEdgeOffsetY)
            }
        }
    }

    //滚动结束，关闭刷新
    func closeHeaderRefresh(): Unit {
        model.initRefreshing = false
        model.headerHeight = 0.0
        model.refreshHeaderCallbackState = true
        model.refreshBottomCallbackState = false
        model.headerRefreshId?.cancel()
        model.headerRefreshId = Option<Timer>.None
    }

    func closeFooterRefresh(): Unit {
        model.initRefreshing = false
        model.refreshHeaderCallbackState = false
        model.refreshBottomCallbackState = true
        model.headerRefreshId?.cancel()
        model.headerRefreshId = Option<Timer>.None
    }

    // touch事件
    func touchEventFunction(event: TouchEvent): Unit {
        match (event.eventType) {
            case TouchType.Down => // 手指按下
                model.headerHeight = 1.0
                model.initScrollerYOffset = model.scroller.currentOffset().yOffset
                model.scrollToEdgeStatus = true
                // 记录按下的y坐标
                model.downY = event.touches[0].y
            case TouchType.Move => // 手指移动
                model.currentMouseX = event.touches[0].screenX
                model.downYOffset = event.touches[0].y - model.downY
                //记录拖拽方向
                this.model.dragDirection = if (this.model.downYOffset > 0.0) {
                    true
                } else {
                    false
                }
                if (this.model.dragDirection) {
                    if (this.model.refreshHeaderCallbackState && this.model.headerRefreshId == Option<Timer>.None) {
                        this.model.refreshHeaderCallbackState = false
                        this.model.refreshHeaderCallback()
                    }
                    dragDownDirection_Move(event)
                } else { // 尾部刷新
                    if (this.model.firstArriveBottomEdgeOffsetY == 0.0 || this.model.scrollLocation != 2) { //第一次进入，高度为默认高度0
                        this.headerIsVisibleLoadMore = false
                        this.footerIsVisibleLoadMore = false
                    } else {
                        if (abs(this.model.downYOffset) > (this.model.firstArriveBottomEdgeOffsetY - this.model.
                            initScrollerYOffset)) {
                            this.headerIsVisibleLoadMore = false
                            this.footerIsVisibleLoadMore = true
                        }
                    }
                    if (this.model.refreshBottomCallbackState) {
                        this.model.refreshBottomCallbackState = false
                        this.model.refreshBottomCallback()
                    }
                    this.dragUpDirection_Move(event)
                }
            case TouchType.Up => // 手指抬起
                model.downYOffset = event.touches[0].y - model.downY
                if (model.downYOffset > 0.0) {
                    dragDownDirection_UP(model.downYOffset)
                } else if (model.downYOffset < 0.0) {
                    dragUpDirection_UP(abs(model.downYOffset))
                }
            case TouchType.Cancel => return
            case TouchType.Unknown => return
            // HOVER_* 等扩展触摸类型不参与刷新手势。
            case _ => ()
        }
    }

    func dragDownDirection_Move(event: TouchEvent): Unit {
        match (model.refreshState) {
            case 0 => model.refreshState = 1
            case 1 =>
                let dragOffsetY = abs(event.touches[0].y - model.downY)
                if (dragOffsetY <= model.initHeaderHeight) {
                    model.headerHeight = dragOffsetY
                } else if (dragOffsetY > model.initHeaderHeight) { //下拉超过默认值
                    //下拉超出初始范围
                    model.headerHeight = model.initHeaderHeight + (pow(
                        event.touches[0].y - model.downY - model.initHeaderHeight, 0.8))
                }
                model.refreshState = 1
                if (model.downYOffset > model.initScrollerYOffset) {
                    headerIsVisibleLoadMore = true
                    footerIsVisibleLoadMore = false
                }
            case 2 => if ((event.touches[0].y - model.downY) > 0.0) { //刷新状态下拉
                model.headerHeight = model.initHeaderHeight + (pow(event.touches[0].y - model.downY, 0.8))
            }
            case _ => return
        }
    }

    func dragDownDirection_UP(downYOffsetParam: Float64): Unit {
        if (this.model.refreshState != 0) {
            if (this.model.refreshState == 1) {
                if (this.model.headerHeight < this.model.initHeaderHeight) { //未下滑到指定位置则不刷新(头部高度小于默认高度)
                    this.headerIsVisibleLoadMore = false //小于头部固定高度时，则隐藏头部
                    this.closeHeaderRefresh()
                    this.refreshClose()
                } else {
                    this.model.headerHeight = this.model.initHeaderHeight //重置头部高度
                    this.model.scroller.scrollEdge(Edge.Start) //刷新，滑动至头部
                    this.model.scrollerEndYOffset = 0.0
                    this.model.scrollerEndState = true
                    this.model.refreshState = 2 //更改为刷新态

                    if (this.model.refreshTimeOut == Option<Timer>.None) {
                        model.refreshTimeOut = Timer.once(model.refreshDuration) {=>
                            launch {
                                this.headerIsVisibleLoadMore = false
                                this.refreshClose()
                                this.closeHeaderRefresh() //关闭头部刷新效果
                                this.model.refreshTimeOut = Option<Timer>.None
                            }
                        }
                    }
                }
            } else if (this.model.refreshState == 2) {
                this.model.headerHeight = this.model.initHeaderHeight //重置头部高度
            }
        }
    }

    func dragUpDirection_Move(event: TouchEvent): Unit {
        let dragOffsetY = abs(event.touches[0].y - this.model.downY)
        if (this.model.footerHeight < this.model.initFooterHeight && this.model.refreshState != 2) {
            this.model.footerHeight = dragOffsetY
        } else {
            if (this.model.refreshState != 2 && (this.model.downY - event.touches[0].y) > 0.0 && dragOffsetY > this.
                model.initFooterHeight) { //非刷新状态上拉
                this.model.footerHeight = this.model.initFooterHeight + (pow(dragOffsetY - this.model.initFooterHeight,
                    0.8))
                this.model.refreshState = 1
            }
            if (this.model.refreshState == 2 && dragOffsetY > 0.0) { //刷新状态下拉
                this.model.footerHeight = this.model.initFooterHeight + (pow(dragOffsetY, 0.8))
            }
        }
    }

    func dragUpDirection_UP(downYOffsetParam: Float64): Unit {
        if (this.model.refreshState != 0) {
            if (this.model.refreshState == 1) {
                if (downYOffsetParam <= this.model.initFooterHeight / 2.0) { //未下滑到指定位置则不刷新
                    this.footerIsVisibleLoadMore = false //小于尾部固定高度时，则隐藏尾部
                    this.refreshClose()
                    this.closeFooterRefresh()
                } else {
                    this.model.footerHeight = this.model.initFooterHeight //重置尾部高度
                    this.model.refreshState = 2 //更改为刷新态
                    if (this.model.refreshTimeOut == Option<Timer>.None) {
                        model.refreshTimeOut = Timer.once(model.refreshDuration) {=>
                            launch {
                                this.footerIsVisibleLoadMore = false
                                this.refreshClose()
                                this.closeFooterRefresh()
                                this.model.refreshTimeOut = Option<Timer>.None
                            }
                        }
                    }
                }
            } else if (this.model.refreshState == 2) {
                this.model.footerHeight = this.model.initFooterHeight //重置尾部高度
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
