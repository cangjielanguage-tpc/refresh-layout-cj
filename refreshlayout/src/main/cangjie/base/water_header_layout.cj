/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights reserved.
 */
package refreshlayout.base

import ohos.state_macro_manage.*
import ohos.resource_manager.__GenerateResource__

@Component
public class WaterSwipe {
    @Link
    var model: BaseModel
    @State
    var refresh: Bool = false
    private var waterTopPathCmd: String = ''
    private var bottomWaterCmd: String = ''
    @State
    var middleWaterCmd: String = ''
    private var bottomCircleRadius: Float64 = 0.0
    private var refreshSelectPth: String = ''
    private var sunPthArray: Array<Float64> = [250.0, 200.0, 250.0, 140.0, 270.0, 220.0, 330.0, 220.0, 250.0, 240.0,
        250.0, 300.0, 230.0, 220.0, 170.0, 220.0, 264.0, 208.0, 306.0, 167.0, 264.0, 234.0, 306.0, 276.0, 236.0, 234.0,
        194.0, 274.0, 236.0, 208.0, 194.0, 171.0]
    private var dragRefreshData: WaterSwipeModel = WaterSwipeModel().initDate()
    private var dragPathCmd: String = ''
    private var ArrowRadius: Float64 = 30.0
    private var arrowAngle: Float64 = 45.0
    private var arrowPathCmd: String = ''
    private var arrowAngleFlag: Int64 = 0
    @State
    var pullRefreshImage: AppResource = @r(app.media.ic_loading)
    private var screenWidth: Int32 = getDefaultDisplaySync().width
    private var arrowPositionStartX: Float64 = Float64(screenWidth) / 2.0
    private var arrowPositionStartY: Float64 = 100.0

    // 动画刷新速率，30ms刷新一次
    var timerRefreshRate: Duration = 30 * Duration.millisecond
    // 记录结束动画持续时长
    var endAnimationTime: Duration = 0 * Duration.millisecond
    // 是否可以刷新，已经在刷新中为false，可以刷新为true
    var refreshCanStart: Bool = true

    var headerRefreshTimer: ?Timer = Option<Timer>.None

    private var multiple3: Float64 = 3.0

