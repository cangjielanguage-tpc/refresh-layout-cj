/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2025. All rights reserved.
 */
package refreshlayout.base

import ohos.state_macro_manage.*

@Component
public class BaseLayout {
    @Link // 控制器
    var model: BaseModel

    @BuilderParam // 头部布局
    var header: () -> Unit
    @BuilderParam // 内容布局
    var mainContent: () -> Unit
    @BuilderParam // 尾部布局
    var footer: () -> Unit

    @State // 头部布局是否显示 - true:显示布局，false：不显示布局
    var headerIsVisibleLoadMore: Bool = false
    @State // 尾部布局是否显示 - true:显示布局，false：不显示布局
    var footerIsVisibleLoadMore: Bool = false

    @State // 头部布局贝塞尔曲线绘制 - true:可以绘制，false：不可以绘制
    var isHeader: Bool = true
    @State // 尾部布局贝塞尔曲线绘制 - true:可以绘制，false：不可以绘制
    var isFooter: Bool = true

    var fristY: Float64 = 0.0 // 上次滑动偏移量
    var secondY: Float64 = 0.0 // 这次滑动偏移量

    var fristDragDirection: Bool = true // 上次滑动的滑动方向 - true:下拉，false:上拉
    var secondDragDirection: Bool = false // 这次滑动的滑动方向 - true:下拉，false:上拉

    var fristIsTop: Bool = false // 上次滑动前是否到达顶部
    var secondIsTop: Bool = false // 这次滑动后是否到达顶部

    var fristIsEnd: Bool = false // 上次滑动前是否到达底部
    var secondIsEnd: Bool = false // 这次滑动后是否到达底部

    var topDownY: Float64 = 0.0 // 需要一直刷新的顶部偏移量，到顶部时不刷新
    var endDownY: Float64 = 0.0 // 需要一直刷新的底部偏移量，到底部时不刷新

    var currentYOffset: Float64 = 0.0 // 每次滑动的竖直方向布局滑动偏移量 - 实时刷新

    protected override func aboutToAppear() {
        // 设置回调
        model.setHeaderDrawStopFunc({
            => refreshClose()
        })
        model.setFooterDrawStopFunc({
            => refreshClose()
        })
        if (model.initRefreshing) { //初始化刷新  头部允许刷新
            scrollerInit()
        }
    }

    func scrollerInit(): Unit {
        headerIsVisibleLoadMore = true // 头部布局显示
        if (isHeader) {
            isHeader = false // 不可以绘制
            model.headerDrawStartFunc() // 调用头部绘制方法
        }
        model.headerHeight = model.initHeaderHeight // 头部布局高度设置成默认头部高度
        model.refreshState = REFRESHING // 刷新状态更新 - 刷新中

        // 设置头部数据获取结束调用方法
        model.headerDataCallback({
            => model.refreshState = REFRESH_FINISH
        })
    }

    func build() {
        Column() {
            if (model.showTitle) {
                Text(model.titleName)
                    .width(100.percent)
                    .fontColor(model.titleTextColor)
                    .fontSize(model.titleTextSize)
                    .align(Alignment.Center)
                    .height(model.titleHeight)
                    .backgroundColor(model.titleBackgroundColor)
                    .textAlign(TextAlign.Center)
            }
            Column() {
                Stack(Alignment.Top) {
                    if (model.fixedContent) {
                        Flex() {
                            header()
                        }
                        .height(model.headerHeight)
                        .backgroundColor(model.getBackgroundColor())
                        .visibility(funcIsVisible(headerIsVisibleLoadMore))
                        .zIndex(10)
                        .key("header_view1")
                        .zIndex(2)
                    }
                    Scroll(model.scroller) {
                        Column() {
                            if (!model.fixedContent) {
                                Flex() {
                                    header()
                                }
                                    .height(model.headerHeight)
                                    .backgroundColor(model.getBackgroundColor())
                                    .visibility(funcIsVisible(headerIsVisibleLoadMore))
                                    .key("header_view2")
                                .zIndex(2)
                            }
                            Flex() {
                                mainContent()
                            }.zIndex(1)
                            Flex(FlexParams(alignItems: ItemAlign.Center, justifyContent: FlexAlign.Center)) {
                                footer()
                            }
                                .height(model.footerHeight)
                                .backgroundColor(model.backgroundColor)
                                .visibility(funcIsVisible(footerIsVisibleLoadMore))
                                .key("footer_view")
                            if (model.showTitle) {
                                Text("")
                                .width(100.percent)
                                .height(model.titleHeight)
                            }
                        }
                    }
                    .scrollable(ScrollDirection.Vertical)
                    .scrollBar(BarState.Off)
                    .zIndex(4)
                    .onTouch({event => touchEventFunction(event)})
                }
            }.width(100.percent)
        }
    }

