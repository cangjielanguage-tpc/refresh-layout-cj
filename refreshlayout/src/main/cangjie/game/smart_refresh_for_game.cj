/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights reserved.
 */
package refreshlayout.game

import ohos.state_macro_manage.*

@Component
public class SmartRefreshForGame {
    @Link
    var modelGame: SmartRefreshForGameModel
    @BuilderParam
    var header: () -> Unit
    @BuilderParam
    var mainContent: () -> Unit
    @BuilderParam
    var footer: () -> Unit
    var intervalId: ?Timer = Option<Timer>.None
    var intervalId2: ?Timer = Option<Timer>.None
    var intervalId3: ?Timer = Option<Timer>.None
    var intervalId4: ?Timer = Option<Timer>.None
    var touchDownY: Float64 = 0.0
    var isMoveTopEnd: Bool = true
    @State
    var marginTop: Float64 = 0.0
    var marginTopMax: Float64 = 0.0
    var isClick: Bool = false
    var index: Int64 = 0
    var toDown: Bool = false

    protected override func aboutToAppear() {
        marginTop = -modelGame.initHeaderHeight
        modelGame.setRefreshCallback(
            {
                => launch {
                    let that = this
                    if (!isClick) {
                        isClick = true
                        Timer.once(
                            3000 * Duration.millisecond,
                            {
                                =>
                                isClick = false
                                if (!modelGame.isTouchMove) {
                                    finishRefreshFunction()
                                }
                            }
                        )
                        modelGame.topCallback(
                            {
                                =>
                                modelGame.isFinishSuccess = true
                                modelGame.isNotifyFinish = 1
                            }
                        )
                    }
                }
            })
        Timer.once(100 * Duration.millisecond) {
            => autoRefresh()
        }
        index = index
    }

    func autoRefresh() {
        if (marginTop <= -modelGame.initHeaderHeight) {
            intervalId4 = Timer.repeat(Duration.Zero, 1 * Duration.millisecond,
                {
                    => if (marginTop <= 0.0) {
                        marginTop += 20.0
                        modelGame.refreshState = 1
                    } else {
                        marginTop = 0.0
                        modelGame.refreshState = 2
                        if (modelGame.isNotifyFinish == 0) {
                            modelGame.refreshCallback()
                        }
                        intervalId4?.cancel()
                        intervalId4 = Option<Timer>.None
                    }
                })
        }
    }

    func finishRefreshFunction() {
        if (modelGame.refreshState == 0) {
            return
        }
        if (marginTop < 0.0) {
            return
        }
        intervalId2 = Timer.repeatDuring(
            330 * Duration.millisecond,
            500 * Duration.millisecond,
            30 * Duration.millisecond,
            {
                => if (marginTop > -modelGame.initHeaderHeight) {
                    marginTop -= 20.0
                    modelGame.refreshState = 1
                } else {
                    marginTop = -modelGame.initHeaderHeight
                    modelGame.refreshState = 0
                    modelGame.isNotifyFinish = 0
                    intervalId?.cancel()
                    intervalId = Option<Timer>.None
                    intervalId2?.cancel()
                    intervalId2 = Option<Timer>.None
                    intervalId3?.cancel()
                    intervalId3 = Option<Timer>.None
                    intervalId4?.cancel()
                    intervalId4 = Option<Timer>.None
                }
            }
        )
    }

    func touchUpInsufficientCycle(): Unit {
        Timer.once(
            1 * Duration.millisecond,
            {
                => if (marginTop > -modelGame.initHeaderHeight) {
                    marginTop = marginTop - 20.0
                    touchUpInsufficientCycle()
                } else {
                    marginTop = -modelGame.initHeaderHeight
                    modelGame.refreshState = 0
                }
            }
        )
    }

