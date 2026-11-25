package smartrefresh.toprefresh

import ohos.base.*
import ohos.component.*
import ohos.state_manage.*
import ohos.state_macro_manage.*
import std.math.*
import std.sync.*
import std.time.*
import ohos.display.*
import ohos.system_date_time.*
import ohos.concurrency.*

@Component
public class WaveSwipe {
    @State
    var refresh: Bool = false
    @Link
    var model: SmartRefreshModel
    @State
    var refreshData: WaveSwipeModel = WaveSwipeModel().initDate()
    private var touchMoveHeight: Float64 = 0.0
    @State
    var pathCmd: String = ""
    @State
    var dragPathCmd: String = ""
    @State
    var dragUpFlag: Bool = false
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
    private var screenWidth: Int32 = getDefaultDisplaySync().width
    private var screenHeight: Int32 = getDefaultDisplaySync().height

    // 动画刷新速率，30ms刷新一次
    var timerRefreshRate: Duration = 30 * Duration.millisecond
    // 记录结束动画持续时长
    var endAnimationTime: Duration = 0 * Duration.millisecond
    // 是否可以刷新，已经在刷新中为false，可以刷新为true
    var refreshCanStart: Bool = true
    // 组件销毁后置为true，用于拦截已排队的launch任务，避免销毁后重新注册定时器
    private var isDisposed: Bool = false

    func arrowDraw(centerX: Float64, centerY: Float64): Unit {
        if (1 == this.model.refreshState) {
            this.dragRefreshData.setCircleRadius(45.0)
            let exceedInitHeaderHeight = 80.0 * (this.model.headerHeight - this.model.initHeaderHeight / 2.0) / this.
                model.initHeaderHeight
            if (exceedInitHeaderHeight <= 40.0) {
                this.dragBottomCircleRadius = 40.0
            } else {
                if (exceedInitHeaderHeight <= 70.0) {
                    this.dragBottomCircleRadius = exceedInitHeaderHeight
                } else {
                    this.dragBottomCircleRadius = 70.0
                }
            }
            let increase_distanceToAngle: Float64 = 360.0 * (this.model.headerHeight - this.model.initHeaderHeight) /
                this.model.initHeaderHeight
            let reduce_distanceToAngle: Float64 = 135.0 * (this.model.headerHeight - this.model.initHeaderHeight) / this.
                model.initHeaderHeight
            var arrowTopRadian: Float64 = 0.0
            var arrowBottomRadian: Float64 = 0.0
            if ((increase_distanceToAngle - reduce_distanceToAngle) < 180.0) {
                this.arrowAngleFlag = 0
            } else {
                arrowTopRadian = (increase_distanceToAngle - this.arrowAngle - 10.0) * Float64.getPI() / 180.0
                arrowBottomRadian = (increase_distanceToAngle - this.arrowAngle * 3.0 - 10.0) * Float64.getPI() / 180.0
                this.arrowAngleFlag = 1
            }
            let increaseRadian = increase_distanceToAngle * Float64.getPI() / 180.0
            let reduceRadian = reduce_distanceToAngle * Float64.getPI() / 180.0
            this.dragRefreshData.radius = this.dragRefreshData.circleRadius - this.dragRefreshData.barWidth
            this.dragRefreshData.startX = centerX + (this.dragRefreshData.radius * cos(increaseRadian))
            this.dragRefreshData.startY = centerY + (this.dragRefreshData.radius * sin(increaseRadian))
            this.dragRefreshData.endX = centerX + (this.dragRefreshData.radius * cos(reduceRadian))
            this.dragRefreshData.endY = centerY + (this.dragRefreshData.radius * sin(reduceRadian))
            this.arrowDragDown_TopPointEndX = this.dragRefreshData.startX + (this.ArrowRadius * cos(arrowTopRadian))
            this.arrowDragDown_TopPointEndY = this.dragRefreshData.startY + (this.ArrowRadius * sin(arrowTopRadian))
            this.arrowDragDown_BottomPointEndX = this.dragRefreshData.startX + (this.ArrowRadius * cos(
                arrowBottomRadian))
            this.arrowDragDown_BottomPointEndY = this.dragRefreshData.startY + (this.ArrowRadius * sin(
                arrowBottomRadian))
            // 箭头角度滞后
            if (arrowAngleFlag == 0) {
                dragPathCmd = "M${dragRefreshData.endX} ${dragRefreshData.endY} A ${dragRefreshData.radius} ${dragRefreshData.radius}, 0, ${arrowAngleFlag}, ${dragRefreshData.directionFlag}, ${dragRefreshData.startX} ${dragRefreshData.startY}"
            } else {
                dragPathCmd = "M ${dragRefreshData.endX} ${dragRefreshData.endY} A ${dragRefreshData.radius} ${dragRefreshData.radius}, 0, ${arrowAngleFlag}, ${dragRefreshData.directionFlag}, ${dragRefreshData.startX} ${dragRefreshData.startY} L${arrowDragDown_TopPointEndX} ${arrowDragDown_TopPointEndY}L ${dragRefreshData.startX} ${dragRefreshData.startY} L ${arrowDragDown_BottomPointEndX} ${arrowDragDown_BottomPointEndY}"
            }
        }
    }