    /**
     * 刷新结束，重置数据状态
     */
    func refreshClose() {
        launch {
            model.refreshState = NONE_REFRESH // 刷新状态更新 - 初始状态未刷新
            model.headerHeight = 0.0 // 头部实际高度置为0
            headerIsVisibleLoadMore = false // 头部布局隐藏
            isHeader = true // 头部布局贝塞尔曲线可以绘制
            model.footerHeight = 0.0 // 尾部实际高度置为0
            footerIsVisibleLoadMore = false // 尾部布局隐藏
            isFooter = true // 尾部布局贝塞尔曲线可以绘制
        }
    }

    /**
     * touch事件
     */
    func touchEventFunction(event: TouchEvent): Unit {
        currentYOffset = model
            .scroller
            .currentOffset()
            .yOffset // 每次滑动的竖直方向布局滑动偏移量 - 实时刷新

        model.latestYOffset = currentYOffset
        match (event.eventType) {
            case TouchType.Down =>
                // 手指按下
                touchTypeDown(event)
            case TouchType.Move =>
                // 手指移动
                touchTypeMove(event)
            case TouchType.Up =>
                // 手指抬起
                touchTypeUp(event)
            case TouchType.Cancel => ()
            case TouchType.Unknown => ()
            case _ => ()
        }
    }

    /**
     * 手指按下
     */
    func touchTypeDown(event: TouchEvent) {
        //        fristUpY = event.touches[0].y // 第一次按下记录的偏移量
        fristY = event.touches[0].y // 每次滑动前移动偏移量
        topDownY = event.touches[0].y // 需要一直刷新的顶部偏移量，到顶部时不刷新
        endDownY = event.touches[0].y // 需要一直刷新的底部偏移量，到底部时不刷新
    }

    /**
     * 手指移动
     */
    func touchTypeMove(event: TouchEvent) {
        if (model.refreshState == REFRESHING || model.refreshState == REFRESH_FINISH) {
            // 正在刷新，直接返回不做任何操作
            return
        }
        let componentInfoFooter: ComponentInfo = ComponentUtils.getRectangleById("footer_view") // 底部布局大小、位置、平移缩放旋转及仿射矩阵属性信息
        var heightFooter: Float64 = model.footerHeight
        var heightHeader: Float64 = model.headerHeight

        // 顶部布局大小、位置、平移缩放旋转及仿射矩阵属性信息
        let componentInfoHeader: ComponentInfo = if (model.fixedContent) {
            ComponentUtils.getRectangleById("header_view1")
        } else {
            ComponentUtils.getRectangleById("header_view2")
        }
        let localOffsetYFooter: Float64 = px2vp(Float64(componentInfoFooter
            .localOffset
            .y).px)
            .getOrThrow()
            .value // 底部布局相对于父组件竖直偏移量
        let localOffsetYHeader: Float64 = px2vp(Float64(componentInfoHeader
            .localOffset
            .y).px)
            .getOrThrow()
            .value // 顶部布局相对于父组件竖直偏移量
        let heightFooter1: Float64 = px2vp(Float64(componentInfoFooter
            .size
            .height).px)
            .getOrThrow()
            .value // 底部布局高度
        let heightHeader1: Float64 = px2vp(Float64(componentInfoHeader
            .size
            .height).px)
            .getOrThrow()
            .value // 顶部布局高度
        if (heightHeader1 != 0.0 || heightHeader != 0.1) {
            heightHeader = heightHeader1
        }
        if (heightFooter > 0.0) {
            // 底部布局出来的状态
        }
        if (heightHeader > 0.0) {
            // 头部布局出来的状态
        }
        // 判断是都滑动到顶部边界
        secondIsTop = if (currentYOffset == 0.0) {
            true
        } else {
            false
        }
        secondIsEnd = model
            .scroller
            .isAtEnd() // 判断是否滑动到底部边界
        secondY = event.touches[0].y // 每次滑动后移动偏移量

        var h: Float64 = abs(secondY - fristY) // 两次滑动偏移量

        // 本次滑动的方向
        secondDragDirection = if ((secondY - fristY) > 0.0) {
            true
        } else {
            false
        }
        if (!secondIsEnd) {
            if (heightFooter > 0.0) {
                // 底部布局高度大于0
                secondIsEnd = true
            }
        }
        fristY = secondY // 重置移动偏移量数据
        fristIsTop = secondIsTop // 重置是否到顶部数据
        fristIsEnd = secondIsEnd // 重置是否到底部数据
        fristDragDirection = secondDragDirection // 重置拉动方向数据
        model.refreshState = TO_REFRESH // 状态置为拖动状态

        if (secondDragDirection) {
            // 下拉
            if (heightFooter <= 0.0 && !secondIsEnd) {
                // 未出现底部布局的下拉
                if (heightHeader > 0.0 && secondIsTop) {
                    // 顶部布局高度大于0，并且在顶部 - 顶部布局出来了并且持续下拉
                    model.dragOffsetY = abs(secondY - topDownY)
                    if (model.dragOffsetY <= model.initHeaderHeight) {
                        model.headerHeight = model.dragOffsetY
                    } else {
                        model.headerHeight = model.initHeaderHeight + pow(model.dragOffsetY - model.initHeaderHeight,
                            0.8)
                    }
                    if (isHeader) {
                        isHeader = false // 不可以绘制
                        model.headerDrawStartFunc() // 调用头部绘制
                    }
                } else if (heightHeader <= 0.0 && secondIsTop) {
                    // 顶部布局高度小于等于0，并且在顶部 - 顶部布局刚出边界
                    topDownY = secondY
                    headerIsVisibleLoadMore = true // 显示顶部布局
                    model.headerHeight = 0.1
                } else if (heightHeader <= 0.0 && !secondIsTop) {
                    // 顶部布局高度小于等于0，并且不在顶部 - 顶部布局未出现并且持续下拉
                    topDownY = secondY
                } else if (heightHeader > 0.0 && !secondIsTop) {
                    // 顶部布局高度小于等于大于0，并且不在顶部 - 错误状态
                    model.headerHeight = 0.0 // 重置顶部高度
                    headerIsVisibleLoadMore = false // 隐藏顶部布局
                    topDownY = secondY
                }
            } else {
                // 出现底部布局的下拉
                model.footerHeight = if ((model.footerHeight - h) >= 0.0) {
                    model.footerHeight - h
                } else {
                    0.0
                }
            }
        } else {
            // 上拉
            if (heightHeader <= 0.0 && !secondIsTop) {
                // 未出现顶部布局的上拉
                if (heightFooter > 0.0 && secondIsEnd) {
                    // 底部布局高度大于0，并且在底部 - 底部布局出来了并且持续上拉
                    model.dragOffsetY = abs(secondY - endDownY)
                    if (model.dragOffsetY <= model.initFooterHeight) {
                        model.footerHeight = model.dragOffsetY
                    } else {
                        model.footerHeight = model.initFooterHeight + pow(model.dragOffsetY - model.initFooterHeight,
                            0.8)
                    }
                    if (isFooter) {
                        isFooter = false // 不可以绘制
                        model.footerDrawStartFunc() // 调用尾部绘制
                    }
                } else if (heightFooter <= 0.0 && secondIsEnd) {
                    // 底部布局高度小于等于0，并且在底部 - 底部布局刚出边界
                    endDownY = secondY
                    footerIsVisibleLoadMore = true // 显示底部布局
                    model.footerHeight = 0.1
                } else if (heightFooter <= 0.0 && !secondIsEnd) {
                    // 底部布局高度小于等于0，并且不在底部 - 底部布局未出现并且持续上拉
                    endDownY = secondY
                } else if (heightFooter > 0.0 && !secondIsEnd) {
                    // 底部布局高度小于等于0，并且不在底部 - 错误状态
                    model.footerHeight = 0.0 // 重置底部高度
                    footerIsVisibleLoadMore = false // 隐藏底部布局
                    endDownY = secondY
                }
            } else {
                // 出现顶部布局的上拉
                model.headerHeight = if ((model.headerHeight - h) >= 0.0) {
                    model.headerHeight - h
                } else {
                    0.0
                }
            }
        }
    }

