/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights reserved.
 */
package refreshlayout.game

import ohos.state_macro_manage.*

@Component
public class SmartRefreshForGame {
    @Link
    var modelGame: SmartRefreshForGameModel // model数据
    @BuilderParam
    var header: () -> Unit // 头部布局
    @BuilderParam
    var mainContent: () -> Unit // 内容布局
    @BuilderParam
    var footer: () -> Unit // 尾部布局
    @State
    var isSuccess: Bool = true // 刷新是否成功 - 默认成功
    var isHeader: Bool = true // 头部布局贝塞尔曲线绘制 - true:可以绘制，false：不可以绘制
    var fristY: Float64 = 0.0 // 上次滑动偏移量
    var secondY: Float64 = 0.0 // 这次滑动偏移量
    var fristDragDirection: Bool = true // 上次滑动的滑动方向 - true:下拉，false:上拉
    var secondDragDirection: Bool = false // 这次滑动的滑动方向 - true:下拉，false:上拉
    var fristIsTop: Bool = false // 上次滑动前是否到达顶部
    var secondIsTop: Bool = false // 这次滑动后是否到达顶部
    var topDownY: Float64 = 0.0 // 需要一直刷新的顶部偏移量，到顶部时不刷新
    var tmpYOffset: Float64 = 0.0 // 每次滑动的竖直方向布局滑动偏移量 - 实时刷新
    var translateY: Float64 = 0.0 // 自己坦克偏移Y轴高度
    var timer: ?Timer = Option<Timer>.None // 定时器 - 开子线程使用
    var downYValue: Float64 = 0.0 // 第一次按下时的y值

    protected override func aboutToAppear(): Unit {
        if (modelGame.initRefreshing) {
            //初始化刷新  头部允许刷新
            scrollerInit()
        }
    }

    protected override func aboutToDisappear() :Unit{
        refreshAndGameClose()
        timer?.cancel()
        timer = Option<Timer>.None
    }

    func build() {
        Flex(FlexParams(direction: FlexDirection.Column, alignItems: ItemAlign.Center, alignContent: FlexAlign.Center)) {
            Column() {
                Scroll(modelGame.scroller) {
                    Column() {
                        Flex() {
                            header()
                        }
                        .height(modelGame.headerHeight)
                        .backgroundColor(modelGame.backgroundColor)
                        .key("header_view")
                        mainContent()
                    }
                }
                .onWillScroll(
                    {
                        xOffset, yOffset, scrollState, scrollSource =>
                        // 处理固定头部时，下拉头部出来然后又上拉的情况
                        var y = yOffset
                        // 游戏中、游戏结束不能滑动
                        if (modelGame.gameState != GameStateEnum.NONE) {
                            // 固定顶部，顶部布局高度大于0，上拉偏移量，拖动状态。 - Scroll不滑动
                            y = 0.0
                        } else if (modelGame.refreshState == RefreshStateEnum.REFRESHING && modelGame.gameState == GameStateEnum
                            .NONE) {
                            // 动画中
                            y = 0.0
                        }
                        return OffsetResult(xOffset, y)
                    }
                )
                .friction(0.0)
                .scrollable(ScrollDirection.Vertical)
                .scrollBar(BarState.Off)
                .onTouch({event => touchEventFunction(event)})
            }
        }
        .width(100.percent)
        .height(100.percent)
    }

    func scrollerInit(): Unit {
        modelGame.headerHeight = modelGame.initHeaderHeight // 重置顶部布局高度
        modelGame.scroller.scrollEdge(Edge.Top) // 布局置顶
        modelGame.refreshState = RefreshStateEnum.REFRESHING // 更改刷新状态

        // 定时器页面跳转动画
        timer = Timer.once(
            550 * Duration.millisecond,
            {
                => launch {
                    modelGame.gameState = GameStateEnum.START // 更改游戏中

                    // 头部布局开始刷新
                    modelGame.topCallback(
                        {
                            bool =>
                            // 刷新成功失败的回调
                            if (bool) {
                                modelGame.gameText = modelGame.textLoadingFinish
                            } else {
                                modelGame.gameText = modelGame.textLoadingFailed
                            }
                            // 刷新结束回调
                            refreshClose()
                            timer?.cancel()
                            timer = Option<Timer>.None
                        }
                    )
                }
            }
        )
    }

