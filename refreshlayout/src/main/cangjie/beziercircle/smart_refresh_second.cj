/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights reserved.
 */
package refreshlayout.beziercircle

import ohos.state_macro_manage.*

@Component
public class SmartRefreshSecond {
    @Link
    var model: SmartRefreshSecondModel // model数据
    @BuilderParam
    var header: () -> Unit // 头部布局
    @BuilderParam
    var mainContent: () -> Unit // 内容布局
    @BuilderParam
    var footer: () -> Unit // 尾部布局
    @State
    var headerIsVisibleLoadMore: Bool = false // 头部布局是否显示 - true:显示布局，false：不显示布局
    @State
    var footerIsVisibleLoadMore: Bool = false // 尾部布局是否显示 - true:显示布局，false：不显示布局
    var isHeader: Bool = true // 头部布局贝塞尔曲线绘制 - true:可以绘制，false：不可以绘制
    var isFooter: Bool = true // 尾部布局贝塞尔曲线绘制 - true:可以绘制，false：不可以绘制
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
    var tmpYOffset: Float64 = 0.0 // 每次滑动的竖直方向布局滑动偏移量 - 实时刷新

    protected override func aboutToAppear() {
        if (model.initRefreshing) {
            //初始化刷新  头部允许刷新
            scrollerInit()
        }
    }

    func scrollerInit(): Unit {
        headerIsVisibleLoadMore = true // 头部布局显示
        if (isHeader) {
            isHeader = false // 不可以绘制
            model.refreshHeaderCallback() // 调用回调方法
        }
        model.headerHeight = model.initHeaderHeight // 头部布局高度设置成默认头部高度
        model.refreshState = RefreshStateEnum.REFRESHING // 刷新状态更新 - 刷新中

        // 头部布局开始刷新
        model.topCallback({
            =>
            // 刷新结束回调
            refreshClose()
        })
    }

