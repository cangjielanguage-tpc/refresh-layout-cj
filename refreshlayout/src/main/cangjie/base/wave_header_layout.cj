/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights reserved.
 */
package refreshlayout.base

import ohos.state_macro_manage.*
import ohos.hilog.Hilog
import ohos.system_date_time.SystemDateTime

@Component
public class WaveSwipe {
    //    @State
    //    var refresh: Bool = false
    @Link
    var model: BaseModel
    @State
    var headerModel: WaveSwipeModel = WaveSwipeModel().initDate()
    private var touchMoveHeight: Float64 = 0.0
    @State
    var pathCmd: String = ""
    @State
    var dragPathCmd: String = ""
    @State
    var dragUpFlag: Bool = true
    private var dragBottomCirclePathCmd: String = ""
    private var lastYOffset: Float64 = 0.0
    private var maxRangeHeight: Float64 = 0.0

    private var firstOffsetX: Float64 = 0.0
    private var firstOffsetY: Float64 = 0.0

    private var secondOffsetX: Float64 = 0.0
    private var secondOffsetY: Float64 = 0.0

    private var thirdOffsetX: Float64 = 0.0
    private var thirdOffsetY: Float64 = 0.0

    private var fourOffsetX: Float64 = 0.0
    private var fourOffsetY: Float64 = 0.0

    private var fiveOffsetX: Float64 = 0.0
    private var fiveOffsetY: Float64 = 0.0

    private var sixOffsetX: Float64 = 0.0
    private var sevenOffsetX: Float64 = 0.0
    private var eightOffsetX: Float64 = 0.0

    private var refreshStateId: Float64 = 0.0
    private var onlyInsert: Bool = false
    private var stopIntervalID: Float64 = 0.0
    private var drawIntervalId: ?Timer = Option<Timer>.None

    private var dragBottomCircleRadius: Float64 = 50.0
    private var dragRefreshData: WaveSwipeModel = WaveSwipeModel()

    private var ArrowRadius: Float64 = 30.0
    private var arrowAngle: Float64 = 45.0
    private var arrowPathCmd: String = ""
    private var arrowAngleFlag: Int8 = 0
    private var arrowPositionStartX: Float64 = 65.0
    private var arrowPositionStartY: Float64 = 150.0
    private var arrowDragDown_TopPointEndX: Float64 = 0.0
    private var arrowDragDown_TopPointEndY: Float64 = 0.0
    private var arrowDragDown_BottomPointEndX: Float64 = 0.0
    private var arrowDragDown_BottomPointEndY: Float64 = 0.0
    private var arrowDragUpYOffset: Float64 = 230.0
    private var arrowDragUpXOffset: Float64 = 10.0
    private var screenHeight: Int32 = getDefaultDisplaySync().height

    // 屏幕宽度
    var screenWidth: Int32 = getDefaultDisplaySync().width

    // 动画刷新速率，30ms刷新一次
    var timerRefreshRate: Duration = 30 * Duration.millisecond
    // 记录结束动画持续时长
    var endAnimationTime: Duration = 0 * Duration.millisecond
    // 是否可以刷新，已经在刷新中为false，可以刷新为true
    var refreshCanStart: Bool = true

    var headerRefreshTimer: ?Timer = Option<Timer>.None
    private var multiple3: Float64 = 3.0

    protected override func aboutToAppear() {
        multiple3 = pxTovpRes()
        model.setIsIncludePullUp(false)
        model
            .setRefreshPosition(RefreshPositionEnum.TOP)
            .setHeaderDrawStartFunc({
                => dropMoveDraw()
            })

        headerModel
            .setBarColor(Color.BLACK)
            .setCircleRadius(50.0)
            .initDate()
        if (model.initRefreshing) {
            model.headerDrawStartFunc()
            model.initRefreshing = false
        }
    }