    func ondraw(): Unit {
        if (model.refreshState == REFRESHING && refreshCanStart) {
            refreshCanStart = false
        }
        headerRefreshTimer = Timer.once(timerRefreshRate){
                =>
                let topCircleRadius: Int64 = 100
                let initStartX: Float64 = Float64(Int64(screenWidth) / 2 - topCircleRadius)
                var initStartY: Float64
                if (model.initHeaderHeight < 100.0) {
                    initStartY = model.headerHeight - (model.headerHeight - model.initHeaderHeight)
                } else {
                    initStartY = model.headerHeight - 100.0
                }
                arrowPositionStartY = initStartY

                if (model.refreshState == REFRESH_FINISH) {
                    refreshCanStart = true
                    // 更新持续时间
                    endAnimationTime += timerRefreshRate
                    // 判断持续时间是否超过设置
                    if (endAnimationTime >= model.getRefreshFinishStopDuration()) {
                    	// 超过就通知主界面结束刷新
                        endAnimationTime = 0 * Duration.millisecond
                        headerRefreshTimer?.cancel()
                        headerRefreshTimer = Option<Timer>.None
                        model.headerDrawStopFunc()
                    } else {
                        launch {
                            bottomWaterCmd = ""
                            middleWaterCmd = ""
                            waterTopPathCmd = ""
                            dragPathCmd = ""
                        }
                        ondraw() // 继续调用自己，保持刷新
                    }
                } else if (model.refreshState == TO_REFRESH) {
                    dragRefreshData.svgPath = ""
                    waterTopPathCmd = "M ${initStartX},${initStartY} a ${topCircleRadius} ${topCircleRadius} 90 1 1 0 1 Z"
                    bottomCircleRadius = 100.0 - pow(getOffset() , 0.8) * 45.0
                    let bottomCircleStartX = initStartX + Float64(topCircleRadius) - bottomCircleRadius // 450 + 100
                    let getOffset = getOffset() * model.initHeaderHeight
                    var bottomCircleStartY: Float64
                    if (model.headerHeight > model.initHeaderHeight) {
                        bottomCircleStartY = ((model.headerHeight - model.initHeaderHeight + initStartY) * 3.0)
                    } else {
                        bottomCircleStartY = initStartY
                    }
                    let leftMiddleX = (initStartX + bottomCircleStartX) / 2.0 + 20.0
                    let leftMiddleY = (initStartY + bottomCircleStartY) / 2.0
                    let rightMiddleX = (initStartX + 2.0 * Float64(topCircleRadius) + bottomCircleStartX + 2.0 *
                        bottomCircleRadius) / 2.0 - 20.0
                    let bottomCircleEndX = bottomCircleStartX + 2.0 * bottomCircleRadius
                    let topCircleEndX = initStartX + 2.0 * Float64(topCircleRadius)
                    bottomWaterCmd = " M ${bottomCircleStartX} ${bottomCircleStartY} a ${bottomCircleRadius} ${bottomCircleRadius} 90 1 1 0 1 Z"
                    middleWaterCmd = "M ${initStartX} ${initStartY} C ${initStartX} ${initStartY} ${leftMiddleX} ${leftMiddleY} ${bottomCircleStartX} ${bottomCircleStartY} M${bottomCircleStartX} ${bottomCircleStartY} L${bottomCircleEndX} ${bottomCircleStartY} C${bottomCircleEndX} ${bottomCircleStartY} ${rightMiddleX} ${leftMiddleY} ${topCircleEndX} ${initStartY} L${initStartX} ${initStartY} "
                    //顶部圆形中的刷新
                    let increase_distanceToAngle: Float64 = 360.0 * model.headerHeight / (model.initHeaderHeight * 2.0)
                    let reduce_distanceToAngle: Float64 = 135.0 * model.headerHeight / (model.initHeaderHeight * 3.0)
                    var arrowTopRadian: Float64 = 0.0
                    var arrowBottomRadian: Float64 = 0.0
                    if ((increase_distanceToAngle - reduce_distanceToAngle) < 180.0) {
                        arrowAngleFlag = 0
                    } else {
                        arrowTopRadian = (increase_distanceToAngle - arrowAngle - 10.0) * Float64.GetPI() / 180.0 //减10是基于效果
                        arrowBottomRadian = (increase_distanceToAngle - arrowAngle * 3.0 - 10.0) * Float64.GetPI() / 180.0
                        arrowAngleFlag = 1
                    }
                    let increaseRadian = increase_distanceToAngle * Float64.GetPI() / 180.0
                    let reduceRadian = reduce_distanceToAngle * Float64.GetPI() / 180.0
                    dragRefreshData.radius = dragRefreshData.circleRadius - dragRefreshData.barWidth
                    dragRefreshData.startX = arrowPositionStartX + (dragRefreshData.radius * cos(increaseRadian))
                    dragRefreshData.startY = arrowPositionStartY + (dragRefreshData.radius * sin(increaseRadian))
                    dragRefreshData.endX = arrowPositionStartX + (dragRefreshData.radius * cos(reduceRadian))
                    dragRefreshData.endY = arrowPositionStartY + (dragRefreshData.radius * sin(reduceRadian))
                    let arrowTopPointEndX = dragRefreshData.startX + (ArrowRadius * cos(arrowTopRadian))
                    let arrowTopPointEndY = dragRefreshData.startY + (ArrowRadius * sin(arrowTopRadian))
                    let arrowBottomPointEndX = dragRefreshData.startX + (ArrowRadius * cos(arrowBottomRadian))
                    let arrowBottomPointEndY = dragRefreshData.startY + (ArrowRadius * sin(arrowBottomRadian))
                    if (arrowAngleFlag == 0) {
                        dragPathCmd = "M${dragRefreshData.endX} ${dragRefreshData.endY} A ${dragRefreshData.radius} ${dragRefreshData.radius}, 0, ${arrowAngleFlag}, ${dragRefreshData.directionFlag}, ${dragRefreshData.startX} ${dragRefreshData.startY}"
                    } else {
                        dragPathCmd = "M ${dragRefreshData.endX} ${dragRefreshData.endY} A ${dragRefreshData.radius} ${dragRefreshData.radius}, 0, ${arrowAngleFlag}, ${dragRefreshData.directionFlag}, ${dragRefreshData.startX} ${dragRefreshData.startY}"
                        arrowPathCmd = "M${arrowTopPointEndX} ${arrowTopPointEndY}L ${dragRefreshData.startX} ${dragRefreshData.startY} L ${arrowBottomPointEndX} ${arrowBottomPointEndY}"
                    }
                    refresh = !refresh
                    ondraw()
                } else {
                    launch {
                        bottomWaterCmd = ""
                        middleWaterCmd = ""
                        waterTopPathCmd = ""
                        dragPathCmd = ""
                        ondraw()
                    }
                }
            }
    }