    /**
     * 刷新结束
     */
    func refreshClose() {
        modelGame.refreshState = RefreshStateEnum.REFRESH_FINISH // 刷新状态更新 - 刷新结束

        // 刷新结束手指无触摸，直接结束游戏关闭头部
        match (modelGame.touchType) {
            case TouchType.Down | TouchType.Move => ()
            case _ => refreshAndGameClose()
        }
    }

    /**
     * 刷新结束并且游戏结束，重置数据状态
     */
    func refreshAndGameClose() {
        modelGame.gameText = modelGame.textLoading // 重置游戏页面文本
        modelGame.refreshState = RefreshStateEnum.NONE_REFRESH // 刷新状态更新 - 重置初始状态
        modelGame.gameState = GameStateEnum.NONE // 游戏状态更新 - 重置初始状态
        modelGame.headerHeight = 0.0 // 头部实际高度置为0
    }

    /**
     * touch事件
     */
    func touchEventFunction(event: TouchEvent): Unit {
        tmpYOffset = modelGame.scroller.currentOffset().yOffset // 每次滑动的竖直方向布局滑动偏移量 - 实时刷新
        modelGame.touchType = event.eventType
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
        downYValue = event.touches[0].y // 记录按下时的y值
        fristY = event.touches[0].y // 每次滑动前移动偏移量
        topDownY = event.touches[0].y // 需要一直刷新的顶部偏移量，到顶部时不刷新
    }