    func arrowDraw(centerX: Float64, centerY: Float64): Unit {
        if (model.refreshState == TO_REFRESH) {
            dragRefreshData.setCircleRadius(45.0)
            let exceedInitHeaderHeight = 80.0 * (model.headerHeight - model.initHeaderHeight / 2.0) / model
                .initHeaderHeight
            if (exceedInitHeaderHeight <= 40.0) {
                dragBottomCircleRadius = 40.0
            } else {
                if (exceedInitHeaderHeight <= 70.0) {
                    dragBottomCircleRadius = exceedInitHeaderHeight
                } else {
                    dragBottomCircleRadius = 70.0
                }
            }
            let increase_distanceToAngle: Float64 = 360.0 * (model.headerHeight - model.initHeaderHeight) / model
                .initHeaderHeight
            let reduce_distanceToAngle: Float64 = 135.0 * (model.headerHeight - model.initHeaderHeight) / model
                .initHeaderHeight
            var arrowTopRadian: Float64 = 0.0
            var arrowBottomRadian: Float64 = 0.0
            if ((increase_distanceToAngle - reduce_distanceToAngle) < 180.0) {
                arrowAngleFlag = 0
            } else {
                arrowTopRadian = (increase_distanceToAngle - arrowAngle) * Float64.GetPI() / 180.0
                arrowBottomRadian = (increase_distanceToAngle - arrowAngle * 3.0) * Float64.GetPI() / 180.0
                arrowAngleFlag = 1
            }
            let increaseRadian = increase_distanceToAngle * Float64.GetPI() / 180.0
            let reduceRadian = reduce_distanceToAngle * Float64.GetPI() / 180.0
            dragRefreshData.radius = dragRefreshData.circleRadius - dragRefreshData.barWidth
            dragRefreshData.startX = centerX + (dragRefreshData.radius * cos(increaseRadian))
            dragRefreshData.startY = centerY + (dragRefreshData.radius * sin(increaseRadian))
            dragRefreshData.endX = centerX + (dragRefreshData.radius * cos(reduceRadian))
            dragRefreshData.endY = centerY + (dragRefreshData.radius * sin(reduceRadian))
            arrowDragDown_TopPointEndX = dragRefreshData.startX + (ArrowRadius * cos(arrowTopRadian))
            arrowDragDown_TopPointEndY = dragRefreshData.startY + (ArrowRadius * sin(arrowTopRadian))
            arrowDragDown_BottomPointEndX = dragRefreshData.startX + (ArrowRadius * cos(arrowBottomRadian))
            arrowDragDown_BottomPointEndY = dragRefreshData.startY + (ArrowRadius * sin(arrowBottomRadian))
            // 箭头角度滞后
            if (arrowAngleFlag == 0) {
                launch {
                    dragPathCmd = "M${dragRefreshData.endX} ${dragRefreshData.endY} A ${dragRefreshData.radius} ${dragRefreshData.radius}, 0, ${arrowAngleFlag}, ${dragRefreshData.directionFlag}, ${dragRefreshData.startX} ${dragRefreshData.startY}"
                }
            } else {
                launch {
                    dragPathCmd = "M ${dragRefreshData.endX} ${dragRefreshData.endY} A ${dragRefreshData.radius} ${dragRefreshData.radius}, 0, ${arrowAngleFlag}, ${dragRefreshData.directionFlag}, ${dragRefreshData.startX} ${dragRefreshData.startY} L${arrowDragDown_TopPointEndX} ${arrowDragDown_TopPointEndY}L ${dragRefreshData.startX} ${dragRefreshData.startY} L ${arrowDragDown_BottomPointEndX} ${arrowDragDown_BottomPointEndY}"
                }
            }
        }
    }