    func getOffset(): Float64 {
        if (model.headerHeight > model.initHeaderHeight) {
            return Float64(model.headerHeight / model.initHeaderHeight)
        } else {
            return (Float64(model.headerHeight) - model.latestYOffset) / Float64(model.initHeaderHeight)
        }
    }

    protected override func aboutToAppear(): Unit {
        multiple3 = pxTovpRes()
        model.setBackgroundShadowColor(Color.WHITE).setRefreshPosition(RefreshPositionEnum.TOP)
        model.setIsIncludePullUp(false)
        model.setHeaderDrawStartFunc({ =>
            ondraw()
        })
        if (model.initRefreshing) {
            model.headerDrawStartFunc()
            model.initRefreshing = false
        }
    }

    protected override func aboutToDisappear(): Unit {
        if (headerRefreshTimer.isSome()) {
            headerRefreshTimer.getOrThrow().cancel()
            headerRefreshTimer = Option<Timer>.None
        }
    }

    func build() {
        Flex(FlexParams(justifyContent:FlexAlign.Center)) {
            if (model.refreshState == REFRESHING) {
                Stack(Alignment.Center) {
                    Image(pullRefreshImage).width(15.0 * multiple3).height(15.0 * multiple3).margin(top: 9.2 * multiple3).backgroundColor(Color.WHITE)
                }.width(100.percent).height(100.percent)
            } else if (model.refreshState == TO_REFRESH) {
                Stack(Alignment.Center) {
                        Stack(Alignment.Center) {
                            Path().width(100.percent).height(model.headerHeight).commands(bottomWaterCmd).fill(
                                model.backgroundColor)
                            Path().width(100.percent).height(model.headerHeight).commands(middleWaterCmd).fill(
                                model.backgroundColor)
                            Path().width(100.percent).height(model.headerHeight).commands(waterTopPathCmd).
                                fill(model.backgroundColor)
                            Path().width(100.percent).height(model.headerHeight).commands(dragPathCmd).
                                strokeWidth(3.0).fill(model.backgroundColor).stroke(Color.WHITE).margin(top: 0.0,
                                left: 0.0)
                        }
                }.width(100.percent).height(100.percent)
            }
        }.backgroundColor(model.backgroundShadowColor)
    }
}