    /**
     * 手指移动
     */
    func touchTypeMove(event: TouchEvent) {
        let componentInfoHeader: ComponentInfo = ComponentUtils.getRectangleById("header_view")
        let heightHeader: Float64 = px2vp(Float64(componentInfoHeader.size.height).px).getOrThrow().value // 顶部布局高度
//        let heightHeader: Float64 = modelGame.headerHeight

        modelGame.downY = event.touches[0].y - downYValue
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
        if (modelGame.refreshState == RefreshStateEnum.NONE_REFRESH && modelGame.gameState == GameStateEnum.NONE) {
            // 未开始滑动并且游戏未开始 - 第一次开始滚动
            modelGame.refreshState = RefreshStateEnum.TO_REFRESH // 状态置为拖动状态
            modelGame.gameText = modelGame.textLoading
        } else if (modelGame.refreshState == RefreshStateEnum.NONE_REFRESH && modelGame.gameState == GameStateEnum.START) {
            // 未开始滑动并且游戏中 - 错误状态
            refreshAndGameClose()
        } else if (modelGame.refreshState == RefreshStateEnum.NONE_REFRESH && modelGame.gameState == GameStateEnum.END) {
            // 未开始滑动并且游戏结束 - 错误状态
            refreshAndGameClose()
        } else if (modelGame.refreshState == RefreshStateEnum.TO_REFRESH && modelGame.gameState == GameStateEnum.NONE) {
            // 滑动中并且游戏未开始 - 第一次滚动中
            if (secondDragDirection) {
                // 下拉
                if (heightHeader > 0.0 && secondIsTop) {
                    // 顶部布局高度大于0，并且在顶部 - 顶部布局出来了并且持续下拉
                    let dragOffsetY = abs(secondY - topDownY)
                    if (dragOffsetY <= modelGame.initHeaderHeight) {
                        modelGame.headerHeight = dragOffsetY
                    } else {
                        modelGame.headerHeight = modelGame.initHeaderHeight + pow(
                            dragOffsetY - modelGame.initHeaderHeight, 0.8)
                    }
                } else if (heightHeader <= 0.0 && secondIsTop) {
                    // 顶部布局高度小于等于0，并且在顶部 - 顶部布局刚出边界
                    topDownY = secondY
                    modelGame.headerHeight = 0.1 // 增加0.1顶部布局高度
                } else if (heightHeader <= 0.0 && !secondIsTop) {
                    // 顶部布局高度小于等于0，并且不在顶部 - 顶部布局未出现并且持续下拉
                    topDownY = secondY
                } else if (heightHeader > 0.0 && !secondIsTop) {
                    // 顶部布局高度小于等于大于0，并且不在顶部 - 错误状态
                }
            } else {
                // 上拉
                if (heightHeader > 0.0 || secondIsTop) {
                    // 出现顶部布局的上拉
                    modelGame.headerHeight = if ((modelGame.headerHeight - h) >= 0.0) {
                        // 顶部布局高度 = 上次顶部布局高度 - 这次滑动偏移量
                        modelGame.headerHeight - h
                    } else {
                        0.0
                    }
                } else {
                    // 未出现顶部布局的上拉
                }
            }
        } else if (modelGame.refreshState == RefreshStateEnum.TO_REFRESH && modelGame.gameState == GameStateEnum.START) {
            // 滑动中并且游戏中 - 错误状态
            refreshAndGameClose()
        } else if (modelGame.refreshState == RefreshStateEnum.TO_REFRESH && modelGame.gameState == GameStateEnum.END) {
            // 滑动中并且游戏结束 - 错误状态
            refreshAndGameClose()
        } else if (modelGame.refreshState == RefreshStateEnum.REFRESHING && modelGame.gameState == GameStateEnum.NONE) {
            // 刷新中并且游戏未开始 - 动画中
        } else if (modelGame.refreshState == RefreshStateEnum.REFRESHING && modelGame.gameState == GameStateEnum.START) {
            // 刷新中并且游戏中 - 刷新中并且游戏中
            var moveY = if (secondDragDirection) {
                h
            } else {
                -h
            }
            onMoveYStateChange(moveY)
        } else if (modelGame.refreshState == RefreshStateEnum.REFRESHING && modelGame.gameState == GameStateEnum.END) {
            // 刷新中并且游戏结束 - 刷新中并且游戏结束
        } else if (modelGame.refreshState == RefreshStateEnum.REFRESH_FINISH && modelGame.gameState == GameStateEnum.NONE) {
            // 刷新结束并且游戏未开始 - 错误状态
            refreshAndGameClose()
        } else if (modelGame.refreshState == RefreshStateEnum.REFRESH_FINISH && modelGame.gameState == GameStateEnum.START) {
            // 刷新结束并且游戏中 - 刷新结束并且还在游戏中
            var moveY = if (secondDragDirection) {
                h
            } else {
                -h
            }
            onMoveYStateChange(moveY)
        } else if (modelGame.refreshState == RefreshStateEnum.REFRESH_FINISH && modelGame.gameState == GameStateEnum.END) {
            // 刷新结束并且游戏结束 - 整体结束
            var moveY = if (secondDragDirection) {
                h
            } else {
                -h
            }
            onMoveYStateChange(moveY)
        }
    }