    func dropMoveDraw(): Unit {
        if (model.refreshState == 2 && refreshCanStart) {
            refreshCanStart = false
            model.refreshHeaderStart()
        }
        model.headerRefreshId = Timer.once(timerRefreshRate){
            =>
                launch {
                    if (isDisposed) {
                        return
                    }
                    let screenWidth = this.screenWidth
                    let bottomLineWidth = 100.0
                    this.touchMoveHeight = this.model.downYOffset
                    if (model.refreshState == 3) { // 刷新完成后
                        refreshCanStart = true
                        // 更新持续时间
                        endAnimationTime += timerRefreshRate
                        // 判断持续时间是否超过设置
                        if (endAnimationTime >= model.getRefreshFinishStopDuration()) {
                            // 超过就通知主界面结束刷新
                            endAnimationTime = 0 * Duration.millisecond
                            model.refreshHeaderComplete()
                        } else {
                            onDraw() // 继续调用自己，保持刷新
                            dropMoveDraw()
                        }
                    } else if (this.model.refreshState == 1) {
                        dragUpFlag = true
                        this.model.waterDropYTopCoordinate = 0
                        this.model.waterDropYMiddleCoordinate = 400
                        this.model.waterDropYBottomCoordinate = 600
                        this.secondOffsetX = Float64(screenWidth * 9 / 20)
                        this.firstOffsetX = this.secondOffsetX / 2.0
                        this.thirdOffsetX = this.secondOffsetX + 40.0
                        this.fourOffsetX = this.secondOffsetX
                        this.fiveOffsetX = this.fourOffsetX + bottomLineWidth
                        this.sixOffsetX = this.fiveOffsetX - 40.0
                        this.sevenOffsetX = this.fiveOffsetX
                        this.eightOffsetX = (this.sevenOffsetX + Float64(screenWidth)) / 2.0
                        if (this.touchMoveHeight < 200.0) {
                            this.firstOffsetY = this.touchMoveHeight / 5.0
                        } else {
                            this.firstOffsetY = 30.0
                        }
                        if (this.touchMoveHeight < 200.0) {
                            this.secondOffsetY = this.touchMoveHeight / 2.0
                        } else {
                            this.secondOffsetY = 100.0
                        }
                        if (this.touchMoveHeight < 200.0) {
                            this.thirdOffsetY = this.touchMoveHeight / 2.0
                        } else {
                            this.thirdOffsetY = 100.0
                        }
                        if (200.0 < this.touchMoveHeight && this.touchMoveHeight < 300.0) {
                            this.fourOffsetY = 150.0
                        } else {
                            this.fourOffsetY = this.touchMoveHeight * 0.5
                        }
                        if (this.fourOffsetY > 200.0) {
                            this.fourOffsetY = 200.0
                        } else {
                            this.fourOffsetY = this.fourOffsetY
                        }
                        this.fiveOffsetY = this.fourOffsetY + 200.0
                        if (this.touchMoveHeight > 150.0) {
                            this.maxRangeHeight = 450.0
                        } else {
                            this.maxRangeHeight = this.touchMoveHeight * 3.0
                        }
                        if (this.touchMoveHeight <= this.model.initHeaderHeight) {
                            this.pathCmd = "C0 0 ${this.firstOffsetX} ${this.firstOffsetY} C ${screenWidth / 2 - 10} 350C ${screenWidth / 2 - 10} ${this.secondOffsetY} ${screenWidth / 2} ${this.secondOffsetY} ${screenWidth / 2 + 10} ${this.secondOffsetY}C ${screenWidth / 2 + 10} ${this.secondOffsetY} ${this.eightOffsetX} ${this.firstOffsetY} ${screenWidth} 0Z"
                        } else {
                            this.pathCmd = """
                            C0 0 ${this.firstOffsetX} ${this.firstOffsetY} ${this.secondOffsetX} ${this.secondOffsetY}
                            C${this.secondOffsetX} ${this.secondOffsetY} ${this.thirdOffsetX} ${this.thirdOffsetY} ${this.fourOffsetX} ${this.fourOffsetY}
                            L${this.fiveOffsetX} ${this.fourOffsetY}
                            C${this.fiveOffsetX} ${this.fourOffsetY} ${this.sixOffsetX} ${this.thirdOffsetY} ${this.sevenOffsetX} ${this.secondOffsetY}
                            C${this.sevenOffsetX} ${this.secondOffsetY} ${this.eightOffsetX} ${this.firstOffsetY} ${screenWidth} 0
                            M${this.fourOffsetX} ${this.fourOffsetY}
                            A ${this.dragBottomCircleRadius} ${this.dragBottomCircleRadius} 0, 1, 0,
                              ${this.fiveOffsetX} ${this.fourOffsetY} Z"""
                        }
                        var sqrtTmp: Float64 = this.dragBottomCircleRadius * this.dragBottomCircleRadius -
                            (bottomLineWidth / 2.0) * (bottomLineWidth / 2.0)
                        if (sqrtTmp < 0.0) {
                            sqrtTmp = 0.0
                        }
                        let VerticalDistanceY = sqrt(sqrtTmp)
                        this.arrowDraw(this.fiveOffsetX - 50.0, this.fourOffsetY + VerticalDistanceY)
                        dropMoveDraw()
                    } else if (this.model.refreshState == 2 && this.model.waterDropYTopCoordinate < 500) {
                        this.model.waterDropYTopCoordinate += 40
                        this.model.waterDropYMiddleCoordinate += 20
                        this.model.waterDropYBottomCoordinate += 20
                        pathCmd = """
                            M${Float64(screenWidth) / 2.0 - dragBottomCircleRadius} ${model.waterDropYMiddleCoordinate}
                            L${Float64(screenWidth) / 2.0} ${model.waterDropYTopCoordinate}
                            L${Float64(screenWidth) / 2.0 + dragBottomCircleRadius} ${model.waterDropYMiddleCoordinate}
                            M${Float64(screenWidth) / 2.0 + dragBottomCircleRadius} ${model.waterDropYMiddleCoordinate}
                            A ${dragBottomCircleRadius} ${dragBottomCircleRadius} 0, 1, 1,
                            ${Float64(screenWidth) / 2.0 - dragBottomCircleRadius} ${model.waterDropYMiddleCoordinate} Z"""

                        dragPathCmd = "M ${dragRefreshData.endX + arrowDragUpXOffset} ${dragRefreshData.endY + Float64(model.waterDropYMiddleCoordinate) - arrowDragUpYOffset} A ${dragRefreshData.radius} ${dragRefreshData.radius}, 0, ${arrowAngleFlag}, ${dragRefreshData.directionFlag}, ${dragRefreshData.startX + arrowDragUpXOffset} ${dragRefreshData.startY + Float64(model.waterDropYMiddleCoordinate) - arrowDragUpYOffset} L ${arrowDragDown_TopPointEndX + arrowDragUpXOffset} ${arrowDragDown_TopPointEndY + Float64(model.waterDropYMiddleCoordinate) - arrowDragUpYOffset}L ${dragRefreshData.startX + arrowDragUpXOffset} ${dragRefreshData.startY + Float64(model.waterDropYMiddleCoordinate) - arrowDragUpYOffset} L ${arrowDragDown_BottomPointEndX + arrowDragUpXOffset} ${arrowDragDown_BottomPointEndY + Float64(model.waterDropYMiddleCoordinate) - arrowDragUpYOffset}"

                        if (this.model.waterDropYTopCoordinate > 459 && this.model.waterDropYTopCoordinate < 500) {
                            pathCmd = ""
                            dragPathCmd = ""
                        }
//                        onDraw()
                        dropMoveDraw()
                    } else if (this.model.refreshState == 2 && this.model.waterDropYTopCoordinate > 500) {
                        dragUpFlag = false
                        onDraw()
                        dropMoveDraw()
                    }
                }
        }
    }