    func dropMoveDraw(): Unit {
        if (model.refreshState == REFRESHING && refreshCanStart) {
            refreshCanStart = false
        }
        headerRefreshTimer = Timer.once(timerRefreshRate) {
            =>
            let screenWidth = screenWidth
            let bottomLineWidth = 30.0
            touchMoveHeight = model.dragOffsetY
            if (model.refreshState == REFRESH_FINISH) { // 刷新完成后
                refreshCanStart = true
                // 更新持续时间
                endAnimationTime += timerRefreshRate
                // 判断持续时间是否超过设置
                if (endAnimationTime >= model.getRefreshFinishStopDuration()) {
                    launch {
                        dragUpFlag = true
                    }
                    // 超过就通知主界面结束刷新
                    endAnimationTime = 0 * Duration.millisecond
                    headerRefreshTimer?.cancel()
                    headerRefreshTimer = Option<Timer>.None
                    model.headerDrawStopFunc()
                } else {
                    onDraw() // 继续调用自己，保持刷新
                    dropMoveDraw()
                }
            } else if (model.refreshState == TO_REFRESH) {
                launch {
                    dragUpFlag = true
                }
                model.waterDropYTopCoordinate = 0.0
                model.waterDropYMiddleCoordinate = 123.0 * multiple3
                model.waterDropYBottomCoordinate = 185.0 * multiple3
                secondOffsetX = Float64(screenWidth * 9 / 20)
                firstOffsetX = secondOffsetX / 2.0
                thirdOffsetX = secondOffsetX + 12.3 * multiple3
                fourOffsetX = secondOffsetX
                fiveOffsetX = fourOffsetX + bottomLineWidth * multiple3
                sixOffsetX = fiveOffsetX - 12.3 * multiple3
                sevenOffsetX = fiveOffsetX
                eightOffsetX = (sevenOffsetX + Float64(screenWidth)) / 2.0
                if (touchMoveHeight < 200.0) {
                    firstOffsetY = touchMoveHeight / 5.0
                } else {
                    firstOffsetY = 9.2 * multiple3
                }
                if (touchMoveHeight < 200.0) {
                    secondOffsetY = touchMoveHeight / 2.0
                } else {
                    secondOffsetY = 30.0 * multiple3
                }
                if (touchMoveHeight < 200.0) {
                    thirdOffsetY = touchMoveHeight / 2.0
                } else {
                    thirdOffsetY = 30.0 * multiple3
                }
                if (200.0 < touchMoveHeight && touchMoveHeight < 300.0) {
                    fourOffsetY = 46.0 * multiple3
                } else {
                    fourOffsetY = touchMoveHeight * 0.5
                }
                if (fourOffsetY > 200.0) {
                    fourOffsetY = 61.0 * multiple3
                } else {
                    fourOffsetY = fourOffsetY
                }
                fiveOffsetY = fourOffsetY + 61.0 * multiple3
                if (touchMoveHeight > 150.0) {
                    maxRangeHeight = 138.0 * multiple3
                } else {
                    maxRangeHeight = touchMoveHeight * 3.0
                }
                if (touchMoveHeight <= model.initHeaderHeight) {
                    launch {
                        pathCmd = "C0 0 ${firstOffsetX} ${firstOffsetY} C ${screenWidth / 2 - 10} 350C ${screenWidth / 2 - 10} ${secondOffsetY} ${screenWidth / 2} ${secondOffsetY} ${screenWidth / 2 + 10} ${secondOffsetY}C ${screenWidth / 2 + 10} ${secondOffsetY} ${eightOffsetX} ${firstOffsetY} ${screenWidth} 0Z"
                    }
                } else {
                    launch {
                        pathCmd = """
                            C0 0 ${firstOffsetX} ${firstOffsetY} ${secondOffsetX} ${secondOffsetY}
                            C${secondOffsetX} ${secondOffsetY} ${thirdOffsetX} ${thirdOffsetY} ${fourOffsetX} ${fourOffsetY}
                            L${fiveOffsetX} ${fourOffsetY}
                            C${fiveOffsetX} ${fourOffsetY} ${sixOffsetX} ${thirdOffsetY} ${sevenOffsetX} ${secondOffsetY}
                            C${sevenOffsetX} ${secondOffsetY} ${eightOffsetX} ${firstOffsetY} ${screenWidth} 0
                            M${fourOffsetX} ${fourOffsetY}
                            A ${dragBottomCircleRadius} ${dragBottomCircleRadius} 0, 1, 0,
                              ${fiveOffsetX} ${fourOffsetY} Z"""
                    }
                }
                var sqrtTmp: Float64 = dragBottomCircleRadius * dragBottomCircleRadius - (bottomLineWidth * multiple3 / 2.0) * (bottomLineWidth * multiple3 /
                    2.0)
                if (sqrtTmp < 0.0) {
                    sqrtTmp = 0.0
                }
                let VerticalDistanceY = sqrt(sqrtTmp)
                arrowDraw(fiveOffsetX - 15.0 * multiple3, fourOffsetY + VerticalDistanceY)
                dropMoveDraw()
            } else if (model.refreshState == REFRESHING && model.waterDropYTopCoordinate < 154.0 * multiple3) {
                model.waterDropYTopCoordinate += 40.0
                model.waterDropYMiddleCoordinate += 20.0
                model.waterDropYBottomCoordinate += 20.0
                launch {
                    pathCmd = """
                            M${Float64(screenWidth) / 2.0 - dragBottomCircleRadius} ${model.waterDropYMiddleCoordinate}
                            L${Float64(screenWidth) / 2.0} ${model.waterDropYTopCoordinate}
                            L${Float64(screenWidth) / 2.0 + dragBottomCircleRadius} ${model.waterDropYMiddleCoordinate}
                            M${Float64(screenWidth) / 2.0 + dragBottomCircleRadius} ${model.waterDropYMiddleCoordinate}
                            A ${dragBottomCircleRadius} ${dragBottomCircleRadius} 0, 1, 1,
                            ${Float64(screenWidth) / 2.0 - dragBottomCircleRadius} ${model.waterDropYMiddleCoordinate} Z"""

                    dragPathCmd = "M ${dragRefreshData.endX + arrowDragUpXOffset} ${dragRefreshData.endY + Float64(model.waterDropYMiddleCoordinate) - arrowDragUpYOffset} A ${dragRefreshData.radius} ${dragRefreshData.radius}, 0, ${arrowAngleFlag}, ${dragRefreshData.directionFlag}, ${dragRefreshData.startX + arrowDragUpXOffset} ${dragRefreshData.startY + Float64(model.waterDropYMiddleCoordinate) - arrowDragUpYOffset} L ${arrowDragDown_TopPointEndX + arrowDragUpXOffset} ${arrowDragDown_TopPointEndY + Float64(model.waterDropYMiddleCoordinate) - arrowDragUpYOffset}L ${dragRefreshData.startX + arrowDragUpXOffset} ${dragRefreshData.startY + Float64(model.waterDropYMiddleCoordinate) - arrowDragUpYOffset} L ${arrowDragDown_BottomPointEndX + arrowDragUpXOffset} ${arrowDragDown_BottomPointEndY + Float64(model.waterDropYMiddleCoordinate) - arrowDragUpYOffset}"
                }
                if (model.waterDropYTopCoordinate > 141.0 * multiple3 && model.waterDropYTopCoordinate < 154.0 * multiple3) {
                    launch {
                        pathCmd = ""
                        dragPathCmd = ""
                    }
                }
                dropMoveDraw()
            } else if (model.refreshState == REFRESHING && model.waterDropYTopCoordinate > 154.0 * multiple3) {
                launch {
                    dragUpFlag = false
                }
                onDraw()
                dropMoveDraw()
            }
        }
    }