    /**
     * 手指抬起
     */
    func touchTypeUp(event: TouchEvent) {
        if (modelGame.refreshState == RefreshStateEnum.NONE_REFRESH && modelGame.gameState == GameStateEnum.NONE) {
            // 未开始滑动并且游戏未开始 - 第一次开始滚动
        } else if (modelGame.refreshState == RefreshStateEnum.NONE_REFRESH && modelGame.gameState == GameStateEnum.START) {
            // 未开始滑动并且游戏中 - 错误状态
        } else if (modelGame.refreshState == RefreshStateEnum.NONE_REFRESH && modelGame.gameState == GameStateEnum.END) {
            // 未开始滑动并且游戏结束 - 错误状态
        } else if (modelGame.refreshState == RefreshStateEnum.TO_REFRESH && modelGame.gameState == GameStateEnum.NONE) {
            // 滑动中并且游戏未开始 - 第一次滚动中
            if (modelGame.headerHeight < modelGame.initHeaderHeight) {
                // 未滑动到指定位置,本次不刷新不出游戏
                refreshAndGameClose()
            } else {
                // 顶部刷新
                modelGame.headerHeight = modelGame.initHeaderHeight // 重置顶部布局高度
                modelGame.refreshState = RefreshStateEnum.REFRESHING // 更改刷新状态 - 刷新中
                modelGame.scroller.scrollEdge(Edge.Top) // 布局置顶

                // 定时器页面跳转动画
                timer = Timer.once(
                    550 * Duration.millisecond,
                    {
                        => launch {
                            modelGame.gameState = GameStateEnum.START // 更改游戏中

                            // 头部布局开始刷新
                            modelGame.topCallback(
                                {
                                    bool =>
                                    // 刷新成功失败的回调
                                    if (bool) {
                                        modelGame.gameText = modelGame.textLoadingFinish
                                    } else {
                                        modelGame.gameText = modelGame.textLoadingFailed
                                    }
                                    // 刷新结束回调
                                    refreshClose()
                                    timer?.cancel()
                                    timer = Option<Timer>.None
                                }
                            )
                        }
                    }
                )
            }
        } else if (modelGame.refreshState == RefreshStateEnum.TO_REFRESH && modelGame.gameState == GameStateEnum.START) {
            // 滑动中并且游戏中 - 错误状态
        } else if (modelGame.refreshState == RefreshStateEnum.TO_REFRESH && modelGame.gameState == GameStateEnum.END) {
            // 滑动中并且游戏结束 - 错误状态
        } else if (modelGame.refreshState == RefreshStateEnum.REFRESHING && modelGame.gameState == GameStateEnum.NONE) {
            // 刷新中并且游戏未开始 - 动画中
        } else if (modelGame.refreshState == RefreshStateEnum.REFRESHING && modelGame.gameState == GameStateEnum.START) {
            // 刷新中并且游戏中 - 刷新中并且游戏中
        } else if (modelGame.refreshState == RefreshStateEnum.REFRESHING && modelGame.gameState == GameStateEnum.END) {
            // 刷新中并且游戏结束 - 刷新中并且游戏结束
        } else if (modelGame.refreshState == RefreshStateEnum.REFRESH_FINISH && modelGame.gameState == GameStateEnum.NONE) {
            // 刷新结束并且游戏未开始 - 错误状态
            refreshAndGameClose()
        } else if (modelGame.refreshState == RefreshStateEnum.REFRESH_FINISH && modelGame.gameState == GameStateEnum.START) {
            // 刷新结束并且游戏中 - 刷新结束并且还在游戏中
            refreshAndGameClose()
        } else if (modelGame.refreshState == RefreshStateEnum.REFRESH_FINISH && modelGame.gameState == GameStateEnum.END) {
            // 刷新结束并且游戏结束 - 整体结束
            refreshAndGameClose()
        }
    }

    /**
     * 游戏中，手指滑动坦克跟随滑动
     */
    func onMoveYStateChange(moveY: Float64) {
        translateY = translateY + moveY // 偏移量
        if (translateY <= 0.0) {
            // 小于0，最小值等于0
            modelGame.myPlainY = 0.0
        } else if (translateY >= modelGame.initHeaderHeight - modelGame.myPlainSize) {
            // 大于最大值时，等于最大值
            modelGame.myPlainY = modelGame.initHeaderHeight - modelGame.myPlainSize
        } else {
            // 偏移距离
            modelGame.myPlainY = translateY
        }
    }
}