    protected override func aboutToAppear() {
        this.model.setInitHeaderHeight(200.0)
        this.model.setHeaderHeight(200.0)
        this.refreshData.setBarColor(Color.BLACK).setCircleRadius(50.0).initDate()
        this.model.setRefreshHeaderCallback({=> dropMoveDraw()})
        if (this.model.initRefreshing) {
            this.model.refreshHeaderCallback()
            this.model.initRefreshing = false
        }
    }

    protected override func aboutToDisappear(): Unit {
        isDisposed = true
    }

    func build() {
        Flex() {
            if (model.refreshState == 1) {
                Stack(Alignment.Center) {
                    Path()
                        .width(100.percent).height(100.percent).strokeWidth(2).stroke(model.backgroundColor).commands(
                        this.pathCmd).fill(Color.WHITE)
                }
            } else if (model.refreshState == 2) {
                if (this.dragUpFlag) {
                    Stack() {
                        Path()
                            .width(100.percent).height(100.percent).strokeWidth(2).stroke(model.backgroundColor).commands(
                            this.pathCmd).fill(Color.WHITE).antiAlias(true)
                        Path().commands(this.dragPathCmd).width(100.percent).height(100.percent).strokeWidth(3).fill(
                            Color.WHITE).stroke(model.backgroundColor)
                    }
                } else {
                    Stack() {
                        Path()
                            .strokeWidth(2).stroke(model.backgroundColor).commands("M70 70 A 70 70 0 1 1 70 69.9")
                            .width(100.percent).height(100.percent).fill(model.backgroundColor).margin(
                            left: px2vp(Int64(screenWidth).px).getOrThrow().value, top: getTopMarginValue1())
                        Path()
                            .strokeWidth(3).stroke(Color.WHITE).commands(refreshData.svgPath).fill(
                            model.backgroundColor).width(100.percent).height(100.percent).margin(
                            left: px2vp(Int64(this.screenWidth - 140).px).getOrThrow().value + 10.0,
                            top: getTopMarginValue2())
                    }
                }
            }
        }.width(100.percent)
    }

