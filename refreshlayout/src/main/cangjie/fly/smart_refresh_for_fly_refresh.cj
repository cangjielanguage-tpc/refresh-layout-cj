/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights reserved.
 */
package refreshlayout.fly

import ohos.state_macro_manage.*

@Component
public class SmartRefreshForFlyRefresh {
    @Link
    var modelFly: SmartRefreshForFlyRefreshModel // model数据
    @BuilderParam
    var header: () -> Unit // 头部布局
    @BuilderParam
    var mainContent: () -> Unit // 内容布局
    @BuilderParam
    var footer: () -> Unit // 尾部布局
    var isHeader: Bool = true // 头部布局贝塞尔曲线绘制 - true:可以绘制，false：不可以绘制
    var fristY: Float64 = 0.0 // 上次滑动偏移量
    var secondY: Float64 = 0.0 // 这次滑动偏移量
    var fristDragDirection: Bool = true // 上次滑动的滑动方向 - true:下拉，false:上拉
    var secondDragDirection: Bool = false // 这次滑动的滑动方向 - true:下拉，false:上拉
    var fristIsTop: Bool = false // 上次滑动前是否到达顶部
    var secondIsTop: Bool = false // 这次滑动后是否到达顶部
    var topDownY: Float64 = 0.0 // 需要一直刷新的顶部偏移量，到顶部时不刷新
    var tmpYOffset: Float64 = 0.0 // 每次滑动的竖直方向布局滑动偏移量 - 实时刷新

    protected override func aboutToAppear() {

    }


    func build() {
        Column() {
            Column() {
                Flex() {
                    header()
                }
                    .height(modelFly.getInitAllHeaderHeight())
                    .zIndex(10)
                    .backgroundColor(modelFly.backgroundColor)
                    .key("header_view")
                Scroll(modelFly.scroller) {
                    Column() {
                        mainContent()
                        Text("")
                            .width(100.percent)
                            .height(modelFly.initAllHeaderHeight)
                    }.width(100.percent)
                }
                    .scrollable(ScrollDirection.Vertical)
                    .scrollBar(BarState.Off)
                    .zIndex(5)
                    .onWillScroll(
                        {
                            xOffset, yOffset, scrollState, scrollSource =>
                            // 处理固定头部时，下拉头部出来然后又上拉的情况
                            var y = yOffset
                            if (modelFly.headerHeight > 0.0 && yOffset > 0.0 && modelFly.refreshState == RefreshStateEnum
                                .TO_REFRESH) {
                                // 固定顶部，顶部布局高度大于0，上拉偏移量，拖动状态。 - Scroll不滑动
                                y = 0.0
                            }
                            return OffsetResult(xOffset, y)
                        }
                    )
                    .onTouch({event => touchEventFunction(event)})
            }
        }
    }

    /**
     * 刷新结束，重置数据状态
     */
    func refreshClose(): Unit {
        if (modelFly.isAnimationEnd) {
            modelFly.isAnimationEnd = false
            modelFly.headerHeight = 0.0 // 头部实际高度置为0
            modelFly.initAllHeaderHeight = modelFly.initHeaderTitleHeight
            isHeader = true // 头部布局贝塞尔曲线可以绘制
            modelFly.refreshState = RefreshStateEnum.NONE_REFRESH // 刷新状态更新 - 初始状态未刷新
        } else {
            Timer.once(0 * Duration.millisecond) {
                refreshClose()
            }
        }
    }

    /**
     * 未刷新结束，重置数据状态
     */
    func notRefreshClose(): Unit {
        modelFly.isAnimationEnd = false
        modelFly.headerHeight = 0.0 // 头部实际高度置为0
        modelFly.initAllHeaderHeight = modelFly.initHeaderTitleHeight
        isHeader = true // 头部布局贝塞尔曲线可以绘制
        modelFly.refreshState = RefreshStateEnum.NONE_REFRESH // 刷新状态更新 - 初始状态未刷新
    }

    /**
     * touch事件
     */
    func touchEventFunction(event: TouchEvent): Unit {
        tmpYOffset = modelFly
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
    }