@Observed
public class WaterSwipeModel {
    @Publish var barWidth: Float64 = 5.0
    @Publish var rimWidth: Float64 = 5.0
    @Publish var barColor: Color = Color(0X5588FF)
    @Publish var angleFlag: UInt32 = 0
    @Publish var minAngle: Float64 = 16.0
    @Publish var maxAngle: Float64 = 270.0
    @Publish var circleRadius: Float64 = 50.0
    @Publish var radius: Float64 = 0.0
    @Publish var barExtraLength: Float64 = 0.0
    @Publish var targetAngle: Float64 = 0.0
    @Publish var barGrowingFromFront: Bool = true
    @Publish var directionFlag: Int8 = 1
    @Publish var svgPath: String = ""
    @Publish var endX: Float64 = 0.0
    @Publish var endY: Float64 = 0.0
    @Publish var startX: Float64 = 0.0
    @Publish var startY: Float64 = 0.0
    @Publish var mTargetProgress: Float64 = 1.0
    @Publish var mProgress: String = "0"
    @Publish var progress: Float64 = 0.0
    @Publish var rimColor: Color = Color.WHITE
    @Publish var closureY: Float64 = 0.0
    @Publish var spinSpeed: Float64 = 230.0
    @Publish var rimSvgPath: String = ""
    @Publish var isSpinning: Bool = true
    @Publish var linearProgress: Bool = false
    @Publish var pauseGrowingTime: Int64 = 200
    @Publish var timeStartGrowing: Int64 = 0
    @Publish var barSpinCycleTime: Int64 = 460
    @Publish var pausedTimeWithoutGrowing: Int64 = 0
    @Publish var lastTimeAnimated: Int64 = 0

    func initDate(): WaterSwipeModel {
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
        lastTimeAnimated = DateTime.now().toUnixTimeStamp().toNanoseconds() / 1000000
        return this
    }

    func setCircleRadius(circleRadius: Float64): WaterSwipeModel {
        this.circleRadius = circleRadius
        return this
    }

    func getCircleRadius(): Float64 {
        return this.circleRadius
    }

    func setBarColor(barColor: Color): WaterSwipeModel {
        this.barColor = barColor
        return this
    }

    func getBarColor(): Color {
        return this.barColor
    }

    func setRimColor(rimColor: Color): WaterSwipeModel {
        this.rimColor = rimColor
        return this
    }

    func getRimColor(): Color {
        return this.rimColor
    }

    func setRimWidth(rimWidth: Float64): WaterSwipeModel {
        this.rimWidth = rimWidth
        return this
    }

    func getRimWidth(): Float64 {
        return this.rimWidth
    }

    func setBarWidth(barWidth: Float64): WaterSwipeModel {
        this.barWidth = barWidth
        return this
    }

    func getBarWidth(): Float64 {
        return this.barWidth
    }

    func setProgress(mTargetProgress: Float64): WaterSwipeModel {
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
    // 获取当前的进度值
    func getProgress(): String {
        return this.mProgress
    }

    func setSpinning(isSpinning: Bool): WaterSwipeModel {
        this.isSpinning = isSpinning
        return this
    }

    func setLinearProgress(linearProgress: Bool): WaterSwipeModel {
        this.linearProgress = linearProgress
        return this
    }

    func setSpinSpeed(spinSpeed: Float64): WaterSwipeModel {
        this.spinSpeed = spinSpeed
        return this
    }

    func getSpinSpeed(): Float64 {
        return this.spinSpeed
    }

    // Reset the count (in increment mode)
    func resetCount() {
        this.progress = 0.0
        this.mTargetProgress = 0.0
    }

    func stopSpinning() {
        this.isSpinning = false
        this.progress = 0.0
        this.mTargetProgress = 0.0
    }

    // Puts the view on spin mode
    func spin() {
        lastTimeAnimated = DateTime.now().toUnixTimeStamp().toNanoseconds() / 1000000
        this.isSpinning = true
    }

    // 将进度设置为特定值，栏将立即设置为该值 @param progress 0 和 1 之间的进度
    func setInstantProgress(progress: Float64) {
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
            return;
        }
        this.mTargetProgress = min(tempProgress * 360.0, 360.0)
        this.progress = this.mTargetProgress
        lastTimeAnimated = DateTime.now().toUnixTimeStamp().toNanoseconds() / 1000000
    }

    func spinning(): Bool {
        return this.isSpinning
    }
}