    func getTopMarginValue1(): Float64 {
        return Float64(this.screenHeight) / 5.0
    }

    func getTopMarginValue2(): Float64 {
        return Float64(this.screenHeight) / 5.0 + 10.0
    }

    func onDraw() {
        if (this.refreshData.isSpinning) {
            if ((this.refreshData.barExtraLength + this.refreshData.minAngle) < 180.0) {
                this.refreshData.angleFlag = 0
            } else {
                this.refreshData.angleFlag = 1
            }
            let deltaTime = SystemDateTime.getTime(isNano: true) * Duration.nanosecond - this.refreshData.lastTimeAnimated
            let deltaNormalized = (deltaTime * this.refreshData.spinSpeed).toSeconds()
            refreshData.progress += Float64(deltaNormalized)
            if (this.refreshData.progress > 360.0) {
                this.refreshData.progress -= 360.0
            }
            let radian = this.refreshData.progress * Float64.getPI() / 180.0
            this.refreshData.startX = this.refreshData.circleRadius + (this.refreshData.radius * sin(radian))
            this.refreshData.startY = this.refreshData.circleRadius - (this.refreshData.radius * cos(radian))
            var tempDeltaTime = (deltaTime).toMilliseconds()
            this.updateBarLength(tempDeltaTime)
            this.refreshData.lastTimeAnimated = SystemDateTime.getTime(isNano: true) * Duration.nanosecond
            this.calculation()
            this.refreshData.targetAngle = this.refreshData.progress + this.refreshData.barExtraLength + this.
                refreshData.minAngle
            if (this.refreshData.targetAngle > 360.0) {
                this.refreshData.targetAngle = this.refreshData.targetAngle - 360.0
            }
            this.refreshData.svgPath = "M${this.refreshData.startX} ${this.refreshData.startY} A ${this.refreshData.radius} ${this.refreshData.radius}, 0, ${this.refreshData.angleFlag}, ${this.refreshData.directionFlag}, ${this.refreshData.endX} ${this.refreshData.endY}"
            this.refreshData.mProgress = "Progress:"
        }
    }