    func build() {
        Flex() {
            if (model.refreshState == TO_REFRESH) {
                Stack(Alignment.Center) {
                    Path()
                        .width(100.percent)
                        .height(100.percent)
                        .strokeWidth(2.0)
                        .stroke(model.backgroundColor)
                        .commands(pathCmd)
                        .fill(Color.WHITE)
                }
            } else if (model.refreshState == REFRESHING) {
                if (this.dragUpFlag) {
                    Stack() {
                        Path()
                            .width(100.percent)
                            .height(100.percent)
                            .strokeWidth(2.0)
                            .stroke(model.backgroundColor)
                            .commands(pathCmd)
                            .fill(Color.WHITE)
                            .antiAlias(true)
                        Path()
                            .commands(dragPathCmd)
                            .width(100.percent)
                            .height(100.percent)
                            .strokeWidth(3.0)
                            .fill(Color.WHITE)
                            .stroke(model.backgroundColor)
                    }
                } else {
                    Stack() {
                        Path()
                            .strokeWidth(2.0)
                            .stroke(model.backgroundColor)
                            .commands("M70 70 A 70 70 0 1 1 70 69.9")
                            .width(100.percent)
                            .height(100.percent)
                            .fill(model.backgroundColor)
                            .zIndex(99)
                            .margin(
                                left: px2vp(Int64(screenWidth).px)
                                    .getOrThrow()
                                    .value,
                                top: getTopMarginValue1()
                            )
                        Path()
                            .strokeWidth(3.0)
                            .stroke(Color.WHITE)
                            .commands(headerModel.svgPath)
                            .fill(model.backgroundColor)
                            .width(100.percent)
                            .height(100.percent)
                            .zIndex(99)
                            .margin(
                                left: px2vp(Int64(screenWidth - 140).px)
                                    .getOrThrow()
                                    .value + 10.0,
                                top: getTopMarginValue2()
                            )
                    }
                        .width(100.percent)
                        .height(Float64(screenHeight) / 2.0)
                }
            }
        }.width(100.percent)
        .zIndex(50)
    }