    /**
     * 手指抬起
     */
    func touchTypeUp(event: TouchEvent) {
        if (model.refreshState == TO_REFRESH) {
            if (model.headerHeight < model.initHeaderHeight && model.footerHeight < model.initFooterHeight) {
                // 未滑动到指定位置
                refreshClose()
            } else if (model.headerHeight >= model.initHeaderHeight && model.footerHeight < model.initFooterHeight) {
                // 顶部刷新
                model.headerHeight = model.initHeaderHeight // 重置头部高度
                model
                    .scroller
                    .scrollEdge(Edge.Top)
                model.refreshState = REFRESHING // 更改为刷新态
                headerIsVisibleLoadMore = true // 头部布局是否显示 - true:显示布局，false：不显示布局
                footerIsVisibleLoadMore = false // 尾部布局是否显示 - true:显示布局，false：不显示布局

                // 头部布局开始刷新
                model.headerDataCallback({
                    => model.refreshState = REFRESH_FINISH
                })
            } else if (model.headerHeight < model.initHeaderHeight && model.footerHeight >= model.initFooterHeight) {
                // 底部刷新
                if (!model.isIncludePullUp) {
                	refreshClose()
                    return
                }
                model.footerHeight = model.initFooterHeight // 重置尾部高度
                model
                    .scroller
                    .scrollEdge(Edge.Bottom)
                model.refreshState = REFRESHING // 更改为刷新态
                headerIsVisibleLoadMore = false // 头部布局是否显示 - true:显示布局，false：不显示布局
                footerIsVisibleLoadMore = true // 尾部布局是否显示 - true:显示布局，false：不显示布局

                // 尾部布局开始刷新
                model.footerDataCallback({
                    =>
                    //                    model.refreshState = REFRESHING
                    launch {
                        model.refreshState = REFRESH_FINISH
                    }
                })
            } else if (model.headerHeight >= model.initHeaderHeight && model.footerHeight >= model.initFooterHeight) {
                // 错误状态
                refreshClose()
            }
        }
    }
}

@Observed
public class BaseModel {
    // 可滚动容器组件的控制器
    var scroller: Scroller = Scroller()

