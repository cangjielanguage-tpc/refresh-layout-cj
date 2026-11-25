package smartrefresh.toprefresh

import ohos.state_macro_manage.*
import std.time.*
import std.sync.*
import std.math.{abs, pow}
import ohos.concurrency.launch

@Component
public class SmartRefreshForTaurus {
    @Link
    var model: SmartRefreshForTaurusModel
    @BuilderParam
    var header: () -> Unit
    @BuilderParam
    var mainContent: () -> Unit
    @State
    var needScroller: Bool = false
    @BuilderParam
    var footer: () -> Unit
    @State
    var headerIsVisibleLoadMore :Bool = true
    @State
    var footerIsVisibleLoadMore :Bool = false
    // 组件销毁后置为true，用于拦截已排队的launch任务，避免销毁后更新状态
    private var isDisposed: Bool = false

    protected override func aboutToAppear() {
        if (this.model.initRefreshing) {
            this.scrollerInit()
        }
    }

    protected override func aboutToDisappear(): Unit {
        isDisposed = true
        model.refreshTimeOut?.cancel()
        model.refreshTimeOut = Option<Timer>.None
    }

    func refreshClose() {
        this.needScroller = true
        this.model.refreshState = 0
    }

    func scrollerInit() {
        this.headerIsVisibleLoadMore = true
        this.model.headerHeight = this.model.initHeaderHeight
        this.model.refreshState = 2
        this.model.scroller.scrollTo(xOffset: 0.px, yOffset: 0.px, duration: 10.0, curve: Curve.Ease)
        this.model.refreshHeaderCallback()
        this.model.refreshTimeOut =  Timer.once(model.refreshDuration) {
            =>
            launch {
                if (isDisposed) {
                    return
                }
                this.headerIsVisibleLoadMore = false
                this.refreshClose()
                this.closeHeaderRefresh()
                this.model.refreshTimeOut = Option<Timer>.None
            }
        }
    }

    func scrollerEventFunction() {
        if (this.model.scrollLocation == 0 && this.needScroller) {
            this.closeHeaderRefresh()
            this.needScroller = false
            this.model.scrollerEndYOffset = 0.0
            this.model.scrollerEndState = true
            this.model.scroller.scrollTo(xOffset: 0, yOffset: 0, duration: model.toRefreshDuration, curve: Curve.Ease)
        } else if (this.model.scrollLocation == 2 && this.needScroller) {
            this.needScroller = false
            this.closeFooterRefresh()
            this.model.scrollerEndYOffset = this.model.firstArriveBottomEdgeOffsetY
            this.model.scrollerEndState = true
            this.model.scroller.scrollTo(xOffset: 0.0, yOffset: model.firstArriveBottomEdgeOffsetY, duration: model.toRefreshDuration, curve: Curve.Ease)
        }
    }

    func closeHeaderRefresh() {
        model.refreshHeaderCallbackState = true
        model.refreshBottomCallbackState = false
        model.headerRefreshId?.cancel()
        model.headerRefreshId = Option<Timer>.None
    }

    func closeFooterRefresh() {
        model.refreshHeaderCallbackState = false
        model.refreshBottomCallbackState = true
        model.bottomRefreshId?.cancel()
        model.bottomRefreshId = Option<Timer>.None
    }

