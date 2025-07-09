/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights reserved.
 */
package refreshlayout.storehouse

import ohos.state_macro_manage.*

@Component
public class SmartRefreshForStoreHouse {
    @Link
    var model: StoreHouseModel // model数据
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
    var currentYOffset: Float64 = 0.0 // 每次滑动的竖直方向布局滑动偏移量 - 实时刷新
    var isToRefreshInit: Bool = false // 下拉准备刷新是否初始化了 - 实时刷新

    protected override func aboutToAppear() {
        // 设置回调
        model.setRefreshPosition(RefreshPositionEnum.TOP).setHeaderDrawStopFunc({
            =>
            refreshClose()
        })
        if (model.initRefreshing) {
            //初始化刷新  头部允许刷新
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
        model.refreshState = RefreshStateEnum.REFRESHING // 刷新状态更新 - 刷新中
        // 设置头部数据获取结束调用方法
        model.headerDataCallback({
            =>
            model.refreshState = REFRESH_FINISH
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
                            if (model.showTitle) {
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
                            model.latestYOffset = model.scroller.currentOffset().yOffset // 每次滑动的竖直方向布局滑动偏移量 - 实时刷新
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
            model.headerHeight = 0.0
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
        launch{

        model.refreshState = RefreshStateEnum.NONE_REFRESH // 刷新状态更新 - 初始状态未刷新
        model.headerHeight = 0.0 // 头部实际高度置为0
        headerIsVisibleLoadMore = false // 头部布局隐藏
        isHeader = true // 头部布局贝塞尔曲线可以绘制
        model.footerHeight = 0.0 // 尾部实际高度置为0
        footerIsVisibleLoadMore = false // 尾部布局隐藏
        isFooter = true // 尾部布局贝塞尔曲线可以绘制
        isToRefreshInit = false
        }
    }

    /**
     * touch事件
     */
    func touchEventFunction(event: TouchEvent): Unit {
        currentYOffset = model.scroller.currentOffset().yOffset // 每次滑动的竖直方向布局滑动偏移量 - 实时刷新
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
        if (!isToRefreshInit) {
            isToRefreshInit = true
            model.headerToRefreshDrawStartFunc() // **调用头部下拉数据初始化方法
        }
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
        let heightFooter1: Float64 = px2vp(Float64(componentInfoFooter.size.height).px).getOrThrow().value // 底部布局高度
        let heightHeader1: Float64 = px2vp(Float64(componentInfoHeader.size.height).px).getOrThrow().value // 顶部布局高度
        var heightFooter: Float64 = model.footerHeight
        var heightHeader: Float64 = model.headerHeight
        // 判断是都滑动到顶部边界
        if (heightHeader1 != 0.0 || heightHeader != 0.1) {
            heightHeader = heightHeader1
        }
        secondIsTop = if (currentYOffset == 0.0) {
            true
        } else {
            false
        }
        secondIsEnd = model.scroller.isAtEnd() // 判断是否滑动到底部边界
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
                        model.headerDrawStartFunc() // 调用头部绘制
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
                    // 顶部布局高度小于等于0，并且不在顶部 - 错误状态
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
                        model.footerDrawStartFunc() // 调用尾部绘制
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
        isToRefreshInit = false
        if (model.refreshState == RefreshStateEnum.TO_REFRESH) {
            if (model.headerHeight < model.initHeaderHeight && model.footerHeight < model.initFooterHeight) {
                // 未滑动到指定位置
                refreshClose()
            } else if (model.headerHeight >= model.initHeaderHeight && model.footerHeight < model.initFooterHeight) {
                // 顶部刷新
                model.headerHeight = model.initHeaderHeight // 重置头部高度
                model.scroller.scrollEdge(Edge.Top)
                model.refreshState = RefreshStateEnum.REFRESHING // 更改为刷新态
                headerIsVisibleLoadMore = true // 头部布局是否显示 - true:显示布局，false：不显示布局
                footerIsVisibleLoadMore = false // 尾部布局是否显示 - true:显示布局，false：不显示布局

                // 头部布局开始刷新
                model.headerDataCallback({
                    =>
                    model.refreshState = REFRESH_FINISH
                })
            } else if (model.headerHeight < model.initHeaderHeight && model.footerHeight >= model.initFooterHeight) {
                // 底部刷新
                model.footerHeight = model.initFooterHeight // 重置尾部高度
                model.scroller.scrollEdge(Edge.Bottom)
                model.refreshState = RefreshStateEnum.REFRESHING // 更改为刷新态
                headerIsVisibleLoadMore = false // 头部布局是否显示 - true:显示布局，false：不显示布局
                footerIsVisibleLoadMore = true // 尾部布局是否显示 - true:显示布局，false：不显示布局

                // 尾部布局开始刷新
                model.footerDataCallback({
                    =>
                    model.refreshState = REFRESH_FINISH
                })
            } else if (model.headerHeight >= model.initHeaderHeight && model.footerHeight >= model.initFooterHeight) {
                // 错误状态
                refreshClose()
            }
        }
    }
}

@Observed
public class StoreHouseModel {
    // 可滚动容器组件的控制器
    var scroller: Scroller = Scroller()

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
    var backgroundShadowColor: Color = Color.WHITE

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

    var headerToRefreshDrawStartFunc: () -> Unit = {
        =>
    } // 下拉时的回调，头部组件下拉动画触发使用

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
     * @return StoreHouseModel 当前BezierRadarModel对象
     */
    public func setInitRefreshing(initRefreshing: Bool): StoreHouseModel {
        this.initRefreshing = initRefreshing
        return this
    }

    /**
     * 设置下拉头部布局是否跟随移动
     *
     * @param fixedContent 下拉头部布局是否跟随移动
     * @return StoreHouseModel 当前对象
     */
    public func setFixedContent(fixedContent: Bool): StoreHouseModel {
        this.fixedContent = fixedContent
        return this
    }

    /**
     * 设置头部组件的默认高度，单位为px，拉动超出此高度时会触发下拉刷新
     *
     * @param initHeaderHeight 默认高度
     *
     * @return StoreHouseModel 当前BezierRadarModel对象
     */
    public func setInitHeaderHeight(initHeaderHeight: Float64): StoreHouseModel {
        this.initHeaderHeight = initHeaderHeight
        return this
    }

    /**
     * 设置尾部组件的默认高度，单位为px
     *
     * @param initFooterHeight 默认高度
     *
     * @return StoreHouseModel 当前BezierRadarModel对象
     */
    func setInitFooterHeight(initFooterHeight: Float64): StoreHouseModel {
        this.initFooterHeight = initFooterHeight
        return this
    }

    /**
     * 选择下拉刷新和上拉加载模式
     *
     * @param refreshPosition 是否需要下拉刷新和上拉加载 TOP只有下拉刷新 BOTTOM只有上拉加载 TOP_AND_BOTTOM上拉和下拉都有
     * @return SmartRefreshSecondModel 当前对象
     */
    public func setRefreshPosition(refreshPosition: RefreshPositionEnum): StoreHouseModel {
        this.refreshPosition = refreshPosition
        return this
    }

    /**
     * 设置是否显示标题
     *
     * @param showTitle 是否显示标题
     * @return StoreHouseModel 当前对象
     */
    public func setShowTitle(showTitle: Bool): StoreHouseModel {
        this.showTitle = showTitle
        return this
    }

    /**
     * 设置标题内容
     *
     * @param titleName 标题内容
     * @return StoreHouseModel 当前对象
     */
    public func setTitleName(titleName: String): StoreHouseModel {
        this.titleName = titleName
        return this
    }

    /**
     * 设置标题高度，单位vp
     *
     * @param titleHeight 标题高度
     * @return StoreHouseModel 当前对象
     */
    public func setTitleHeight(titleHeight: Float64): StoreHouseModel {
        this.titleHeight = titleHeight
        return this
    }

    /**
     * 设置标题背景颜色
     *
     * @param titleBackgroundColor 标题背景颜色
     * @return StoreHouseModel 当前对象
     */
    public func setTitleBackgroundColor(titleBackgroundColor: Color): StoreHouseModel {
        this.titleBackgroundColor = titleBackgroundColor
        return this
    }

    /**
     * 设置标题文字颜色
     *
     * @param titleTextColor 标题文字颜色
     * @return StoreHouseModel 当前对象
     */
    public func setTitleTextColor(titleTextColor: Color): StoreHouseModel {
        this.titleTextColor = titleTextColor
        return this
    }

    /**
     * 设置标题文字大小
     *
     * @param titleTextSize 标题文字大小
     * @return StoreHouseModel 当前对象
     */
    public func setTitleTextSize(titleTextSize: Float64): StoreHouseModel {
        this.titleTextSize = titleTextSize
        return this
    }

    /**
     * 设置刷新头部和尾部的背景色
     *
     * @param color 刷新头部和尾部的背景色
     * @return StoreHouseModel 当前对象
     */
    public func setBackgroundColor(color: Color): StoreHouseModel {
        this.backgroundColor = color
        return this
    }

    /**
     * 设置刷新头部和尾部进度条颜色
     *
     * @param shadowColor 刷新头部和尾部进度条颜色
     * @return StoreHouseModel 当前对象
     */
    public func setBackgroundShadowColor(shadowColor: Color): StoreHouseModel {
        this.backgroundShadowColor = shadowColor
        return this
    }

    /**
     * 用户设置数据获取方法，下拉刷新触发时会调用，数据获取完毕，调用回调方法通知头部组件结束
     *
     * @param headerDataCallback 下拉刷新接口回调
     * @return StoreHouseModel 当前对象
     */
    public func setHeaderDataCallback(headerDataCallback: (() -> Unit) -> Unit): StoreHouseModel {
        this.headerDataCallback = headerDataCallback
        return this
    }

    /**
     * 用户设置数据获取方法，上拉加载触发时会调用，数据获取完毕，调用回调方法通知头部组件结束
     *
     * @param footerDataCallback 上拉加载接口回调
     * @return StoreHouseModel 当前对象
     */
    func setFooterDataCallback(footerDataCallback: (() -> Unit) -> Unit): StoreHouseModel {
        this.footerDataCallback = footerDataCallback
        return this
    }

    /**
     * 设置刷新完成后停留时间，用于完成结束动画
     *
     * @param refreshFinishStopDuration 刷新完成后停留时间
     *
     * @return StoreHouseModel 当前ClassicsMainModel对象
     */
    public func setRefreshFinishStopDuration(refreshFinishStopDuration: Duration): StoreHouseModel {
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

    func setCurrentMouseX(currentMouseX: Float64): StoreHouseModel {
        this.currentMouseX = currentMouseX
        return this
    }

    func getCurrentMouseX(): Float64 {
        return this.currentMouseX
    }

    func setCurrentMouseY(currentMouseY: Float64): StoreHouseModel {
        this.currentMouseY = currentMouseY
        return this
    }

    func getCurrentMouseY(): Float64 {
        return currentMouseY
    }

    // 设置头部刷新方法，由头部组件设置
    func setHeaderDrawStartFunc(startFunc: () -> Unit): StoreHouseModel {
        headerDrawStartFunc = startFunc
        return this
    }

    // 设置头部刷新时方法，由头部组件设置
    func setHeaderToRefreshDrawStartFunc(startFunc: () -> Unit): StoreHouseModel {
        headerToRefreshDrawStartFunc = startFunc
        return this
    }

    // 设置头部刷新方法，由头部组件设置
    func setFooterDrawStartFunc(startFunc: () -> Unit): StoreHouseModel {
        footerDrawStartFunc = startFunc
        return this
    }

    // 设置头部刷新结束方法
    func setHeaderDrawStopFunc(stopFunc: () -> Unit): StoreHouseModel {
        headerDrawStopFunc = stopFunc
        return this
    }

    // 设置尾部刷新结束方法
    func setFooterDrawStopFunc(stopFunc: () -> Unit): StoreHouseModel {
        footerDrawStopFunc = stopFunc
        return this
    }

    func getBackgroundColor(): Color {
        return this.backgroundColor
    }

    func getBackgroundShadowColor(): Color {
        return this.backgroundShadowColor
    }

    @Publish
    var textColor: Color = Color.RED

    @Publish // 下拉偏移量，water和wave需要使用
    var dragOffsetY: Float64 = 0.0

    @Publish
    var latestYOffset: Float64 = 0.0

    @Publish
    var demand: StoreHouseDemandEnum = DEMAND_E

    public func setTextColor(color: Color): StoreHouseModel {
        this.textColor = color
        return this
    }

    func getTextColor(): Color {
        return textColor
    }

    public func setDemand(demand: StoreHouseDemandEnum): StoreHouseModel {
        this.demand = demand
        return this
    }

    func getDemand(): StoreHouseDemandEnum {
        return demand
    }

    func getOffset(): Float64 {
        if (headerHeight > initHeaderHeight) {
            return headerHeight / initHeaderHeight
        } else {
            return (headerHeight - latestYOffset) / initHeaderHeight
        }
    }
}