    /**
     * 手指移动
     */
    func touchTypeMove(event: TouchEvent) {
        if (modelFly.refreshState == RefreshStateEnum.REFRESHING || modelFly.refreshState == RefreshStateEnum
            .REFRESH_FINISH) {

            // 正在刷新或者刷新结束动画中，直接返回不做任何操作
            fristY = event.touches[0].y // 每次滑动前移动偏移量
            topDownY = event.touches[0].y // 需要一直刷新的顶部偏移量，到顶部时不刷新
            return
        }
        // 顶部布局大小、位置、平移缩放旋转及仿射矩阵属性信息
        let heightHeader: Float64 = modelFly.initAllHeaderHeight
        // 判断是都滑动到顶部边界
        secondIsTop = if (tmpYOffset == 0.0) {
            true
        } else {
            false
        }
        secondY = event.touches[0].y // 每次滑动后移动偏移量
        var h: Float64 = abs(secondY - fristY) // 两次滑动偏移量

        // 本次滑动的方向
        secondDragDirection = if ((secondY - fristY) > 0.0) {
            true
        } else {
            false
        }
        fristY = secondY // 重置移动偏移量数据
        fristIsTop = secondIsTop // 重置是否到顶部数据
        fristDragDirection = secondDragDirection // 重置拉动方向数据
        modelFly.refreshState = RefreshStateEnum.TO_REFRESH // 状态置为拖动状态
        if (secondDragDirection) {
            // 下拉
            if (heightHeader > modelFly.initHeaderTitleHeight && secondIsTop) {
                // 顶部布局高度大于0，并且在顶部 - 顶部布局出来了并且持续下拉
                let dragOffsetY = abs(secondY - topDownY)
                if (dragOffsetY <= modelFly.initHeaderHeight) {
                    modelFly.headerHeight = dragOffsetY
                    modelFly.initAllHeaderHeight = modelFly.initHeaderTitleHeight + modelFly.headerHeight
                } else {
                    modelFly.headerHeight = modelFly.initHeaderHeight
                    modelFly.initAllHeaderHeight = modelFly.initHeaderTitleHeight + modelFly.headerHeight
                }
                if (isHeader) {
                    isHeader = false // 不可以绘制
                    modelFly.refreshHeaderCallback() // 调用回调方法
                }
            } else if (heightHeader <= modelFly.initHeaderTitleHeight && secondIsTop) {
                // 顶部布局高度小于等于0，并且在顶部 - 顶部布局刚出边界
                topDownY = secondY
                modelFly.headerHeight = 0.1 // 增加0.1顶部布局高度
                modelFly.initAllHeaderHeight = modelFly.initHeaderTitleHeight + modelFly.headerHeight
            } else if (heightHeader <= modelFly.initHeaderTitleHeight && !secondIsTop) {
                // 顶部布局高度小于等于0，并且不在顶部 - 顶部布局未出现并且持续下拉
                topDownY = secondY
            } else if (heightHeader > modelFly.initHeaderTitleHeight && !secondIsTop) {
                // 顶部布局高度小于等于大于0，并且不在顶部 - 错误状态
                modelFly.headerHeight = 0.0 // 重置顶部高度
                modelFly.initAllHeaderHeight = modelFly.initHeaderTitleHeight + modelFly.headerHeight
                topDownY = secondY
            }
        } else {
            // 上拉
            if (heightHeader <= modelFly.initHeaderTitleHeight && !secondIsTop) {
            } else {
                // 出现顶部布局的上拉
                modelFly.headerHeight = if ((modelFly.headerHeight - h) >= 0.0) {
                    // 顶部布局高度 = 上次顶部布局高度 - 这次滑动偏移量
                    modelFly.headerHeight - h
                } else {
                    0.0
                }
                modelFly.initAllHeaderHeight = modelFly.initHeaderTitleHeight + modelFly.headerHeight
            }
        }
    }

    /**
     * 手指抬起
     */
    func touchTypeUp(event: TouchEvent) {
        if (modelFly.refreshState == RefreshStateEnum.TO_REFRESH) {
            if (modelFly.headerHeight < modelFly.initHeaderHeight) {
                // 未滑动到指定位置
                notRefreshClose()
            } else {
                // 顶部刷新
                modelFly.refreshState = RefreshStateEnum.REFRESHING // 更改为刷新态
                modelFly.headerHeight = 0.0 // 重置头部高度
                modelFly.initAllHeaderHeight = modelFly.initHeaderTitleHeight + modelFly.headerHeight
                modelFly
                    .scroller
                    .scrollEdge(Edge.Top)
                // 头部布局开始刷新
                modelFly.topCallback(
                    {
                        =>
                        modelFly.refreshState = RefreshStateEnum.REFRESH_FINISH
                        // 刷新结束回调
                        Timer.once(0 * Duration.millisecond) {
                            refreshClose()
                        }
                    }
                )
            }
        }
    }
}