    func touchEventFunction(event: TouchEvent) {
        match (event.eventType) {
            case TouchType.Down =>
                model.headerHeight = 10.0
                model.initScrollerYOffset = model.scroller.currentOffset().yOffset
                model.scrollToEdgeStatus = true
                // 记录按下的y坐标
                model.downY = event.touches[0].y
            case TouchType.Move =>
                model.currentMouseX = event.touches[0].screenX
                model.downYOffset = event.touches[0].y - model.downY
                if (model.downYOffset > 0.0) {
                	model.dragDirection = true
                } else {
                    model.dragDirection = false
                }
                if (model.dragDirection) {
                    if (model.downYOffset >= model.initScrollerYOffset) {
                        headerIsVisibleLoadMore = true
                        footerIsVisibleLoadMore = false
                    }
                    if (model.refreshHeaderCallbackState) {
                    	model.refreshHeaderCallbackState = false
                        model.refreshHeaderCallback()
                    }
                    dragDownDirection_Move(event)
                } else {
                    if (model.firstArriveBottomEdgeOffsetY == 0.0 || model.scrollLocation != 2) {
                        headerIsVisibleLoadMore = false
                        footerIsVisibleLoadMore = false
                    } else {
                    	if (abs(model.downYOffset) > (model.firstArriveBottomEdgeOffsetY - model.initScrollerYOffset)) {
                            headerIsVisibleLoadMore = false
                            footerIsVisibleLoadMore = true
                    	}
                    }
                    if (model.refreshBottomCallbackState) {
                    	this.model.refreshBottomCallbackState = false
                        this.model.refreshBottomCallback()
                    }
                    dragUpDirection_Move(event)
                }
            case TouchType.Up =>
                model.downYOffset = event.touches[0].y - model.downY
                if (model.downYOffset > 0.0) {
                    dragDownDirection_UP(model.downYOffset)
                } else if (model.downYOffset < 0.0) {
                	dragUpDirection_UP(abs(model.downYOffset))
                }
            case _ =>
                headerIsVisibleLoadMore = headerIsVisibleLoadMore
        }
    }

    func dragUpDirection_Move(event: TouchEvent) {
        var dragOffsetY = abs(event.touches[0].y - model.downY)
        if (model.footerHeight < model.initFooterHeight && model.refreshState != 2) {
            model.footerHeight = dragOffsetY
        } else {
            if (model.refreshState != 2 && model.downY - event.touches[0].y > 0.0 && dragOffsetY > model.initFooterHeight) {
                model.footerHeight = model.initFooterHeight + pow(dragOffsetY - model.initFooterHeight, 0.8)
                model.refreshState = 1
            }
            if (model.refreshState == 2 && dragOffsetY > 0.0) {
            	model.footerHeight = model.initFooterHeight + pow(dragOffsetY, 0.8)
            }
        }
    }

    func dragUpDirection_UP(downYOffsetParam: Float64) {
        if (model.refreshState != 0) {
            if (model.refreshState == 1) {
                if (downYOffsetParam <= model.initFooterHeight / 2.0) {
                    footerIsVisibleLoadMore = false
                    refreshClose()
                    closeFooterRefresh()
                } else if (!model.dragArriveBottomEdgeState) {
                    model.footerHeight = model.initFooterHeight
                    model.scroller.scrollTo(
                        xOffset: 0.0,
                        yOffset: model.firstArriveBottomEdgeOffsetY + model.tempTitleHeight,
                        duration: 250.0,
                        curve: Curve.Ease
                    )
                    model.scrollerEndYOffset = model.firstArriveBottomEdgeOffsetY + model.tempTitleHeight
                    model.scrollerEndState = true
                    model.refreshState = 2
                    if (model.refreshTimeOut == Option<Timer>.None) {
                        model.refreshTimeOut = Timer.once(model.refreshDuration) {
                            =>
                            launch {
                                if (isDisposed) {
                                    return
                                }
                                footerIsVisibleLoadMore = false
                                refreshClose()
                                closeFooterRefresh()
                                model.refreshTimeOut = Option<Timer>.None
                            }
                        }
                    }
                }
            } else if (model.refreshState == 2) {
                model.footerHeight = model.initFooterHeight
            }
        }
    }

    func dragDownDirection_Move(event: TouchEvent) {
        match (model.refreshState) {
        	case 0 =>
                model.refreshState = 1
        	case 1 =>
                var dragOffsetY = abs(event.touches[0].y - model.downY)
                if (model.headerHeight <= model.initHeaderHeight) {
                    model.headerHeight = dragOffsetY
                }
                if ((event.touches[0].y - model.downY) > model.initHeaderHeight) {
                    model.headerHeight = model.initHeaderHeight + pow(event.touches[0].y - model.downY - model.initHeaderHeight, 0.8)
                }
                model.refreshState = 1
        	case 2 =>
                if ((event.touches[0].y - model.downY) > 0.0) {
                    model.headerHeight = model.initHeaderHeight + pow(event.touches[0].y - model.downY, 0.8)
                }
            case _ =>
                headerIsVisibleLoadMore = headerIsVisibleLoadMore
        }
    }

