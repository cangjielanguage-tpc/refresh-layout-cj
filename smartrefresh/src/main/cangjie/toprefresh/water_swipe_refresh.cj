package smartrefresh.toprefresh

import ohos.base.*
import ohos.component.*
import ohos.state_manage.*
import ohos.state_macro_manage.*
import std.math.*
import std.sync.*
import std.time.*
import ohos.display.*
import ohos.hilog.*
import ohos.concurrency.launch

@Component
public class WaterSwipe {
    @Link
    var model: SmartRefreshModel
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
    private var arrowPositionStartX: Float64 = Float64(this.screenWidth) / 2.0
    private var arrowPositionStartY: Float64 = 100.0

    // 动画刷新速率，30ms刷新一次
    var timerRefreshRate: Duration = 30 * Duration.millisecond
    // 记录结束动画持续时长
    var endAnimationTime: Duration = 0 * Duration.millisecond
    // 是否可以刷新，已经在刷新中为false，可以刷新为true
    var refreshCanStart: Bool = true
    // 组件销毁后置为true，用于拦截已排队的launch任务，避免销毁后重新注册定时器
    private var isDisposed: Bool = false

    func ondraw(): Unit {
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
                    let topCircleRadius: Int64 = 100
                    let initStartX: Float64 = Float64(Int64(this.screenWidth) / 2 - topCircleRadius)
                    var initStartY: Float64
                    if (this.model.initHeaderHeight < 100.0) {
                        initStartY = model.headerHeight - (this.model.headerHeight - this.model.initHeaderHeight)
                    } else {
                        initStartY = model.headerHeight - 100.0
                    }
                    this.arrowPositionStartY = initStartY

                    if (model.refreshState == 3) {
                        refreshCanStart = true
                        // 更新持续时间
                        endAnimationTime += timerRefreshRate
                        // 判断持续时间是否超过设置
                        if (endAnimationTime >= model.getRefreshFinishStopDuration()) {
                            // 超过就通知主界面结束刷新
                            endAnimationTime = 0 * Duration.millisecond
                            model.refreshHeaderComplete()
                        } else {
                            launch {
                                this.bottomWaterCmd = ""
                                this.middleWaterCmd = ""
                                this.waterTopPathCmd = ""
                                this.dragPathCmd = ""
                            }
                            ondraw() // 继续调用自己，保持刷新
                        }
                    } else if (model.refreshState == 1) {
                        dragRefreshData.svgPath = ""
                        this.waterTopPathCmd = "M ${initStartX},${initStartY} a ${topCircleRadius} ${topCircleRadius} 90 1 1 0 1 Z"
                        this.bottomCircleRadius = 100.0 - pow(this.model.getOffset() , 0.8) * 45.0
                        let bottomCircleStartX = initStartX + Float64(topCircleRadius) - this.bottomCircleRadius // 450 + 100
                        let getOffset = this.model.getOffset() * this.model.initHeaderHeight
                        var bottomCircleStartY: Float64
                        if (this.model.headerHeight > this.model.initHeaderHeight) {
                            bottomCircleStartY = ((this.model.headerHeight - this.model.initHeaderHeight + initStartY) * 3.0)
                        } else {
                            bottomCircleStartY = initStartY
                        }
                        let leftMiddleX = (initStartX + bottomCircleStartX) / 2.0 + 20.0
                        let leftMiddleY = (initStartY + bottomCircleStartY) / 2.0
                        let rightMiddleX = (initStartX + 2.0 * Float64(topCircleRadius) + bottomCircleStartX + 2.0 * this.
                            bottomCircleRadius) / 2.0 - 20.0
                        let bottomCircleEndX = bottomCircleStartX + 2.0 * this.bottomCircleRadius
                        let topCircleEndX = initStartX + 2.0 * Float64(topCircleRadius)
                        this.bottomWaterCmd = " M ${bottomCircleStartX} ${bottomCircleStartY} a ${this.bottomCircleRadius} ${this.bottomCircleRadius} 90 1 1 0 1 Z"
                        this.middleWaterCmd = "M ${initStartX} ${initStartY} C ${initStartX} ${initStartY} ${leftMiddleX} ${leftMiddleY} ${bottomCircleStartX} ${bottomCircleStartY} M${bottomCircleStartX} ${bottomCircleStartY} L${bottomCircleEndX} ${bottomCircleStartY} C${bottomCircleEndX} ${bottomCircleStartY} ${rightMiddleX} ${leftMiddleY} ${topCircleEndX} ${initStartY} L${initStartX} ${initStartY} "
                        //顶部圆形中的刷新
                        let increase_distanceToAngle: Float64 = 360.0 * this.model.headerHeight / (this.model.initHeaderHeight * 2.0)
                        let reduce_distanceToAngle: Float64 = 135.0 * this.model.headerHeight / (this.model.initHeaderHeight * 3.0)
                        var arrowTopRadian: Float64 = 0.0
                        var arrowBottomRadian: Float64 = 0.0
                        if ((increase_distanceToAngle - reduce_distanceToAngle) < 180.0) {
                            this.arrowAngleFlag = 0
                        } else {
                            arrowTopRadian = (increase_distanceToAngle - this.arrowAngle - 10.0) * Float64.getPI() / 180.0 //减10是基于效果
                            arrowBottomRadian = (increase_distanceToAngle - this.arrowAngle * 3.0 - 10.0) * Float64.getPI() / 180.0
                            this.arrowAngleFlag = 1
                        }
                        let increaseRadian = increase_distanceToAngle * Float64.getPI() / 180.0
                        let reduceRadian = reduce_distanceToAngle * Float64.getPI() / 180.0
                        this.dragRefreshData.radius = this.dragRefreshData.circleRadius - this.dragRefreshData.barWidth
                        this.dragRefreshData.startX = this.arrowPositionStartX + (this.dragRefreshData.radius * cos(increaseRadian))
                        this.dragRefreshData.startY = this.arrowPositionStartY + (this.dragRefreshData.radius * sin(increaseRadian))
                        this.dragRefreshData.endX = this.arrowPositionStartX + (this.dragRefreshData.radius * cos(reduceRadian))
                        this.dragRefreshData.endY = this.arrowPositionStartY + (this.dragRefreshData.radius * sin(reduceRadian))
                        let arrowTopPointEndX = this.dragRefreshData.startX + (this.ArrowRadius * cos(arrowTopRadian))
                        let arrowTopPointEndY = this.dragRefreshData.startY + (this.ArrowRadius * sin(arrowTopRadian))
                        let arrowBottomPointEndX = this.dragRefreshData.startX + (this.ArrowRadius * cos(arrowBottomRadian))
                        let arrowBottomPointEndY = this.dragRefreshData.startY + (this.ArrowRadius * sin(arrowBottomRadian))
                        if (this.arrowAngleFlag == 0) {
                            this.dragPathCmd = "M${this.dragRefreshData.endX} ${this.dragRefreshData.endY} A ${this.dragRefreshData.radius} ${this.dragRefreshData.radius}, 0, ${this.arrowAngleFlag}, ${this.dragRefreshData.directionFlag}, ${this.dragRefreshData.startX} ${this.dragRefreshData.startY}"
                        } else {
                            this.dragPathCmd = "M ${this.dragRefreshData.endX} ${this.dragRefreshData.endY} A ${this.dragRefreshData.radius} ${this.dragRefreshData.radius}, 0, ${this.arrowAngleFlag}, ${this.dragRefreshData.directionFlag}, ${this.dragRefreshData.startX} ${this.dragRefreshData.startY}"
                            this.arrowPathCmd = "M${arrowTopPointEndX} ${arrowTopPointEndY}L ${this.dragRefreshData.startX} ${this.dragRefreshData.startY} L ${arrowBottomPointEndX} ${arrowBottomPointEndY}"
                        }
                        this.refresh = !this.refresh
                        ondraw()
                    } else {
                        launch {
                            this.bottomWaterCmd = ""
                            this.middleWaterCmd = ""
                            this.waterTopPathCmd = ""
                            this.dragPathCmd = ""
                            ondraw()
                        }
                    }
                }
            }
    }

    protected override func aboutToAppear(): Unit {
        model.setInitHeaderHeight(200.0).setHeaderHeight(200.0).setZHeaderIndex(99).setZMainIndex(-1).setBackgroundShadowColor(Color.WHITE)
        model.setRefreshHeaderCallback({ =>
            ondraw()
        })
        if (model.initRefreshing) {
            model.refreshHeaderCallback()
            model.initRefreshing = false
        }
    }

    protected override func aboutToDisappear(): Unit {
        isDisposed = true
        if (model.headerRefreshId.isSome()) {
            this.model.headerRefreshId.getOrThrow().cancel()
            model.headerRefreshId = Option<Timer>.None
        }
    }

    func build() {
        Flex(FlexParams(justifyContent:FlexAlign.Center)) {
            if (model.refreshState == 2) {
                Stack(Alignment.Center) {
                    Image(pullRefreshImage).width(50.0).height(50.0).margin(top: 30.0).backgroundColor(Color.WHITE)
                }.width(100.percent).height(100.percent)
            } else if (model.refreshState == 1) {
                Stack(Alignment.Center) {
                        Stack(Alignment.Center) {
                            Path().width(100.percent).height(this.model.headerHeight).commands(this.bottomWaterCmd).fill(
                                model.backgroundColor)
                            Path().width(100.percent).height(this.model.headerHeight).commands(this.middleWaterCmd).fill(
                                model.backgroundColor)
                            Path().width(100.percent).height(this.model.headerHeight).commands(this.waterTopPathCmd).
                                fill(model.backgroundColor)
                            Path().width(100.percent).height(this.model.headerHeight).commands(this.dragPathCmd).
                                strokeWidth(3).fill(model.backgroundColor).stroke(Color.WHITE).margin(top: 0.0,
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
        this.radius = this.circleRadius - this.barWidth
        this.startX = this.circleRadius
        this.startY = this.barWidth

        let closureRadian = 359.99 * Float64.getPI() / 180.0

        let closureX = this.circleRadius + (this.radius * sin(closureRadian))
        this.closureY = this.circleRadius - (this.radius * cos(closureRadian))
        this.rimSvgPath = "M${this.startX} ${this.startY} A ${this.radius} ${this.radius}, 0, 1, ${this.directionFlag}, ${closureX} ${this.closureY}Z"

        if (this.isSpinning) {
            let radian = this.minAngle * Float64.getPI() / 180.0
            this.endX = this.circleRadius + (this.radius * sin(radian))
            this.endY = this.circleRadius - (this.radius * cos(radian))
            this.svgPath = "M${this.startX} ${this.startY} A ${this.radius} ${this.radius}, 0, ${this.angleFlag}, ${this.directionFlag}, ${this.endX} ${this.endY}"
        } else {
            if (this.mTargetProgress == 1.0) {
                this.maxAngle = 359.99
            } else {
                this.maxAngle = this.mTargetProgress * 360.0
            }
        }
        this.lastTimeAnimated = DateTime.now().toUnixTimeStamp().toNanoseconds() / 1000000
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