    func calculation() {
        let radian = this.refreshData.targetAngle * Float64.getPI() / 180.0
        this.refreshData.endX = this.refreshData.circleRadius + (this.refreshData.radius * sin(radian))
        this.refreshData.endY = this.refreshData.circleRadius - (this.refreshData.radius * cos(radian))
        if ((this.refreshData.circleRadius - 1.0) < this.refreshData.endX && this.refreshData.endX < this.refreshData.
            circleRadius && (this.refreshData.circleRadius - this.refreshData.endX) < 0.01) {
            this.refreshData.endX = this.refreshData.circleRadius - 0.01
        }
    }

    func updateBarLength(deltaTimeInMilliSeconds: Int64): Unit {
        if (this.refreshData.pausedTimeWithoutGrowing >= this.refreshData.pauseGrowingTime) {
            this.refreshData.timeStartGrowing += deltaTimeInMilliSeconds
            if (this.refreshData.timeStartGrowing > this.refreshData.barSpinCycleTime) {
                this.refreshData.timeStartGrowing -= this.refreshData.barSpinCycleTime
                this.refreshData.pausedTimeWithoutGrowing = 0
                this.refreshData.barGrowingFromFront = !this.refreshData.barGrowingFromFront
            }
            let distance = cos(
                (Float64(this.refreshData.timeStartGrowing) / Float64(this.refreshData.barSpinCycleTime) + 1.0) * Float64.getPI()) / 2.0 + 0.5
            let destLength = (this.refreshData.maxAngle - this.refreshData.minAngle)
            if (this.refreshData.barGrowingFromFront) {
                this.refreshData.barExtraLength = distance * destLength
            } else {
                let newLength = destLength * (1.0 - distance)
                this.refreshData.progress += (this.refreshData.barExtraLength - newLength)
                this.refreshData.barExtraLength = newLength
            }
        } else {
            this.refreshData.pausedTimeWithoutGrowing += deltaTimeInMilliSeconds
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
        this.radius = this.circleRadius - this.barWidth
        this.startX = this.circleRadius
        this.startY = this.barWidth
        let closureRadian = 359.99 * Float64.getPI() / 180.0
        let closureX = this.circleRadius + (this.radius * sin(closureRadian))
        this.closureY = this.circleRadius - (this.radius * cos(closureRadian))
        this.rimSvgPath = "M${startX} ${startY} A ${radius} ${radius}, 0, 1, ${directionFlag}, ${closureX} ${closureY}Z"
        
        if (this.isSpinning) {
            let radian = this.minAngle * Float64.getPI() / 180.0
            this.endX = this.circleRadius + (this.radius * sin(radian))
            this.endY = this.circleRadius - (this.radius * cos(radian))
            this.svgPath = "M${startX} ${startY} A ${radius} ${radius}, 0, ${angleFlag}, ${directionFlag}, ${endX} ${endY}"
        } else {
            if (this.mTargetProgress == 1.0) {
                this.maxAngle = 359.99
            } else {
                this.maxAngle = this.mTargetProgress * 360.0
            }
        }
        this.lastTimeAnimated = SystemDateTime.getTime(isNano: true) * Duration.nanosecond
        if (!interval.isNone()) {
            interval.getOrThrow().cancel()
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
