/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights resvered.
 */
package smartrefresh.toprefresh

import ohos.state_macro_manage.*
import std.time.*
import std.sync.*
import std.math.{abs, pow}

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
    var isClick: Bool = false
    var index: Int64 = 0

    protected open func aboutToAppear() {
        marginTop = -modelGame.initHeaderHeight
        modelGame.setRefreshCallback(
            {
                =>
                let that = this
                if (!isClick) {
                    isClick = true
                    Timer.once(3000 * Duration.millisecond) {
                        =>
                        isClick = false
                        modelGame.isFinishSuccess = true
                        modelGame.isNotifyFinish = true
                        if (!modelGame.isTouchMove) {
                            finishRefreshFunction()
                        }
                    }
                }
            }
        )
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
                    if (!modelGame.isNotifyFinish) {
                        modelGame.refreshCallback()
                    }
                    if (intervalId4.isSome()) {
                        intervalId4.getOrThrow().cancel()
                        intervalId4 = Option<Timer>.None
                    }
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
        intervalId = Timer.repeat(Duration.Zero, 1 * Duration.millisecond,
            {
            => if (marginTop > -modelGame.initHeaderHeight) {
                marginTop -= 20.0
                modelGame.refreshState = 1
            } else {
                modelGame.refreshState = 0
                marginTop = -modelGame.initHeaderHeight
                modelGame.isNotifyFinish = false
                if (intervalId.isSome()) {
                    intervalId.getOrThrow().cancel()
                    intervalId = Option<Timer>.None
                }
            }
        })
    }

    func build() {
        Flex(FlexParams(direction: FlexDirection.Column, alignItems: ItemAlign.Center, alignContent: FlexAlign.Center)) {
            Column() {
                header()
                Scroll() {
                    Column() {
                        mainContent()
                    }
                }.onScrollEdge(
                    {
                    edge => match (edge) {
                        case Edge.Top => isMoveTopEnd = true
                        case _ => Hilog.info(0x0000, "SmartRefreshForGame", "edge is not top")
                    }
                }).onTouch(
                    {
                        event =>
                        let that = this
                        let moveY = event.touches[0].y
                        match (event.eventType) {
                            case TouchType.Down => that.touchDownY = moveY
                            case TouchType.Move =>
                                let moveDistance = moveY - touchDownY
                                that.modelGame.downY = moveDistance
                                that.modelGame.isTouchMove = true
                                if (that.marginTop != 0.0) {
                                    if (moveDistance >= 0.0 && that.isMoveTopEnd) {
                                        that.marginTop = -(that.modelGame.initHeaderHeight - moveDistance)
                                        that.modelGame.refreshState = 1
                                    } else {
                                        that.isMoveTopEnd = false
                                    }
                                }
                            case TouchType.Up => if (that.marginTop < 0.0) {
                                that.intervalId3 = Timer.repeat(
                                    Duration.Zero,
                                    1 * Duration.millisecond,
                                    {
                                        => if (that.marginTop > -that.modelGame.initHeaderHeight) {
                                            that.marginTop = that.marginTop - 20.0
                                        } else {
                                            that.marginTop = 0.0 - that.modelGame.initHeaderHeight
                                            that.modelGame.refreshState = 0
                                            if (intervalId3.isSome()) {
                                                intervalId3.getOrThrow().cancel()
                                                intervalId3 = Option<Timer>.None
                                            }
                                        }
                                    }
                                )
                            } else {
                                modelGame.isTouchMove = false
                                if (modelGame.isNotifyFinish) {
                                    finishRefreshFunction()
                                }
                                if (marginTop >= 0.0) {
                                    intervalId2 = Timer.repeat(
                                        Duration.Zero,
                                        1 * Duration.millisecond,
                                        {
                                            => if (that.marginTop > 0.0) {
                                                that.marginTop = that.marginTop - 20.0
                                            } else {
                                                that.marginTop = 0.0
                                                that.modelGame.refreshState = 2
                                                if (!this.modelGame.isNotifyFinish) {
                                                    this.modelGame.refreshCallback()
                                                }
                                                if (intervalId2.isSome()) {
                                                    intervalId2.getOrThrow().cancel()
                                                    intervalId2 = Option<Timer>.None
                                                }
                                            }
                                        }
                                    )
                                }
                            }
                            case _ => if (intervalId.isSome()) {
                                "TouchType is Unknown"
                            }
                        }
                    }
                )
            }.margin(top: this.marginTop)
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
    var isNotifyFinish: Bool = false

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

    func getDownY(): Float64 {
        return this.downY
    }

    func setDownY(downY: Float64) {
        return this.downY = downY
    }

    public func setBackgroundColor(color: Color): SmartRefreshForGameModel {
        this.backgroundColor = color
        return this
    }

    public func getBackgroundColor(): Color {
        return this.backgroundColor
    }

    func setHeaderHeight(height: Float64): SmartRefreshForGameModel {
        this.initHeaderHeight = height
        return this
    }

    func getHeaderHeight(): Float64 {
        return this.initHeaderHeight
    }

    func setRefreshCallback(callback: () -> Unit): SmartRefreshForGameModel {
        this.refreshCallback = callback
        return this
    }

    func getRefreshState(): Int64 {
        return this.refreshState
    }

    func setTextGameOver(str: String): SmartRefreshForGameModel {
        this.textGameOver = str
        return this
    }

    func getTextGameOver(): String {
        return this.textGameOver
    }

    func setTextLoading(str: String): SmartRefreshForGameModel {
        this.textLoading = str
        return this
    }

    func getTextLoading(): String {
        return this.textLoading
    }

    func setTextLoadingFinish(str: String): SmartRefreshForGameModel {
        this.textLoadingFinish = str
        return this
    }

    func getTextLoadingFinish(): String {
        return this.textLoadingFinish
    }

    func setTextLoadingFailed(str: String): SmartRefreshForGameModel {
        this.textLoadingFailed = str
        return this
    }

    func getTextLoadingFailed(): String {
        return this.textLoadingFailed
    }

    func finishRefresh(isSuccess: Bool) {
        this.isFinishSuccess = isSuccess
        this.isNotifyFinish = true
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

    func setMaskTextTopPull(maskTextTopPull: String): SmartRefreshForGameModel {
        this.maskTextTopPull = maskTextTopPull
        return this
    }

    func setMaskTextTopRelease(maskTextTopRelease: String): SmartRefreshForGameModel {
        this.maskTextTopRelease = maskTextTopRelease
        return this
    }

    func setMaskTextBottom(maskTextBottom: String): SmartRefreshForGameModel {
        this.maskTextBottom = maskTextBottom
        return this
    }

    func setMaskTextSizeTop(maskTextSizeTop: Float64): SmartRefreshForGameModel {
        this.maskTextSizeTop = maskTextSizeTop
        return this
    }

    func setMaskTextSizeBottom(maskTextSizeBottom: Float64): SmartRefreshForGameModel {
        this.maskTextSizeBottom = maskTextSizeBottom
        return this
    }

    func setBlockHorizontalNum(blockHorizontalNum: Float64): SmartRefreshForGameModel {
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

    func setBallSpeed(ballSpeed: Float64): SmartRefreshForGameModel {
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