@Observed
public class SmartRefreshForGameModel {
    var scroller: Scroller = Scroller() // 可滚动容器组件的控制器
    @Publish
    var touchType: TouchType = TouchType.Unknown // 手指按下状态
    @Publish
    var refreshState: RefreshStateEnum = RefreshStateEnum.NONE_REFRESH // 刷新状态 - 内部判断不对外公开
    @Publish
    var gameState: GameStateEnum = GameStateEnum.NONE // 游戏状态 - 内部判断不对外公开
    @Publish
    var refreshPosition: RefreshPositionEnum = RefreshPositionEnum.TOP // 判断是否需要下拉刷新和上拉加载 - 只有下拉加载。参数不公开
    @Publish
    var initRefreshing: Bool = true // 第一次进入页面是否下拉刷新，默认刷新
    @Publish
    var myPlainY: Float64 = 0.0 // 自己坦克移动位移
    @Publish
    var backgroundColor: Color = Color(0x33AAFF) // 刷新头部的背景色
    @Publish
    var backgroundShadowColor: Color = Color.WHITE // 刷新头部进度条颜色
    @Publish
    var initHeaderHeight: Float64 = 200.0 // 下拉头部布局默认高度 - 最多下拉的高度
    @Publish
    var headerHeight: Float64 = 0.0 // 实际头部刷新的高度 - 自动计算不对外公开
    var topCallback: ((Bool) -> Unit) -> Unit = {
        callback: (Bool) -> Unit => ()
    } // 下拉刷新接口回调
    var textGameOver: String = '游戏结束' // 游戏结束文本
    var textLoading: String = '玩个游戏解解闷' // 游戏开始文本
    var textLoadingFinish: String = '刷新完成' // 刷新结束成功文本
    var textLoadingFailed: String = '刷新失败' // 刷新结束失败文本
    var maskTextTopPull: String = '下拉开始游戏!' // 刷新前下拉未到指定位置文本
    var maskTextTopRelease: String = '释放立刻开始!' // 刷新前下拉到指定位置文本
    var maskTextBottom: String = '上下滑动控制游戏' // 刷新前下拉文本
    var myPlainSize: Float64 = 60.0 // 自己坦克高度
    var enemyPlainSize: Float64 = 50.0 // 敌人坦克高度
    var bulletSize: Float64 = 20.0 // 子弹高度
    @Publish
    var maskTextSizeTop: Float64 = 20.0 // 文字大小
    @Publish
    var maskTextSizeBottom: Float64 = 20.0 // 文字大小
    @Publish
    var gameText: String = "" // 游戏界面显示文字 - 内部使用不对外公开
    @Publish
    var downY: Float64 = 0.0
    var isNotifyFinish: Bool = false
    var isFinishSuccess: Bool = true

    /**
     * 设置第一次进入页面是否刷新
     *
     * @param initRefreshing 第一次进入页面是否刷新
     * @return SmartRefreshForGameModel 当前对象
     */
    public func setNoInit(initRefreshing: Bool): SmartRefreshForGameModel {
        this.initRefreshing = initRefreshing
        return this
    }

    /**
     * 设置刷新头部的背景色
     *
     * @param color 刷新头部的背景色
     * @return SmartRefreshForGameModel 当前对象
     */
    public func setBackgroundColor(color: Color): SmartRefreshForGameModel {
        this.backgroundColor = color
        return this
    }

    /**
     * 设置下拉头部布局高度
     *
     * @param initHeaderHeight 下拉头部布局高度
     * @return SmartRefreshForGameModel 当前对象
     */
    public func setInitHeaderHeight(initHeaderHeight: Float64): SmartRefreshForGameModel {
        this.initHeaderHeight = initHeaderHeight
        return this
    }

    /**
     * 设置实际头部刷新的高度
     *
     * @param initHeaderHeight 实际头部刷新的高度
     * @return SmartRefreshForGameModel 当前对象
     */
    public func setHeaderHeight(headerHeight: Float64): SmartRefreshForGameModel {
        this.headerHeight = headerHeight
        return this
    }

    /**
     * 设置下拉刷新接口回调
     *
     * @param topCallback 下拉刷新接口回调
     * @return SmartRefreshForGameModel 当前对象
     */
    public func setTopCallback(topCallback: ((Bool) -> Unit) -> Unit): SmartRefreshForGameModel {
        this.topCallback = topCallback
        return this
    }
}