    // 是否有上拉页面
    var isIncludePullUp: Bool = true

    @Publish // 第一次进入页面是否下拉刷新，默认刷新
    var initRefreshing: Bool = true
    @Publish // 下拉头部布局是否跟随移动，默认跟随移动
    var fixedContent: Bool = false

    @Publish // 刷新状态
    var refreshState: RefreshStateEnum = NONE_REFRESH
    @Publish // 判断是否需要下拉刷新和上拉加载
    var refreshPosition: RefreshPositionEnum = RefreshPositionEnum.TOP_AND_BOTTOM

    @Publish // 下拉头部布局默认高度
    var initHeaderHeight: Float64 = 200.0
    @Publish // 实际头部高度
    var headerHeight: Float64 = 0.0
    @Publish // 上拉底部布局高度
    var initFooterHeight: Float64 = 200.0
    @Publish // 实际底部高度
    var footerHeight: Float64 = 0.0

    @Publish // 是否显示标题,默认不显示
    var showTitle: Bool = false
    @Publish // 标题内容
    var titleName: String = ""
    @Publish // 标题高度。默认50vp
    var titleHeight: Float64 = 50.0
    @Publish // 标题背景颜色。默认灰色
    var titleBackgroundColor: Color = Color.GRAY
    @Publish // 标题文字颜色。默认白色
    var titleTextColor: Color = Color.WHITE
    @Publish // 标题文字大小。默认16
    var titleTextSize: Float64 = 16.0

    @Publish // 刷新头部和尾部的背景色-贝塞尔曲线包含的部分
    var backgroundColor: Color = Color.GRAY
    @Publish // 刷新头部和尾部进度条颜色-贝塞尔曲线更底层的部分，一般设置的和头部组件/主体组件背景相同验证
    var backgroundShadowColor: Color = Color.GRAY

    @Publish // 获取下拉中鼠标的Y轴坐标
    var currentMouseY: Float64 = 0.0
    @Publish // 获取下拉中鼠标的X轴坐标
    var currentMouseX: Float64 = 0.0

    // TODO：这个值应该各个子组件自己设置为固定值，不需要外部设置时长，同时要尽量设置的短
    // 刷新完成后停留时间，用于完成结束动画
    var refreshFinishStopDuration: Duration = 500 * Duration.millisecond

    var headerDrawStartFunc: () -> Unit = {
        =>
    } // 下拉刷新时的回调，头部组件触发使用

    var footerDrawStartFunc: () -> Unit = {
        =>
    } // 上拉加载时的回调，尾部组件触发使用

    var headerDataCallback: (() -> Unit) -> Unit = {
        getDateFinishCallback: () -> Unit => ()
    } // 用户设置数据获取方法，下拉刷新触发时会调用，数据获取完毕，调用getDateFinishCallback方法通知头部组件结束

    var footerDataCallback: (() -> Unit) -> Unit = {
        getDateFinishCallback: () -> Unit => ()
    } // 用户设置数据获取方法，上拉加载触发时会调用，数据获取完毕，调用getDateFinishCallback方法通知尾部组件结束

    var headerDrawStopFunc: () -> Unit = {
        =>
    } // 下拉刷新结束时的回调，头部组件触发使用

    var footerDrawStopFunc: () -> Unit = {
        =>
    } // 上拉加载结束时的回调，尾部组件触发使用

    /**
     * 设置是否在进入界面后自动触发一次刷新
     *
     * @param initRefreshing 是否在进入界面后自动触发一次刷新 true: 刷新 false: 不刷新
     *
     * @return BaseModel 当前BaseModel对象
     */
    public func setInitRefreshing(initRefreshing: Bool): BaseModel {
        this.initRefreshing = initRefreshing
        return this
    }

    /**
     * 设置下拉头部布局是否跟随移动
     *
     * @param fixedContent 下拉头部布局是否跟随移动
     * @return BaseModel 当前对象
     */
    public func setFixedContent(fixedContent: Bool): BaseModel {
        this.fixedContent = fixedContent
        return this
    }

    /**
     * 设置头部组件的默认高度，单位为px，拉动超出此高度时会触发下拉刷新
     *
     * @param initHeaderHeight 默认高度
     *
     * @return BaseModel 当前BaseModel对象
     */
    public func setInitHeaderHeight(initHeaderHeight: Float64): BaseModel {
        this.initHeaderHeight = initHeaderHeight
        return this
    }

    /**
     * 设置尾部组件的默认高度，单位为px
     *
     * @param initFooterHeight 默认高度
     *
     * @return BaseModel 当前BaseModel对象
     */
    public func setInitFooterHeight(initFooterHeight: Float64): BaseModel {
        this.initFooterHeight = initFooterHeight
        return this
    }

    /**
     * 选择下拉刷新和上拉加载模式
     *
     * @param refreshPosition 是否需要下拉刷新和上拉加载 TOP只有下拉刷新 BOTTOM只有上拉加载 TOP_AND_BOTTOM上拉和下拉都有
     * @return SmartRefreshSecondModel 当前对象
     */
    public func setRefreshPosition(refreshPosition: RefreshPositionEnum): BaseModel {
        this.refreshPosition = refreshPosition
        return this
    }