    func getTopMarginValue1(): Float64 {
        return Float64(screenHeight) / 5.0
    }

    func getTopMarginValue2(): Float64 {
        return Float64(screenHeight) / 5.0 + 10.0
    }

    func onDraw() {
        if (headerModel.isSpinning) {
            if ((headerModel.barExtraLength + headerModel.minAngle) < 180.0) {
                headerModel.angleFlag = 0
            } else {
                headerModel.angleFlag = 1
            }
            let deltaTime = SystemDateTime.getTime(isNano: true) * Duration.nanosecond - headerModel.lastTimeAnimated
            let deltaNormalized = (deltaTime * headerModel.spinSpeed).toSeconds()
            headerModel.progress += Float64(deltaNormalized)
            if (headerModel.progress > 360.0) {
                headerModel.progress -= 360.0
            }
            let radian = headerModel.progress * Float64.GetPI() / 180.0
            headerModel.startX = headerModel.circleRadius + (headerModel.radius * sin(radian))
            headerModel.startY = headerModel.circleRadius - (headerModel.radius * cos(radian))
            var tempDeltaTime = (deltaTime).toMilliseconds()
            updateBarLength(tempDeltaTime)
            headerModel.lastTimeAnimated = SystemDateTime.getTime(isNano: true) * Duration.nanosecond
            calculation()
            headerModel.targetAngle = headerModel.progress + headerModel.barExtraLength + headerModel.minAngle
            if (headerModel.targetAngle > 360.0) {
                headerModel.targetAngle = headerModel.targetAngle - 360.0
            }
            launch {
                headerModel.svgPath = "M${headerModel.startX} ${headerModel.startY} A ${headerModel.radius} ${headerModel.radius}, 0, ${headerModel.angleFlag}, ${headerModel.directionFlag}, ${headerModel.endX} ${headerModel.endY}"
                headerModel.mProgress = "Progress:"
            }
        }
    }