@Observed
public class SmartRefreshForFlyRefreshModel {
    var scroller: Scroller = Scroller() // 可滚动容器组件的控制器
    @Publish
    var refreshState: RefreshStateEnum = RefreshStateEnum.NONE_REFRESH // 刷新状态 - 内部判断不对外公开
    @Publish
    var refreshPosition: RefreshPositionEnum = RefreshPositionEnum.TOP // 判断是否需要下拉刷新和上拉加载 - 只有下拉加载。参数不公开
    @Publish
    var initRefreshing: Bool = true // 第一次进入页面是否下拉刷新，默认刷新
    @Publish
    var backgroundColor: Color = Color(0x33AAFF) // 刷新头部的背景色
    @Publish
    var backgroundShadowColor: Color = Color.WHITE // 刷新头部进度条颜色
    @Publish
    var initHeaderTitleHeight: Float64 = 200.0 // 下拉头部布局标题栏默认高度 - 头部最小的固定高度
    @Publish
    var initHeaderHeight: Float64 = 200.0 // 下拉头部布局默认高度 - 最多下拉的高度
    @Publish
    var headerHeight: Float64 = 0.0 // 实际头部刷新的高度 - 自动计算不对外公开
    @Publish
    var initAllHeaderHeight: Float64 = 0.0 // 下拉头部布局整体高度 - 不对外公开，下拉头部布局整体高度 = 下拉头部布局标题栏默认高度 + 实际头部刷新的高度
    var refreshHeaderCallback: () -> Unit = {
        =>
    } // 头部布局刷新时的回调 - 给头部布局使用不对外公开
    var topCallback: (() -> Unit) -> Unit = {
        callback: () -> Unit => ()
    } // 下拉刷新接口回调
    var isAnimationEnd: Bool = false
    var refreshCompleted: Bool = false
    /**
     * 设置第一次进入页面是否刷新
     *
     * @param initRefreshing 第一次进入页面是否刷新
     * @return SmartRefreshForFlyRefreshModel 当前对象
     */
    public func setNoInit(initRefreshing: Bool): SmartRefreshForFlyRefreshModel {
        this.initRefreshing = initRefreshing
        return this
    }

    /**
     * 设置刷新头部的背景色
     *
     * @param color 刷新头部的背景色
     * @return SmartRefreshForFlyRefreshModel 当前对象
     */
    public func setBackgroundColor(color: Color): SmartRefreshForFlyRefreshModel {
        this.backgroundColor = color
        return this
    }

    /**
     * 设置刷新头部进度条颜色
     *
     * @param backgroundShadowColor 刷新头部进度条颜色
     * @return SmartRefreshForFlyRefreshModel 当前对象
     */
    public func setBackgroundShadowColor(backgroundShadowColor: Color): SmartRefreshForFlyRefreshModel {
        this.backgroundShadowColor = backgroundShadowColor
        return this
    }

    /**
     * 设置下拉头部布局标题栏默认高度
     *
     * @param initHeaderTitleHeight 下拉头部布局标题栏默认高度
     * @return SmartRefreshForFlyRefreshModel 当前对象
     */
    public func setInitHeaderTitleHeight(initHeaderTitleHeight: Float64): SmartRefreshForFlyRefreshModel {
        this.initHeaderTitleHeight = initHeaderTitleHeight
        return this
    }

    /**
     * 设置下拉头部布局高度
     *
     * @param initHeaderHeight 下拉头部布局高度
     * @return SmartRefreshForFlyRefreshModel 当前对象
     */
    public func setInitHeaderHeight(initHeaderHeight: Float64): SmartRefreshForFlyRefreshModel {
        this.initHeaderHeight = initHeaderHeight
        return this
    }

    /**
     * 设置实际头部刷新的高度
     *
     * @param initHeaderHeight 实际头部刷新的高度
     * @return SmartRefreshForFlyRefreshModel 当前对象
     */
    public func setHeaderHeight(headerHeight: Float64): SmartRefreshForFlyRefreshModel {
        this.headerHeight = headerHeight
        return this
    }

    /**
     * 获取头部布局整体高度
     *
     * @return Float64 头部布局整体高度
     */
    func getInitAllHeaderHeight(): Float64 {
        this.initAllHeaderHeight = initHeaderTitleHeight + headerHeight
        return initAllHeaderHeight
    }

    /**
     * 获取头部布局整体高度
     *
     * @return Float64 头部布局整体高度
     */
    func setInitAllHeaderHeight(initAllHeaderHeight: Float64): SmartRefreshForFlyRefreshModel {
        this.initAllHeaderHeight = initAllHeaderHeight
        return this
    }

    /**
     * 设置头部布局刷新时的回调 - 给头部布局使用不对外公开
     *
     * @param refreshHeaderCallback 头部布局刷新时的回调
     * @return SmartRefreshForFlyRefreshModel 当前对象
     */
    func setRefreshHeaderCallback(refreshHeaderCallback: () -> Unit): SmartRefreshForFlyRefreshModel {
        this.refreshHeaderCallback = refreshHeaderCallback
        return this
    }

    /**
     * 设置下拉刷新接口回调
     *
     * @param topCallback 下拉刷新接口回调
     * @return SmartRefreshForFlyRefreshModel 当前对象
     */
    public func setTopCallback(topCallback: (() -> Unit) -> Unit): SmartRefreshForFlyRefreshModel {
        this.topCallback = topCallback
        return this
    }
}