    /**
     * 设置是否显示标题
     *
     * @param showTitle 是否显示标题
     * @return BaseModel 当前对象
     */
    public func setShowTitle(showTitle: Bool): BaseModel {
        this.showTitle = showTitle
        return this
    }

    /**
     * 设置标题内容
     *
     * @param titleName 标题内容
     * @return BaseModel 当前对象
     */
    public func setTitleName(titleName: String): BaseModel {
        this.titleName = titleName
        return this
    }

    /**
     * 设置标题高度，单位vp
     *
     * @param titleHeight 标题高度
     * @return BaseModel 当前对象
     */
    public func setTitleHeight(titleHeight: Float64): BaseModel {
        this.titleHeight = titleHeight
        return this
    }

    /**
     * 设置标题背景颜色
     *
     * @param titleBackgroundColor 标题背景颜色
     * @return BaseModel 当前对象
     */
    public func setTitleBackgroundColor(titleBackgroundColor: Color): BaseModel {
        this.titleBackgroundColor = titleBackgroundColor
        return this
    }

    /**
     * 设置标题文字颜色
     *
     * @param titleTextColor 标题文字颜色
     * @return BaseModel 当前对象
     */
    public func setTitleTextColor(titleTextColor: Color): BaseModel {
        this.titleTextColor = titleTextColor
        return this
    }

    /**
     * 设置标题文字大小
     *
     * @param titleTextSize 标题文字大小
     * @return BaseModel 当前对象
     */
    public func setTitleTextSize(titleTextSize: Float64): BaseModel {
        this.titleTextSize = titleTextSize
        return this
    }

    /**
     * 设置刷新头部和尾部的背景色
     *
     * @param color 刷新头部和尾部的背景色
     * @return BaseModel 当前对象
     */
    public func setBackgroundColor(color: Color): BaseModel {
        this.backgroundColor = color
        return this
    }

    /**
     * 设置刷新头部和尾部进度条颜色
     *
     * @param shadowColor 刷新头部和尾部进度条颜色
     * @return BaseModel 当前对象
     */
    public func setBackgroundShadowColor(shadowColor: Color): BaseModel {
        this.backgroundShadowColor = shadowColor
        return this
    }

    /**
     * 用户设置数据获取方法，下拉刷新触发时会调用，数据获取完毕，调用回调方法通知头部组件结束
     *
     * @param headerDataCallback 下拉刷新接口回调
     * @return BaseModel 当前对象
     */
    public func setHeaderDataCallback(headerDataCallback: (() -> Unit) -> Unit): BaseModel {
        this.headerDataCallback = headerDataCallback
        return this
    }

    /**
     * 用户设置数据获取方法，上拉加载触发时会调用，数据获取完毕，调用回调方法通知头部组件结束
     *
     * @param footerDataCallback 上拉加载接口回调
     * @return BaseModel 当前对象
     */
    public func setFooterDataCallback(footerDataCallback: (() -> Unit) -> Unit): BaseModel {
        this.footerDataCallback = footerDataCallback
        return this
    }

    /**
     * 设置刷新完成后停留时间，用于完成结束动画
     *
     * @param refreshFinishStopDuration 刷新完成后停留时间
     *
     * @return BaseModel 当前BaseModel对象
     */
    public func setRefreshFinishStopDuration(refreshFinishStopDuration: Duration): BaseModel {
        this.refreshFinishStopDuration = refreshFinishStopDuration
        return this
    }

    /**
     * 获取当前刷新完成后停留时间，用于完成结束动画
     *
     * @return Duration 刷新完成后停留时间
     */
    func getRefreshFinishStopDuration(): Duration {
        return refreshFinishStopDuration
    }

    func setCurrentMouseX(currentMouseX: Float64): BaseModel {
        this.currentMouseX = currentMouseX
        return this
    }

    func getCurrentMouseX(): Float64 {
        return this.currentMouseX
    }

    func setCurrentMouseY(currentMouseY: Float64): BaseModel {
        this.currentMouseY = currentMouseY
        return this
    }

    func getCurrentMouseY(): Float64 {
        return currentMouseY
    }

    // 设置头部刷新方法，由头部组件设置
    func setHeaderDrawStartFunc(startFunc: () -> Unit): BaseModel {
        headerDrawStartFunc = startFunc
        return this
    }

    // 设置头部刷新方法，由头部组件设置
    func setFooterDrawStartFunc(startFunc: () -> Unit): BaseModel {
        footerDrawStartFunc = startFunc
        return this
    }

    // 设置头部刷新结束方法
    func setHeaderDrawStopFunc(stopFunc: () -> Unit): BaseModel {
        headerDrawStopFunc = stopFunc
        return this
    }

    // 设置尾部刷新结束方法
    func setFooterDrawStopFunc(stopFunc: () -> Unit): BaseModel {
        footerDrawStopFunc = stopFunc
        return this
    }