    func build() {
        Flex(FlexParams(direction: FlexDirection.Column, alignItems: ItemAlign.Center, alignContent: FlexAlign.Center)) {
            Column() {
                header()
                Scroll() {
                    Column() {
                        mainContent()
                    }
                }
                    .onScrollEdge({
                        edge => match (edge) {
                            case Edge.Top => isMoveTopEnd = true
                            case _ => ()
                        }
                    })
                    .onTouch(
                        {
                            event =>
                            let that = this
                            let moveY = event.touches[0].y
                            match (event.eventType) {
                                case TouchType.Down => touchDownY = moveY
                                case TouchType.Move =>
                                    let moveDistance = moveY - touchDownY
                                    if (0.0 <= (moveY - touchDownY)) {
                                        toDown = true
                                    } else {
                                        toDown = false
                                    }
                                    modelGame.downY = moveDistance
                                    modelGame.isTouchMove = true
                                    if (!(modelGame.refreshState == 2)) {
                                        if (moveDistance >= 0.0) {
                                            marginTop = -(modelGame.initHeaderHeight - moveDistance)
                                            if (isMoveTopEnd) {
                                                modelGame.refreshState = 1
                                            }
                                        } else {
                                            isMoveTopEnd = false
                                        }
                                    }
                                case TouchType.Up =>
                                    if (marginTop < 0.0) {
                                        intervalId3 = Timer.repeatDuring(
                                            220 * Duration.millisecond,
                                            Duration.Zero,
                                            1 * Duration.millisecond,
                                            {
                                                => if (marginTop > -modelGame.initHeaderHeight) {
                                                    marginTop = marginTop - 20.0
                                                } else {
                                                    marginTop = -modelGame.initHeaderHeight
                                                    modelGame.refreshState = 0
                                                    intervalId3?.cancel()
                                                    intervalId3 = Option<Timer>.None
                                                }
                                            }
                                        )
                                    } else {
                                        modelGame.isTouchMove = false
                                        // 结束后是true，游戏页面没有收回去
                                        if (modelGame.isNotifyFinish == 1) {
                                            finishRefreshFunction()
                                        }
                                        if (marginTop >= 0.0) {
                                            let tempHeight: Float64 = marginTop / 10.0 + 0.1
                                            marginTop = 0.0
                                            modelGame.refreshState = 2
                                            if (modelGame.isNotifyFinish == 0) {
                                                this.modelGame.refreshCallback()
                                            }
                                            intervalId2 = Timer.repeat(
                                                Duration.Zero,
                                                1 * Duration.millisecond,
                                                {
                                                    => if (marginTop > 0.0 && (marginTop - tempHeight) > 0.0) {
                                                        marginTop = marginTop - tempHeight
                                                    } else {
                                                        marginTop = 0.0
                                                        modelGame.refreshState = 2
                                                        if (modelGame.isNotifyFinish == 0) {
                                                            this.modelGame.refreshCallback()
                                                        }
                                                        intervalId2?.cancel()
                                                        intervalId2 = Option<Timer>.None
                                                    }
                                                }
                                            )
                                        }
                                    }
                                case _ => ()
                            }
                        }
                    )
                    .onWillScroll(
                        {
                            xOffset, yOffset, scrollState, scrollSource =>
                            var y = yOffset
                            if (marginTopMax == 0.0) {
                                marginTopMax = marginTop
                            }
                            if (marginTopMax >= marginTop && toDown) {
                                y = 0.0
                            } else {
                                marginTopMax = marginTop
                            }
                            return OffsetResult(xOffset, y)
                        }
                    )
            }.margin(top: marginTop)
        }.width(100.percent).height(100.percent)
    }
}

@Observed
public class SmartRefreshForGameModel {
    @Publish
    var finishRefresh1: () -> Unit = {
        =>
    }
    @Publish
    var autoRefresh1: () -> Unit = {
        =>
    }
    @Publish
    var isTouchMove: Bool = false
    @Publish
    var isNotifyFinish: Int8 = 0

    @Publish
    var downY: Float64 = 0.0
    var backgroundColor: Color = Color.GRAY
    @Publish
    var initHeaderHeight: Float64 = 200.0
    var refreshCallback: () -> Unit = {
        =>
    }
    @Publish
    var refreshState: Int64 = 0
    @Publish
    var textGameOver: String = '游戏结束'
    @Publish
    var textLoading: String = '玩个游戏解解闷'
    @Publish
    var textLoadingFinish: String = '刷新完成'
    @Publish
    var textLoadingFailed: String = '刷新失败'
    @Publish
    var maskTextTopPull: String = '下拉开始游戏!'
    @Publish
    var maskTextTopRelease: String = '释放立刻开始!'
    @Publish
    var maskTextBottom: String = '上下滑动控制游戏'
    @Publish
    var maskTextSizeTop: Float64 = 20.0
    @Publish
    var maskTextSizeBottom: Float64 = 20.0
    @Publish
    var blockHorizontalNum: Float64 = 3.0
    @Publish
    var ballSpeed: Float64 = 3.0
    @Publish
    var isFinishSuccess: Bool = true
    @Publish
    var topCallback: (() -> Unit) -> Unit = {
        callback: () -> Unit => ()
    }