    func build() {
        Column() {
            if (model.expand) {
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
                            .backgroundColor(model.backgroundColor)
                            .visibility(isVisibleHeader())
                            .zIndex(10)
                            .key("header_view1")
                    }
                    Scroll(model.scroller) {
                        Column() {
                            if (!model.fixedContent) {
                                Flex() {
                                    header()
                                }
                                    .height(model.headerHeight)
                                    .backgroundColor(model.backgroundColor)
                                    .visibility(isVisibleHeader())
                                    .key("header_view2")
                            }
                            Flex() {
                                mainContent()
                            }
                            Flex(FlexParams(alignItems: ItemAlign.Center, justifyContent: FlexAlign.Center)) {
                                footer()
                            }
                                .height(model.footerHeight)
                                .backgroundColor(model.backgroundColor)
                                .visibility(isVisibleFooter())
                                .key("footer_view")
                            if (model.expand) {
                                Text("")
                                    .width(100.percent)
                                    .height(model.titleHeight)
                            }
                        }
                    }
                    .scrollable(ScrollDirection.Vertical)
                    .scrollBar(BarState.Off)
                    .zIndex(5)
                    .onWillScroll(
                        {
                            xOffset, yOffset, scrollState, scrollSource =>
                            // 处理固定头部时，下拉头部出来然后又上拉的情况
                            var y = yOffset
                            if (model.fixedContent && model.headerHeight > 0.0 && yOffset > 0.0 &&
                                model.refreshState == RefreshStateEnum.TO_REFRESH) {
                                // 固定顶部，顶部布局高度大于0，上拉偏移量，拖动状态。 - Scroll不滑动
                                y = 0.0
                            }
                            return OffsetResult(xOffset, y)
                        }
                    )
                        .onTouch({event => touchEventFunction(event)})
                }
            }.width(100.percent)
        }
    }

    /**
     * 顶部控件是否显示
     */
    func isVisibleHeader(): Visibility {
        if (headerIsVisibleLoadMore && (model.refreshPosition == RefreshPositionEnum.TOP_AND_BOTTOM ||
            model.refreshPosition == RefreshPositionEnum.TOP)) {
            // 控件状态显示，并且支持顶部加载
            Visibility.Visible
        } else {
            launch {
                model.headerHeight = 0.0
            }
            Visibility.None
        }
    }

    /**
     * 底部控件是否显示
     */
    func isVisibleFooter(): Visibility {
        if (footerIsVisibleLoadMore && (model.refreshPosition == RefreshPositionEnum.TOP_AND_BOTTOM ||
            model.refreshPosition == RefreshPositionEnum.BOTTOM)) {
            // 控件状态显示，并且支持底部加载
            Visibility.Visible
        } else {
            model.footerHeight = 0.0
            Visibility.None
        }
    }

    /**
     * 刷新结束，重置数据状态
     */
    func refreshClose() {
        launch {
            model.headerHeight = 0.0 // 头部实际高度置为0
            headerIsVisibleLoadMore = false // 头部布局隐藏
            isHeader = true // 头部布局贝塞尔曲线可以绘制
            model.footerHeight = 0.0 // 尾部实际高度置为0
            footerIsVisibleLoadMore = false // 尾部布局隐藏
            isFooter = true // 尾部布局贝塞尔曲线可以绘制
            model.refreshState = RefreshStateEnum.NONE_REFRESH // 刷新状态更新 - 初始状态未刷新
        }
    }

    /**
     * touch事件
     */
    func touchEventFunction(event: TouchEvent): Unit {
        tmpYOffset = model
            .scroller
            .currentOffset()
            .yOffset // 每次滑动的竖直方向布局滑动偏移量 - 实时刷新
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
        fristY = event.touches[0].y // 每次滑动前移动偏移量
        topDownY = event.touches[0].y // 需要一直刷新的顶部偏移量，到顶部时不刷新
        endDownY = event.touches[0].y // 需要一直刷新的底部偏移量，到底部时不刷新
    }

    /**
     * 手指移动
     */
    func touchTypeMove(event: TouchEvent) {
        if (model.refreshState == RefreshStateEnum.REFRESHING || model.refreshState == RefreshStateEnum.REFRESH_FINISH) {
            // 正在刷新或者刷新结束动画中，直接返回不做任何操作
            fristY = event.touches[0].y // 每次滑动前移动偏移量
            topDownY = event.touches[0].y // 需要一直刷新的顶部偏移量，到顶部时不刷新
            endDownY = event.touches[0].y // 需要一直刷新的底部偏移量，到底部时不刷新
            return
        }
        let componentInfoFooter: ComponentInfo = ComponentUtils.getRectangleById("footer_view") // 底部布局大小、位置、平移缩放旋转及仿射矩阵属性信息

        // 顶部布局大小、位置、平移缩放旋转及仿射矩阵属性信息
        let componentInfoHeader: ComponentInfo = if (model.fixedContent) {
            ComponentUtils.getRectangleById("header_view1")
        } else {
            ComponentUtils.getRectangleById("header_view2")
        }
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
        var heightFooter: Float64 = model.footerHeight
        var heightHeader: Float64 = model.headerHeight
        if (heightHeader1 != 0.0 || heightHeader != 0.1) {
            heightHeader = heightHeader1
        }
        // 判断是都滑动到顶部边界
        secondIsTop = if (tmpYOffset == 0.0) {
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
        model.refreshState = RefreshStateEnum.TO_REFRESH // 状态置为拖动状态
        if (secondDragDirection) {
            // 下拉
            if (heightFooter <= 0.0 && !secondIsEnd) {
                // 未出现底部布局的下拉
                if (heightHeader > 0.0 && secondIsTop) {
                    // 顶部布局高度大于0，并且在顶部 - 顶部布局出来了并且持续下拉
                    let dragOffsetY = abs(secondY - topDownY)
                    if (dragOffsetY <= model.initHeaderHeight) {
                        model.headerHeight = dragOffsetY
                    } else {
                        model.headerHeight = model.initHeaderHeight + pow(dragOffsetY - model.initHeaderHeight, 0.8)
                    }
                    if (isHeader) {
                        isHeader = false // 不可以绘制
                        model.refreshHeaderCallback() // 调用回调方法
                    }
                } else if (heightHeader <= 0.0 && secondIsTop) {
                    // 顶部布局高度小于等于0，并且在顶部 - 顶部布局刚出边界
                    topDownY = secondY
                    headerIsVisibleLoadMore = true // 显示顶部布局
                    model.headerHeight = 0.1 // 增加0.1顶部布局高度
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
                    // 底部布局高度 = 上次底部布局高度 - 这次滑动偏移量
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
                    let dragOffsetY = abs(secondY - endDownY)
                    if (dragOffsetY <= model.initFooterHeight) {
                        model.footerHeight = dragOffsetY
                    } else {
                        model.footerHeight = model.initFooterHeight + pow(dragOffsetY - model.initFooterHeight, 0.8)
                    }
                    if (isFooter) {
                        isFooter = false // 不可以绘制
                        model.refreshBottomCallback() // 调用回调方法
                    }
                } else if (heightFooter <= 0.0 && secondIsEnd) {
                    // 底部布局高度小于等于0，并且在底部 - 底部布局刚出边界
                    endDownY = secondY
                    footerIsVisibleLoadMore = true // 显示底部布局
                    model.footerHeight = 0.1 // 增加0.1底部布局高度
                } else if (heightFooter <= 0.0 && !secondIsEnd) {
                    // 底部布局高度小于等于0，并且不在底部 - 底部布局未出现并且持续上拉
                    endDownY = secondY
                } else if (heightFooter > 0.0 && !secondIsEnd) {
                    // 底部布局高度小于等于大于0，并且不在底部 - 错误状态
                    model.footerHeight = 0.0 // 重置底部高度
                    footerIsVisibleLoadMore = false // 隐藏底部布局
                    endDownY = secondY
                }
            } else {
                // 出现顶部布局的上拉
                model.headerHeight = if ((model.headerHeight - h) >= 0.0) {
                    // 顶部布局高度 = 上次顶部布局高度 - 这次滑动偏移量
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
        if (model.refreshState == RefreshStateEnum.TO_REFRESH) {
            if (model.headerHeight < model.initHeaderHeight && model.footerHeight < model.initFooterHeight) {
                // 未滑动到指定位置
                refreshClose()
            } else if (model.headerHeight >= model.initHeaderHeight && model.footerHeight < model.initFooterHeight) {
                // 顶部刷新
                model.headerHeight = model.initHeaderHeight // 重置头部高度
                model
                    .scroller
                    .scrollEdge(Edge.Top)
                model.refreshState = RefreshStateEnum.REFRESHING // 更改为刷新态
                headerIsVisibleLoadMore = true // 头部布局是否显示 - true:显示布局，false：不显示布局
                footerIsVisibleLoadMore = false // 尾部布局是否显示 - true:显示布局，false：不显示布局

                // 头部布局开始刷新
                model.topCallback(
                    {
                        =>
                        // 刷新结束回调
                        refreshClose()
                    }
                )
            } else if (model.headerHeight < model.initHeaderHeight && model.footerHeight >= model.initFooterHeight) {
                // 底部刷新
                model.footerHeight = model.initFooterHeight // 重置尾部高度
                model
                    .scroller
                    .scrollEdge(Edge.Bottom)
                model.refreshState = RefreshStateEnum.REFRESHING // 更改为刷新态
                headerIsVisibleLoadMore = false // 头部布局是否显示 - true:显示布局，false：不显示布局
                footerIsVisibleLoadMore = true // 尾部布局是否显示 - true:显示布局，false：不显示布局

                // 尾部布局开始刷新
                model.bottomCallback({
                    =>
                    // 刷新结束回调
                    refreshClose()
                })
            } else if (model.headerHeight >= model.initHeaderHeight && model.footerHeight >= model.initFooterHeight) {
                // 错误状态
                refreshClose()
            }
        }
    }
}

@Observed
public class SmartRefreshSecondModel {
    var scroller: Scroller = Scroller() // 可滚动容器组件的控制器
    @Publish
    var refreshState: RefreshStateEnum = RefreshStateEnum.NONE_REFRESH // 刷新状态 - 内部判断不对外公开
    @Publish
    var expand: Bool = false // 是否显示标题,默认不显示
    @Publish
    var titleName: String = "" // 标题内容
    @Publish
    var titleHeight: Float64 = 50.0 // 标题高度。默认50vp
    @Publish
    var titleBackgroundColor: Color = Color.GRAY // 标题背景颜色。默认灰色
    @Publish
    var titleTextColor: Color = Color.WHITE // 标题文字颜色。默认白色
    @Publish
    var titleTextSize: Float64 = 16.0 // 标题文字大小。默认16
    @Publish
    var refreshPosition: RefreshPositionEnum = RefreshPositionEnum.TOP_AND_BOTTOM // 判断是否需要下拉刷新和上拉加载
    @Publish
    var initRefreshing: Bool = true // 第一次进入页面是否下拉刷新，默认刷新
    @Publish
    var backgroundColor: Color = Color.GRAY // 刷新头部和尾部的背景色
    @Publish
    var backgroundShadowColor: Color = Color.WHITE // 刷新头部和尾部进度条颜色
    @Publish
    var fixedContent: Bool = false // 下拉头部布局是否跟随移动，默认跟随移动
    @Publish
    var initHeaderHeight: Float64 = 200.0 // 下拉头部布局默认高度
    @Publish
    var headerHeight: Float64 = 0.0 // 实际头部高度 - 自动计算不对外公开
    var refreshHeaderCallback: () -> Unit = {
        =>
    } // 头部布局刷新时的回调 - 给头部布局使用不对外公开
    var topCallback: (() -> Unit) -> Unit = {
        callback: () -> Unit => ()
    } // 下拉刷新接口回调
    @Publish
    var initFooterHeight: Float64 = 200.0 // 上拉底部布局高度
    @Publish
    var footerHeight: Float64 = 0.0 // 实际底部高度 - 自动计算不对外公开
    var refreshBottomCallback: () -> Unit = {
        =>
    } // 底部布局刷新时的回调 - 给底部布局使用不对外公开
    var bottomCallback: (() -> Unit) -> Unit = {
        callback: () -> Unit => ()
    } // 上拉加载接口回调

    /**
     * 设置是否显示标题
     *
     * @param expand 是否显示标题
     * @return SmartRefreshSecondModel 当前对象
     */
    public func setExpand(expand: Bool): SmartRefreshSecondModel {
        this.expand = expand
        return this
    }

    /**
     * 设置标题内容
     *
     * @param titleName 标题内容
     * @return SmartRefreshSecondModel 当前对象
     */
    public func setTitleName(titleName: String): SmartRefreshSecondModel {
        this.titleName = titleName
        return this
    }

    /**
     * 设置标题高度，单位vp
     *
     * @param titleHeight 标题高度
     * @return SmartRefreshSecondModel 当前对象
     */
    public func setTitleHeight(titleHeight: Float64): SmartRefreshSecondModel {
        this.titleHeight = titleHeight
        return this
    }

    /**
     * 设置标题背景颜色
     *
     * @param titleBackgroundColor 标题背景颜色
     * @return SmartRefreshSecondModel 当前对象
     */
    public func setTitleBackgroundColor(titleBackgroundColor: Color): SmartRefreshSecondModel {
        this.titleBackgroundColor = titleBackgroundColor
        return this
    }

    /**
     * 设置标题文字颜色
     *
     * @param titleTextColor 标题文字颜色
     * @return SmartRefreshSecondModel 当前对象
     */
    public func setTitleTextColor(titleTextColor: Color): SmartRefreshSecondModel {
        this.titleTextColor = titleTextColor
        return this
    }

    /**
     * 选择下拉刷新和上拉加载模式
     *
     * @param refreshPosition 是否需要下拉刷新和上拉加载 TOP只有下拉刷新 BOTTOM只有上拉加载 TOP_AND_BOTTOM上拉和下拉都有
     * @return SmartRefreshSecondModel 当前对象
     */
    public func setRefreshPosition(refreshPosition: RefreshPositionEnum): SmartRefreshSecondModel {
        this.refreshPosition = refreshPosition
        return this
    }

    /**
     * 设置标题文字大小
     *
     * @param titleTextSize 标题文字大小
     * @return SmartRefreshSecondModel 当前对象
     */
    public func setTitleTextSize(titleTextSize: Float64): SmartRefreshSecondModel {
        this.titleTextSize = titleTextSize
        return this
    }

    /**
     * 设置第一次进入页面是否刷新
     *
     * @param initRefreshing 第一次进入页面是否刷新
     * @return SmartRefreshSecondModel 当前对象
     */
    public func setNoInit(initRefreshing: Bool): SmartRefreshSecondModel {
        this.initRefreshing = initRefreshing
        return this
    }

    /**
     * 设置刷新头部和尾部的背景色
     *
     * @param color 刷新头部和尾部的背景色
     * @return SmartRefreshSecondModel 当前对象
     */
    public func setBackgroundColor(color: Color): SmartRefreshSecondModel {
        this.backgroundColor = color
        return this
    }

    /**
     * 设置刷新头部和尾部进度条颜色
     *
     * @param backgroundShadowColor 刷新头部和尾部进度条颜色
     * @return SmartRefreshSecondModel 当前对象
     */
    public func setBackgroundShadowColor(backgroundShadowColor: Color): SmartRefreshSecondModel {
        this.backgroundShadowColor = backgroundShadowColor
        return this
    }

    /**
     * 设置下拉头部布局是否跟随移动
     *
     * @param fixedContent 下拉头部布局是否跟随移动
     * @return SmartRefreshSecondModel 当前对象
     */
    public func setFixedContent(fixedContent: Bool): SmartRefreshSecondModel {
        this.fixedContent = fixedContent
        return this
    }

    /**
     * 设置下拉头部布局高度
     *
     * @param initHeaderHeight 下拉头部布局高度
     * @return SmartRefreshSecondModel 当前对象
     */
    public func setInitHeaderHeight(initHeaderHeight: Float64): SmartRefreshSecondModel {
        this.initHeaderHeight = initHeaderHeight
        return this
    }

    /**
     * 设置头部布局刷新时的回调 - 给头部布局使用不对外公开
     *
     * @param refreshHeaderCallback 头部布局刷新时的回调
     * @return SmartRefreshSecondModel 当前对象
     */
    func setRefreshHeaderCallback(refreshHeaderCallback: () -> Unit): SmartRefreshSecondModel {
        this.refreshHeaderCallback = refreshHeaderCallback
        return this
    }

    /**
     * 设置下拉刷新接口回调
     *
     * @param topCallback 下拉刷新接口回调
     * @return SmartRefreshSecondModel 当前对象
     */
    public func setTopCallback(topCallback: (() -> Unit) -> Unit): SmartRefreshSecondModel {
        this.topCallback = topCallback
        return this
    }

    /**
     * 设置上拉底部布局高度
     *
     * @param initFooterHeight 上拉底部布局高度
     * @return SmartRefreshSecondModel 当前对象
     */
    public func setInitFooterHeight(initFooterHeight: Float64): SmartRefreshSecondModel {
        this.initFooterHeight = initFooterHeight
        return this
    }

    /**
     * 设置底部布局刷新时的回调 - 给底部布局使用不对外公开
     *
     * @param refreshBottomCallback 底部布局刷新时的回调
     * @return SmartRefreshSecondModel 当前对象
     */
    func setRefreshBottomCallback(refreshBottomCallback: () -> Unit): SmartRefreshSecondModel {
        this.refreshBottomCallback = refreshBottomCallback
        return this
    }

    /**
     * 设置上拉加载接口回调
     *
     * @param topCallback 上拉加载接口回调
     * @return SmartRefreshSecondModel 当前对象
     */
    public func setBottomCallback(bottomCallback: (() -> Unit) -> Unit): SmartRefreshSecondModel {
        this.bottomCallback = bottomCallback
        return this
    }

    func getBackgroundColor(): Color {
        return backgroundColor
    }
}