    func dragDownDirection_UP(downYOffset: Float64) {
        if (this.model.refreshState != 0) {
            if (this.model.refreshState == 1) {
                if (model.headerHeight < model.initHeaderHeight) {
                	headerIsVisibleLoadMore = false
                    refreshClose()
                } else {
                	model.headerHeight = model.initHeaderHeight
                    model.scroller.scrollEdge(Edge.Start)
                    model.scrollerEndYOffset = 0.0
                    model.scrollerEndState = true
                    model.refreshState = 2
                    if (this.model.refreshTimeOut == Option<Timer>.None) {
                        model.refreshTimeOut = Timer.once(model.refreshDuration) {
                            =>
                            launch {
                                if (isDisposed) {
                                    return
                                }
                                headerIsVisibleLoadMore = false
                                refreshClose()
                                closeHeaderRefresh()
                                model.refreshTimeOut = Option<Timer>.None
                            }
                        }
                    }
                }
            } else if (model.refreshState == 2) {
            	model.headerHeight = model.initHeaderHeight
            }
        }
    }

    func getVisibility(Visible: Bool) {
        if (Visible) {
            return Visibility.Visible
        }
        return Visibility.None
    }

    func build() {
        Column() {
            Stack(Alignment.Top) {
                Scroll(model.scroller) {
                    Column() {
                        if (model.expand) {
                        	Flex(FlexParams(alignItems: ItemAlign.End)) {
                                Text(model.titleName)
                                    .width(100.percent)
                                    .fontColor(model.accentColor)
                                    .padding(30)
                                    .fontSize(55)
                        	}
                            .height(model.tempTitleHeight)
                            .backgroundColor(model.backgroundColor)
                        }
                        if (needScroller) {
                        	Text("0").visibility(Visibility.None)
                        } else {
                            Text("1").visibility(Visibility.None)
                        }
                        if (model.headerIsRefresh) {
                            if (model.fixedContent && !model.flyRefreshHeaderIsShow) {
                                Flex() {
                                    header()
                                }
                                .height(model.headerHeight)
                                .zIndex(model.zHeaderIndex)
                                .backgroundColor(model.getBackgroundShadowColor())
                                .visibility(getVisibility(headerIsVisibleLoadMore))
                            }
                        }
                        Flex() {
                            mainContent()
                        }.zIndex(model.zMainIndex)
                        if (model.footerIsRefresh) {
                        	Flex() {
                                footer()
                        	}
                            .height(model.footerHeight)
                            .zIndex(model.zFooterIndex)
                            .backgroundColor(model.getBackgroundShadowColor())
                            .visibility(getVisibility(footerIsVisibleLoadMore))
                        }
                    }.width(100.percent)
                }
                .scrollable(ScrollDirection.Vertical)
                .scrollBar(BarState.On)
                .onScrollEdge(
                    { edge => match (edge) {
                        case Edge.Top =>
                            model.refreshHeaderCallbackState = true
                            model.refreshBottomCallbackState = false
                            model.scrollLocation = 0
                        case Edge.Bottom =>
                            if (model.dragArriveBottomEdgeState) {
                                model.dragArriveBottomEdgeState = false
                                model.refreshBottomCallbackState = true
                                model.refreshHeaderCallbackState = false
                                model.firstArriveBottomEdgeOffsetY = (model.scroller.currentOffset().yOffset + model.tempTitleHeight)
                            }
                            model.scrollLocation = 2
                        case _ => ()
                    }
                })
                .onScroll({ offset =>
                    if (model.fixedContent != model.oldFixedContent) {
                        needScroller = true
                        model.oldFixedContent = model.fixedContent
                    }
                    model.latestYOffset = model.scroller.currentOffset().yOffset
                })
                .onScrollEnd({ =>
                    if (model.scrollerEndState) {
                        model.scrollerEndState = false
                        model.scroller.scrollTo(
                            xOffset: 0.0,
                            yOffset: model.scrollerEndYOffset,
                            duration: 10.0,
                            curve: Curve.Ease
                        )
                    }
                })
                .onTouch({event => touchEventFunction(event)})
            }
        }
    }
}