    func calculation() {
        let radian = headerModel.targetAngle * Float64.GetPI() / 180.0
        headerModel.endX = headerModel.circleRadius + (headerModel.radius * sin(radian))
        headerModel.endY = headerModel.circleRadius - (headerModel.radius * cos(radian))
        if ((headerModel.circleRadius - 1.0) < headerModel.endX && headerModel.endX < headerModel.circleRadius &&
            (headerModel.circleRadius - headerModel.endX) < 0.01) {
            headerModel.endX = headerModel.circleRadius - 0.01
        }
    }

    func updateBarLength(deltaTimeInMilliSeconds: Int64): Unit {
        if (headerModel.pausedTimeWithoutGrowing >= headerModel.pauseGrowingTime) {
            headerModel.timeStartGrowing += deltaTimeInMilliSeconds
            if (headerModel.timeStartGrowing > headerModel.barSpinCycleTime) {
                headerModel.timeStartGrowing -= headerModel.barSpinCycleTime
                headerModel.pausedTimeWithoutGrowing = 0
                headerModel.barGrowingFromFront = !headerModel.barGrowingFromFront
            }
            let distance = cos(
                (Float64(headerModel.timeStartGrowing) / Float64(headerModel.barSpinCycleTime) + 1.0) * Float64.GetPI()) /
                2.0 + 0.5
            let destLength = (headerModel.maxAngle - headerModel.minAngle)
            if (headerModel.barGrowingFromFront) {
                headerModel.barExtraLength = distance * destLength
            } else {
                let newLength = destLength * (1.0 - distance)
                headerModel.progress += (headerModel.barExtraLength - newLength)
                headerModel.barExtraLength = newLength
            }
        } else {
            headerModel.pausedTimeWithoutGrowing += deltaTimeInMilliSeconds
        }
    }
}

@Observed
public class WaveSwipeModel {
    @Publish
    var barWidth: Float64 = 5.0
    @Publish
    var rimWidth: Float64 = 5.0
    var barColor: Color = Color(0X5588FF)
    var angleFlag: Int8 = 0
    var minAngle: Float64 = 16.0
    var maxAngle: Float64 = 270.0
    var circleRadius: Float64 = 60.0
    var radius: Float64 = 0.0
    var barExtraLength: Float64 = 0.0
    var targetAngle: Float64 = 0.0
    var barGrowingFromFront: Bool = true
    var directionFlag: Int8 = 1
    @Publish
    var svgPath: String = ""
    var endX: Float64 = 0.0
    var endY: Float64 = 0.0
    var startX: Float64 = 0.0
    var startY: Float64 = 0.0
    var mTargetProgress: Float64 = 1.0
    @Publish
    var mProgress: String = "0"
    var progress: Float64 = 0.0
    var rimColor: Color = Color.WHITE
    var closureY: Float64 = 0.0
    var spinSpeed: Float64 = 230.0
    var rimSvgPath: String = ""
    var isSpinning: Bool = true
    var linearProgress: Bool = false
    var pauseGrowingTime: Int64 = 200
    var timeStartGrowing: Int64 = 0
    var barSpinCycleTime: Int64 = 460
    var pausedTimeWithoutGrowing: Int64 = 0
    var lastTimeAnimated: Duration = SystemDateTime.getTime(isNano: true) * Duration.nanosecond
    var interval: ?Timer = Option<Timer>.None