    public func setTopCallback(topCallback: (() -> Unit) -> Unit) {
        this.topCallback = topCallback
    }

    func getDownY(): Float64 {
        return this.downY
    }

    public func setDownY(downY: Float64) {
        return this.downY = downY
    }

    public func setBackgroundColor(color: Color): SmartRefreshForGameModel {
        this.backgroundColor = color
        return this
    }

    public func getBackgroundColor(): Color {
        return this.backgroundColor
    }

    public func setHeaderHeight(height: Float64): SmartRefreshForGameModel {
        this.initHeaderHeight = height
        return this
    }

    func getHeaderHeight(): Float64 {
        return this.initHeaderHeight
    }

    public func setRefreshCallback(callback: () -> Unit): SmartRefreshForGameModel {
        this.refreshCallback = callback
        return this
    }

    func getRefreshState(): Int64 {
        return this.refreshState
    }

    public func setTextGameOver(str: String): SmartRefreshForGameModel {
        this.textGameOver = str
        return this
    }

    func getTextGameOver(): String {
        return this.textGameOver
    }

    public func setTextLoading(str: String): SmartRefreshForGameModel {
        this.textLoading = str
        return this
    }

    func getTextLoading(): String {
        return this.textLoading
    }

    public func setTextLoadingFinish(str: String): SmartRefreshForGameModel {
        this.textLoadingFinish = str
        return this
    }

    func getTextLoadingFinish(): String {
        return this.textLoadingFinish
    }

    public func setTextLoadingFailed(str: String): SmartRefreshForGameModel {
        this.textLoadingFailed = str
        return this
    }

    func getTextLoadingFailed(): String {
        return this.textLoadingFailed
    }

    public func finishRefresh(isSuccess: Bool) {
        this.isFinishSuccess = isSuccess
        this.isNotifyFinish = 1
        if (!this.isTouchMove) {
            this.finishRefresh1()
        }
    }

    public func autoRefresh() {
        this.autoRefresh1()
    }

    func getMaskTextTopPull(): String {
        return this.maskTextTopPull
    }

    func getMaskTextTopRelease(): String {
        return this.maskTextTopRelease
    }

    func getMaskTextBottom(): String {
        return this.maskTextBottom
    }

    func getMaskTextSizeTop(): Float64 {
        return this.maskTextSizeTop
    }

    func getMaskTextSizeBottom(): Float64 {
        return this.maskTextSizeBottom
    }

    public func setMaskTextTopPull(maskTextTopPull: String): SmartRefreshForGameModel {
        this.maskTextTopPull = maskTextTopPull
        return this
    }

    public func setMaskTextTopRelease(maskTextTopRelease: String): SmartRefreshForGameModel {
        this.maskTextTopRelease = maskTextTopRelease
        return this
    }

    public func setMaskTextBottom(maskTextBottom: String): SmartRefreshForGameModel {
        this.maskTextBottom = maskTextBottom
        return this
    }

    public func setMaskTextSizeTop(maskTextSizeTop: Float64): SmartRefreshForGameModel {
        this.maskTextSizeTop = maskTextSizeTop
        return this
    }

    public func setMaskTextSizeBottom(maskTextSizeBottom: Float64): SmartRefreshForGameModel {
        this.maskTextSizeBottom = maskTextSizeBottom
        return this
    }

    public func setBlockHorizontalNum(blockHorizontalNum: Float64): SmartRefreshForGameModel {
        if (blockHorizontalNum > 10.0) {
            this.blockHorizontalNum = 10.0
        }
        if (blockHorizontalNum < 1.0) {
            this.blockHorizontalNum = 1.0
        }
        return this
    }

    func getBlockHorizontalNum(): Float64 {
        return this.blockHorizontalNum
    }

    public func setBallSpeed(ballSpeed: Float64): SmartRefreshForGameModel {
        if (ballSpeed > 9.0) {
            this.ballSpeed = 9.0
        }
        if (ballSpeed < 1.0) {
            this.ballSpeed = 1.0
        }
        return this
    }

    func getBallSpeed(): Float64 {
        return this.blockHorizontalNum
    }
}