@Observed
public class SmartRefreshForTaurusModel {
    @Publish var scroller: Scroller = Scroller()
    @Publish public var headerHeight: Float64 = 1.0
    public var initHeaderHeight: Float64 = 210.0

    @Publish var downY: Float64= 0.0
    @Publish var currentMouseX: Float64 = 0.0
    @Publish var scrollLocation: Int64 = 0
    @Publish var refreshDuration: Duration = 5000 * Duration.millisecond
    @Publish public var toRefreshDuration: Float64 = 250.0
    @Publish var refreshTimeOut: ?Timer = Option<Timer>.None
    @Publish var initRefreshing: Bool = true
    @Publish var latestYOffset: Float64 = 0.0
    @Publish public var refreshState: Int64 = 0
    @Publish var zHeaderIndex: Int32 = 2
    @Publish var zMainIndex: Int32 = 2
    @Publish var zFooterIndex: Int32 = 2
    @Publish public var backgroundColor: Color = Color.GRAY
    @Publish var lastRefreshTime: DateTime = DateTime.now()
    var refreshCallback: () -> Unit = {
        =>
    }
    @Publish var refreshHeaderCallback: () -> Unit = {
        =>
    }
    @Publish var refreshHeaderCallbackState: Bool = true
    @Publish var refreshBottomCallback: () -> Unit = {
        =>
    }
    @Publish var refreshBottomCallbackState: Bool = false

    @Publish var downYOffset: Float64 = 0.0
    @Publish var fixedContent: Bool = true
    @Publish var oldFixedContent: Bool = true

    @Publish var timeShowState: Bool = true
    @Publish public var headerRefreshId: ?Timer = Option<Timer>.None
    @Publish public var bottomRefreshId: ?Timer = Option<Timer>.None
    @Publish var backgroundShadowColor: Color = Color.GRAY

    @Publish public var footerHeight: Float64 = 210.0
    @Publish var initFooterHeight: Float64 = 210.0
    @Publish var firstArriveBottomEdgeOffsetY: Float64 = 0.0
    @Publish var dragArriveBottomEdgeState: Bool = true
    @Publish var dragDirection: Bool = true
    @Publish var scrollToEdgeStatus: Bool = false
    @Publish var initScrollerYOffset: Float64 = 0.0
    @Publish var tempTitleHeight: Float64 = this.initHeaderHeight
    @Publish var tempDownY: Int64 = -1
    @Publish var titleName: String = ''
    @Publish var expand: Bool = false
    @Publish var flyRefreshHeaderIsShow: Bool = false
    @Publish var scrollerEndYOffset: Float64 = 0.0
    @Publish var scrollerEndState: Bool = false

    @Publish var refreshPosition: Int64 = 0
    @Publish var headerIsRefresh: Bool = true
    @Publish var footerIsRefresh: Bool = true
    @Publish var accentColor: Color = Color.WHITE

    func setAccentColor(accentColor: Color) : SmartRefreshForTaurusModel {
      this.accentColor = accentColor
      return this
    }

    func getDownYOffset() : Float64 {
      return this.downYOffset
    }

    public func setExpand(expand: Bool) : SmartRefreshForTaurusModel {
      this.expand = expand
      return this
    }

    public func setTitleName(titleName: String) {
      this.titleName = titleName
      return this
    }

    func setZHeaderIndex(zHeaderIndex: Int32): SmartRefreshForTaurusModel {
      this.zHeaderIndex = zHeaderIndex;
      return this;
    }

    public func setZFooterHeight(zFooterIndex: Int32): SmartRefreshForTaurusModel {
      this.zFooterIndex = zFooterIndex;
      return this;
    }

    func setZMainIndex(zMainIndex: Int32): SmartRefreshForTaurusModel {
      this.zMainIndex = zMainIndex;
      return this;
    }

    func setFooterHeight(footerHeight: Float64): SmartRefreshForTaurusModel {
      this.footerHeight = footerHeight;
      return this;
    }

    func setCurrentMouseX(currentMouseX: Float64): SmartRefreshForTaurusModel {
      this.currentMouseX = currentMouseX;
      return this;
    }