    func initDate(): WaveSwipeModel {
        radius = circleRadius - barWidth
        startX = circleRadius
        startY = barWidth
        let closureRadian = 359.99 * Float64.GetPI() / 180.0
        let closureX = circleRadius + (radius * sin(closureRadian))
        closureY = circleRadius - (radius * cos(closureRadian))
        rimSvgPath = "M${startX} ${startY} A ${radius} ${radius}, 0, 1, ${directionFlag}, ${closureX} ${closureY}Z"

        if (isSpinning) {
            let radian = minAngle * Float64.GetPI() / 180.0
            endX = circleRadius + (radius * sin(radian))
            endY = circleRadius - (radius * cos(radian))
            svgPath = "M${startX} ${startY} A ${radius} ${radius}, 0, ${angleFlag}, ${directionFlag}, ${endX} ${endY}"
        } else {
            if (mTargetProgress == 1.0) {
                maxAngle = 359.99
            } else {
                maxAngle = mTargetProgress * 360.0
            }
        }
        lastTimeAnimated = SystemDateTime.getTime(isNano: true) * Duration.nanosecond
        if (!interval.isNone()) {
            interval
                .getOrThrow()
                .cancel()
        }
        return this
    }

    public func setCircleRadius(circleRadius: Float64): WaveSwipeModel {
        this.circleRadius = circleRadius
        return this
    }

    public func getCircleRadius(): Float64 {
        return this.circleRadius
    }

    public func setBarColor(barColor: Color): WaveSwipeModel {
        this.barColor = barColor
        return this
    }

    public func getBarColor(): Color {
        return this.barColor
    }

    public func setRimColor(rimColor: Color): WaveSwipeModel {
        this.rimColor = rimColor
        return this
    }

    public func getRimColor(): Color {
        return this.rimColor
    }

    public func setRimWidth(rimWidth: Float64): WaveSwipeModel {
        this.rimWidth = rimWidth
        return this
    }

    public func getRimWidth(): Float64 {
        return this.rimWidth
    }

    public func setBarWidth(barWidth: Float64): WaveSwipeModel {
        this.barWidth = barWidth
        return this
    }

    public func getBarWidth(): Float64 {
        return this.barWidth
    }

    public func setProgress(mTargetProgress: Float64): WaveSwipeModel {
        var targetProgress: Float64
        if (this.isSpinning) {
            this.progress = 0.0
            this.isSpinning = false
        }
        if (mTargetProgress > 1.0) {
            targetProgress = 1.0
        } else if (mTargetProgress < 0.0) {
            targetProgress = 0.0
        } else {
            targetProgress = mTargetProgress
        }
        this.mTargetProgress = targetProgress
        return this
    }
    public func getProgress(): String {
        return this.mProgress
    }

    public func setSpinning(isSpinning: Bool): WaveSwipeModel {
        this.isSpinning = isSpinning
        return this
    }

    public func setLinearProgress(linearProgress: Bool): WaveSwipeModel {
        this.linearProgress = linearProgress
        return this
    }

    public func setSpinSpeed(spinSpeed: Float64): WaveSwipeModel {
        this.spinSpeed = spinSpeed
        return this
    }

    public func getSpinSpeed(): Float64 {
        return this.spinSpeed
    }

    // Reset the count (in increment mode)
    public func resetCount() {
        this.progress = 0.0
        this.mTargetProgress = 0.0
    }

    public func stopSpinning() {
        this.isSpinning = false
        this.progress = 0.0
        this.mTargetProgress = 0.0
    }

    // Puts the view on spin mode
    public func spin() {
        lastTimeAnimated = SystemDateTime.getTime(isNano: true) * Duration.nanosecond
        this.isSpinning = true
    }

    public func setInstantProgress(progress: Float64) {
        var tempProgress: Float64
        if (this.isSpinning) {
            this.progress = 0.0
            this.isSpinning = false
        }
        if (progress > 1.0) {
            tempProgress = progress - 1.0
        } else if (progress < 0.0) {
            tempProgress = 0.0
        } else {
            tempProgress = progress
        }
        if (tempProgress == this.mTargetProgress) {
            return
        }
        this.mTargetProgress = min(tempProgress * 360.0, 360.0)
        this.progress = this.mTargetProgress
        lastTimeAnimated = SystemDateTime.getTime(isNano: true) * Duration.nanosecond
    }

    public func spinning(): Bool {
        return this.isSpinning
    }
}