    func getBackgroundColor(): Color {
        return this.backgroundColor
    }

    func getBackgroundShadowColor(): Color {
        return this.backgroundShadowColor
    }

    // 设置尾部刷新结束方法
    func setIsIncludePullUp(isIncludePullUp: Bool): BaseModel {
        this.isIncludePullUp = isIncludePullUp
        return this
    }

    // ------------ Classics专用 ---------------------------------------------------------------------------------------
    // 文字颜色
    var textColor: Color = Color.WHITE

    // 圆环颜色
    var accentColor: Color = Color.WHITE

    // 箭头默认长度
    var arrowInitSize: Int32 = 40

    @Publish // 是否绘制箭头
    var canDrawArrow: Bool = true

    // 箭头长度
    var drawableArrowSize: Int32 = 40

    // 是否绘制圆环进度条
    var drawableProgress: Bool = true

    // 是否显示时间信息
    var timeShowState: Bool = true

    // 下拉时显示的信息
    var refreshHeaderPullDown: String = "下拉刷新"

    // 下拉超过一定高度可以触发刷新时显示的信息
    var refreshHeaderRelease: String = "释放刷新"

    // 刷新中显示的信息
    var refreshHeaderRefreshing: String = "正在刷新"

    // 完成刷新显示的信息
    var refreshHeaderRefreshFinish: String = "完成刷新"

    // TODO：好像没有使用，大概需要外部通过方法产生失败状态，需要一个失败可调用的方法
    // 刷新失败时显示的信息
    var refreshHeaderFailed: String = "刷新失败"

    // 上拉时显示的信息
    var refreshFooterPullDown: String = "上拉加载更多"

    // 上拉超过一定高度可以触发刷新时显示的信息
    var refreshFooterRelease: String = "释放开始加载"

    // 上拉刷新中显示的信息
    var refreshFooterRefreshing: String = "正在加载"

    // 上拉刷新完成显示的信息
    var refreshFooterRefreshFinish: String = "加载完成"

    // 上拉刷新失败显示的信息
    var refreshFooterFailed: String = "加载失败"

    // 标题文字大小
    var textSizeTitle: Length = 30.lpx

    // 设置时间文字大小
    var textSizeTime: Length = 22.lpx

    /**
     * 设置绘制圆环的颜色
     *
     * @param accentColor 绘制圆环的颜色
     *
     * @return BaseModel 当前BaseModel对象
     */
    public func setAccentColor(accentColor: Color): BaseModel {
        this.accentColor = accentColor
        return this
    }

    /**
     * 获取当前绘制圆环的颜色
     *
     * @return Color 绘制圆环的颜色
     */
    public func getAccentColor(): Color {
        return accentColor
    }

    /**
     * 设置文字颜色
     *
     * @param textColor 文字颜色
     *
     * @return BaseModel 当前BaseModel对象
     */
    public func setTextColor(textColor: Color): BaseModel {
        this.textColor = textColor
        return this
    }

    /**
     * 获取当前文字颜色
     *
     * @return Color 文字颜色
     */
    public func getTextColor(): Color {
        return textColor
    }

    /**
     * 设置箭头的绘制长度
     *
     * @param drawableArrowSize 箭头的绘制长度
     *
     * @return BaseModel 当前BaseModel对象
     */
    public func setDrawableArrowSize(drawableArrowSize: Int32): BaseModel {
        if (drawableArrowSize <= 0 || drawableArrowSize > 300 || arrowInitSize < drawableArrowSize) {
            this.drawableArrowSize = arrowInitSize
        } else {
            this.drawableArrowSize = drawableArrowSize
        }
        return this
    }

    /**
     * 获取当前箭头的绘制长度
     *
     * @return Int32 箭头的绘制长度
     */
    public func getDrawableArrowSize(): Int32 {
        return drawableArrowSize
    }

    /**
     * 设置箭头长度默认值
     *
     * @param arrowInitSize 箭头长度默认值
     *
     * @return BaseModel 当前BaseModel对象
     */
    public func setArrowInitSize(arrowInitSize: Int32): BaseModel {
        this.arrowInitSize = arrowInitSize
        return this
    }

    /**
     * 设置是否绘制箭头
     *
     * @param canDrawArrow 是否绘制箭头 true: 绘制 false: 不绘制
     *
     * @return BaseModel 当前BaseModel对象
     */
    public func setCanDrawArrow(canDrawArrow: Bool): BaseModel {
        this.canDrawArrow = canDrawArrow
        return this
    }

    /**
     * 设置是否绘制圆环进度
     *
     * @param drawableProgress 是否绘制圆环进度 true: 绘制 false: 不绘制
     *
     * @return BaseModel 当前BaseModel对象
     */
    public func setDrawableProgress(drawableProgress: Bool): BaseModel {
        this.drawableProgress = drawableProgress
        return this
    }

    /**
     * 获取当前是否绘制圆环进度
     *
     * @return Bool 是否绘制圆环进度 true: 绘制 false: 不绘制
     */
    public func getDrawableProgress(): Bool {
        return drawableProgress
    }