    func getCurrentMouseX(): Float64 {
      return this.currentMouseX;
    }

    func getBackgroundShadowColor(): Color {
      return this.backgroundShadowColor
    }

    func setBackgroundShadowColor(backgroundShadowColor: Color): SmartRefreshForTaurusModel {
      this.backgroundShadowColor = backgroundShadowColor
      return this
    }

    func getHeaderRefreshId(): ?Timer {
      return this.headerRefreshId
    }

    func setHeaderRefreshId(headerRefreshId: Timer): SmartRefreshForTaurusModel {
      this.headerRefreshId = headerRefreshId
      return this
    }

    func getTimeShowState(): Bool {
      return this.timeShowState
    }

    func setTimeShowState(timeShowState: Bool): SmartRefreshForTaurusModel {
      this.timeShowState = timeShowState
      return this
    }

    func getRefreshPosition(): Int64 {
      return this.refreshPosition
    }

    func setRefreshPosition(refreshPosition: Int64): SmartRefreshForTaurusModel {
      this.refreshPosition = refreshPosition
      if(this.refreshPosition == 0) {
        this.headerIsRefresh = true
        this.footerIsRefresh = false
      }
      if(this.refreshPosition == 1) {
        this.headerIsRefresh = false
        this.footerIsRefresh = true
      }
      if(this.refreshPosition == 2) {
        this.headerIsRefresh = true
        this.footerIsRefresh = true
      }
      return this
    }

    func getFixedContent(): Bool {
      return this.fixedContent
    }

    func setFixedContent(fixedContent: Bool): SmartRefreshForTaurusModel {

      this.fixedContent = fixedContent
      return this
    }

    public func getOffset(): Float64{
      if (this.headerHeight > this.initHeaderHeight) {
        return this.headerHeight / this.initHeaderHeight
      } else {
        return (this.headerHeight - this.latestYOffset) / this.initHeaderHeight
      }
    }

    func getLastRefreshTime(): DateTime{
      return this.lastRefreshTime
    }

    public func setBackgroundColor(color: Color): SmartRefreshForTaurusModel {
      this.backgroundColor = color
      return this
    }

    func setRefreshCallback(callback: () -> Unit): SmartRefreshForTaurusModel {
      this.refreshHeaderCallback = callback
      return this
    }

    func setRefreshHeaderCallback(callback: () -> Unit): SmartRefreshForTaurusModel {
      this.refreshHeaderCallback = callback
      return this
    }

    public func setRefreshBottomCallback(callback: () -> Unit): SmartRefreshForTaurusModel {
      this.refreshBottomCallback = callback
      return this
    }

    func getBackgroundColor(): Color {
      return this.backgroundColor
    }

    func setNoInit(initRefreshing: Bool): SmartRefreshForTaurusModel {
      this.initRefreshing = initRefreshing
      return this
    }

    func setToRefreshDuration(toRefreshDuration: Float64): SmartRefreshForTaurusModel {
      this.toRefreshDuration = toRefreshDuration
      return this
    }

    func getToRefreshDuration(): Float64 {
      return this.toRefreshDuration
    }

    func setRefreshDuration(refreshDuration: Duration): SmartRefreshForTaurusModel {
      this.refreshDuration = refreshDuration
      return this
    }

    func getRefreshDuration(): Duration {
      return this.refreshDuration
    }

    public func setInitFooterHeight(initFooterHeight: Float64): SmartRefreshForTaurusModel {
      this.initFooterHeight = initFooterHeight
      return this
    }

    func getInitFooterHeight(): Float64 {
      return this.initFooterHeight
    }

    func setInitHeaderHeight(initHeaderHeight: Float64): SmartRefreshForTaurusModel {
      this.initHeaderHeight = initHeaderHeight
      return this
    }

    func getInitHeaderHeight(): Float64 {
      return this.initHeaderHeight
    }

    func setHeaderHeight(headerHeight: Float64): SmartRefreshForTaurusModel{
      this.headerHeight = headerHeight
      return this
    }

    func getHeaderHeight(): Float64{
      return this.headerHeight
    }
}