    /**
     * 设置设置是否显示时间信息
     *
     * @param timeShowState 是否显示时间信息 true: 显示 false: 不显示
     *
     * @return BaseModel 当前BaseModel对象
     */
    public func setTimeShowState(timeShowState: Bool): BaseModel {
        this.timeShowState = timeShowState
        return this
    }

    /**
     * 获取当前设置是否显示时间信息
     *
     * @return Bool 是否显示时间信息 true: 显示 false: 不显示
     */
    public func getTimeShowState(): Bool {
        return timeShowState
    }

    /**
     * 设置下拉过程中显示的信息
     *
     * @param refreshHeaderPullDown 下拉过程中显示的信息
     *
     * @return BaseModel 当前BaseModel对象
     */
    public func setRefreshHeaderPullDown(refreshHeaderPullDown: String): BaseModel {
        if (!refreshHeaderPullDown.isEmpty()) {
            this.refreshHeaderPullDown = refreshHeaderPullDown
        } else {
            this.refreshHeaderPullDown = "下拉刷新"
        }
        return this
    }

    /**
     * 获取当前下拉过程中显示的信息
     *
     * @return String 下拉过程中显示的信息
     */
    public func getRefreshHeaderPullDown(): String {
        return refreshHeaderPullDown
    }

    /**
     * 设置下拉到一定高度，可以触发刷新但未离手时显示的信息
     *
     * @param refreshHeaderRelease 可以触发刷新但未离手时显示的信息
     *
     * @return BaseModel 当前BaseModel对象
     */
    public func setRefreshHeaderRelease(refreshHeaderRelease: String): BaseModel {
        if (!refreshHeaderRelease.isEmpty()) {
            this.refreshHeaderRelease = refreshHeaderRelease
        } else {
            this.refreshHeaderRelease = "释放刷新"
        }
        return this
    }

    /**
     * 获取下拉到一定高度，可以触发刷新但未离手时显示的信息
     *
     * @return String 可以触发刷新但未离手时显示的信息
     */
    public func getRefreshHeaderRelease(): String {
        return refreshHeaderRelease
    }

    /**
     * 设置刷新中显示的信息
     *
     * @param refreshHeaderRefreshing 刷新中显示的信息
     *
     * @return BaseModel 当前BaseModel对象
     */
    public func setRefreshHeaderRefreshing(refreshHeaderRefreshing: String): BaseModel {
        if (!refreshHeaderRefreshing.isEmpty()) {
            this.refreshHeaderRefreshing = refreshHeaderRefreshing
        } else {
            this.refreshHeaderRefreshing = "正在刷新"
        }
        return this
    }

    /**
     * 获取当前刷新中显示的信息
     *
     * @return String 刷新中显示的信息
     */
    public func getRefreshHeaderRefreshing(): String {
        return refreshHeaderRefreshing
    }

    /**
     * 设置刷新完成显示的信息
     *
     * @param refreshHeaderRefreshFinish 刷新完成显示的信息
     *
     * @return BaseModel 当前BaseModel对象
     */
    public func setRefreshHeaderRefreshFinish(refreshHeaderRefreshFinish: String): BaseModel {
        if (!refreshHeaderRefreshFinish.isEmpty()) {
            this.refreshHeaderRefreshFinish = refreshHeaderRefreshFinish
        } else {
            this.refreshHeaderRefreshFinish = "完成刷新"
        }
        return this
    }

    /**
     * 获取当前刷新完成显示的信息
     *
     * @return String 刷新完成显示的信息
     */
    public func getRefreshHeaderRefreshFinish(): String {
        return refreshHeaderRefreshFinish
    }

    /**
     * 设置刷新失败显示的信息
     *
     * @param refreshHeaderFailed 刷新失败显示的信息
     *
     * @return BaseModel 当前BaseModel对象
     */
    public func setRefreshHeaderFailed(refreshHeaderFailed: String): BaseModel {
        if (!refreshHeaderFailed.isEmpty()) {
            this.refreshHeaderFailed = refreshHeaderFailed
        } else {
            this.refreshHeaderFailed = "刷新失败"
        }
        return this
    }

    /**
     * 获取当前刷新失败显示的信息
     *
     * @return String 刷新失败显示的信息
     */
    public func getRefreshHeaderFailed(): String {
        return refreshHeaderFailed
    }

    /**
     * 设置上拉时显示的信息
     *
     * @param refreshFooterPullDown 上拉时显示的信息
     *
     * @return BaseModel 当前BaseModel对象
     */
    public func setRefreshFooterPullDown(refreshFooterPullDown: String): BaseModel {
        if (!refreshFooterPullDown.isEmpty()) {
            this.refreshFooterPullDown = refreshFooterPullDown
        } else {
            this.refreshFooterPullDown = "上拉加载更多"
        }
        return this
    }

    /**
     * 获取当前上拉时显示的信息
     *
     * @return String 上拉时显示的信息
     */
    public func getRefreshFooterPullDown(): String {
        return refreshFooterPullDown
    }

    /**
     * 设置上拉超过一定高度可以触发刷新时显示的信息
     *
     * @param refreshFooterRelease 上拉超过一定高度可以触发刷新时显示的信息
     *
     * @return BaseModel 当前BaseModel对象
     */
    public func setRefreshFooterRelease(refreshFooterRelease: String): BaseModel {
        if (!refreshFooterRelease.isEmpty()) {
            this.refreshFooterRelease = refreshFooterRelease
        } else {
            this.refreshFooterRelease = "释放开始加载"
        }
        return this
    }

    /**
     * 获取当前上拉超过一定高度可以触发刷新时显示的信息
     *
     * @return String 上拉超过一定高度可以触发刷新时显示的信息
     */
    public func getRefreshFooterRelease(): String {
        return refreshFooterRelease
    }

    /**
     * 设置上拉刷新中显示的信息
     *
     * @param refreshFooterRefreshing 上拉刷新中显示的信息
     *
     * @return BaseModel 当前BaseModel对象
     */
    public func setRefreshFooterRefreshing(refreshFooterRefreshing: String): BaseModel {
        if (!refreshFooterRefreshing.isEmpty()) {
            this.refreshFooterRefreshing = refreshFooterRefreshing
        } else {
            this.refreshFooterRefreshing = "正在加载"
        }
        return this
    }

    /**
     * 获取当前上拉刷新中显示的信息
     *
     * @return String 上拉刷新中显示的信息
     */
    public func getRefreshFooterRefreshing(): String {
        return refreshFooterRefreshing
    }

    /**
     * 设置上拉刷新完成显示的信息
     *
     * @param refreshFooterRefreshFinish 上拉刷新完成显示的信息
     *
     * @return BaseModel 当前BaseModel对象
     */
    public func setRefreshFooterRefreshFinish(refreshFooterRefreshFinish: String): BaseModel {
        if (!refreshFooterRefreshFinish.isEmpty()) {
            this.refreshFooterRefreshFinish = refreshFooterRefreshFinish
        } else {
            this.refreshFooterRefreshFinish = "加载完成"
        }
        return this
    }

    /**
     * 获取当前上拉刷新完成显示的信息
     *
     * @return String 上拉刷新完成显示的信息
     */
    public func getRefreshFooterRefreshFinish(): String {
        return refreshFooterRefreshFinish
    }

    /**
     * 设置上拉刷新失败显示的信息
     *
     * @param refreshFooterFailed 上拉刷新失败显示的信息
     *
     * @return BaseModel 当前BaseModel对象
     */
    public func setFefreshFooterFailed(refreshFooterFailed: String): BaseModel {
        if (!refreshFooterFailed.isEmpty()) {
            this.refreshFooterFailed = refreshFooterFailed
        } else {
            this.refreshFooterFailed = "加载失败"
        }
        return this
    }

    /**
     * 获取当前上拉刷新完成显示的信息
     *
     * @return String 上拉刷新完成显示的信息
     */
    public func getFefreshFooterFailed(): String {
        return refreshFooterFailed
    }

    /**
     * 设置标题文字大小
     *
     * @param textSizeTitle 标题文字大小
     *
     * @return BaseModel 当前BaseModel对象
     */
    public func setTextSizeTitle(textSizeTitle: Length): BaseModel {
        this.textSizeTitle = textSizeTitle
        return this
    }

    /**
     * 获取标题文字大小
     *
     * @return Length 标题文字大小
     */
    public func getTextSizeTitle(): Length {
        return textSizeTitle
    }

    /**
     * 设置时间信息文字大小
     *
     * @param textSizeTime 时间信息文字大小
     *
     * @return BaseModel 当前BaseModel对象
     */
    public func setTextSizeTime(textSizeTime: Length): BaseModel {
        this.textSizeTime = textSizeTime
        return this
    }

    /**
     * 获取时间信息文字大小
     *
     * @return Length 时间信息文字大小
     */
    public func getTextSizeTime(): Length {
        return textSizeTime
    }

    // ------------ Material专用 ---------------------------------------------------------------------------------------

    @Publish // 圆环进度的颜色数组
    var progressBackgroundColorArray: Array<Color> = [Color(0x0856E6), Color(0xE4080A), Color(0x7DDA58)]

    /**
     * 设置圆环的颜色数组，用于切换不同颜色
     *
     * @param resource 颜色数组
     *
     * @return BaseModel 当前对象
     */
    public func setProgressBackgroundColorArray(resource: Array<Color>): BaseModel {
        progressBackgroundColorArray = resource
        return this
    }

    // ------------ Wave和Water专用 -------------------------------------------------------------------------------------------

    @Publish
    var waterDropYTopCoordinate: Float64 = 0.0
    @Publish
    var waterDropYMiddleCoordinate: Float64 = 400.0
    @Publish
    var waterDropYBottomCoordinate: Float64 = 600.0
    @Publish // 下拉偏移量，water和wave需要使用
    var dragOffsetY: Float64 = 0.0
    @Publish
    var latestYOffset: Float64 = 0.0
}
