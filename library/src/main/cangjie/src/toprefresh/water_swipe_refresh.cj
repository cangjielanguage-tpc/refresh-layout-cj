/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights resvered.
 */
package smartrefresh.toprefresh

import ohos.base.*
import ohos.component.*
import ohos.state_manage.*
import ohos.state_macro_manage.*
import std.math.*
import std.sync.*
import std.time.*
import ohos.display.*

@Component
public class WaterSwipe {
    @Link
    var model: SmartRefreshModel
    @State
    var refresh: Bool = false
    // 顶部水波计划命令
    private var waterTopPathCmd: String = ''
    // 底部水波命令
    private var bottomWaterCmd: String = ''
    // 中部水波命令
    @State
    var middleWaterCmd: String = ''
    // 阳光刷新ID
    private var sunRefreshID: ?Timer = Option<Timer>.None
    // 阳光刷新ID清楚标志
    private var sunRefreshIDClearFlag: Bool = true
    // 底部圆半径
    private var bottomCircleRadius: Float64 = 0.0
    // 刷新选择命令
    private var refreshSelectPth: String = ''
    // 阳光命令数组
    private var sunPthArray: Array<Float64> = [250.0, 200.0, 250.0, 140.0, 270.0, 220.0, 330.0, 220.0, 250.0, 240.0,
        250.0, 300.0, 230.0, 220.0, 170.0, 220.0, 264.0, 208.0, 306.0, 167.0, 264.0, 234.0, 306.0, 276.0, 236.0, 234.0,
        194.0, 274.0, 236.0, 208.0, 194.0, 171.0]
    // 下拉刷新时的箭头***
    private var dragRefreshData: WaterSwipeModel = WaterSwipeModel().initDate()
    // 拖动时的命令
    private var dragPathCmd: String = ''
    // 箭头半径
    private var ArrowRadius: Float64 = 30.0
    // 箭头角度
    private var arrowAngle: Float64 = 45.0
    // 箭头路径命令
    private var arrowPathCmd: String = ''
    // 箭头角度标志
    private var arrowAngleFlag: Int64 = 0

    // 下拉刷新图像
    private var pullRefreshImage: CJResource = @r(app.media.ic_loading)
    // 屏幕宽度
    private var screenWidth: Int32 = getDefaultDisplaySync().width
    // 箭头位置开始X
    private var arrowPositionStartX: Float64 = Float64(this.screenWidth) / 2.0 //330

    // 箭头位置开始Y
    private var arrowPositionStartY: Float64 = 100.0

    // 计算阳光偏移
    func caculateSunOffset(sunXOffset: Float64, sunYOffset: Float64): Unit {
        var index: Int64 = 0
        for (item in sunPthArray) {
            let itemRemainder = index % 4
            if (itemRemainder == 0) {
                this.refreshSelectPth = "${this.refreshSelectPth} M ${this.sunPthArray[index] + sunXOffset}"
            }
            if (itemRemainder == 1) {
                this.refreshSelectPth = "${this.refreshSelectPth} ${this.sunPthArray[index] + sunYOffset}"
            }
            if (itemRemainder == 2) {
                this.refreshSelectPth = "${this.refreshSelectPth} L ${this.sunPthArray[index] + sunXOffset}"
            }
            if (itemRemainder == 3) {
                this.refreshSelectPth = "${this.refreshSelectPth} ${this.sunPthArray[index] + sunYOffset}"
            }
            index += 1
        }
    }

    func ondraw(): Unit {
        refreshSunFunction()
        model.headerRefreshId = Timer.repeatDuring(
            model.refreshDuration,
            0 * Duration.millisecond,
            30 * Duration.millisecond,
            {
                =>
                if (model.refreshState == 3) {
                    if (sunRefreshIDClearFlag) {
                        sunRefreshIDClearFlag = false
                        Timer.once(model.refreshDuration) {
                            if (sunRefreshID.isSome()) {
                                sunRefreshID.getOrThrow().cancel()
                            }
                            sunRefreshIDClearFlag = true
                            sunRefreshID = Option<Timer>.None
                        }
                    }
                }
                let topCircleRadius: Int64 = 100
                let initStartX: Float64 = Float64(Int64(this.screenWidth) / 2 - topCircleRadius)
                var initStartY: Float64
                if (this.model.initHeaderHeight < 100.0) {
                    initStartY = this.model.headerHeight - this.model.initHeaderHeight
                } else {
                    initStartY = 100.0
                }
                this.arrowPositionStartY = initStartY
                // 重新刷新
                if (1 == this.model.refreshState) {
                    dragRefreshData.svgPath = ""
                    this.waterTopPathCmd = "M ${initStartX},${initStartY} a ${topCircleRadius} ${topCircleRadius} 90 1 1 0 1 Z"
                    this.bottomCircleRadius = 100.0 - pow(this.model.getOffset(), 0.8) * 45.0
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
                    let increase_distanceToAngle: Float64 = 360.0 * this.model.headerHeight / (this.model.
                        initHeaderHeight * 2.0)
                    let reduce_distanceToAngle: Float64 = 135.0 * this.model.headerHeight / (this.model.initHeaderHeight *
                        3.0)
                    var arrowTopRadian: Float64 = 0.0
                    var arrowBottomRadian: Float64 = 0.0
                    if ((increase_distanceToAngle - reduce_distanceToAngle) < 180.0) {
                        this.arrowAngleFlag = 0
                    } else {
                        arrowTopRadian = (increase_distanceToAngle - this.arrowAngle - 10.0) * Float64.PI / 180.0 //减10是基于效果
                        arrowBottomRadian = (increase_distanceToAngle - this.arrowAngle * 3.0 - 10.0) * Float64.PI /
                            180.0
                        this.arrowAngleFlag = 1
                    }
                    let increaseRadian = increase_distanceToAngle * Float64.PI / 180.0
                    let reduceRadian = reduce_distanceToAngle * Float64.PI / 180.0
                    this.dragRefreshData.radius = this.dragRefreshData.circleRadius - this.dragRefreshData.barWidth
                    this.dragRefreshData.startX = this.arrowPositionStartX + (this.dragRefreshData.radius * cos(
                        increaseRadian))
                    this.dragRefreshData.startY = this.arrowPositionStartY + (this.dragRefreshData.radius * sin(
                        increaseRadian))
                    this.dragRefreshData.endX = this.arrowPositionStartX + (this.dragRefreshData.radius * cos(
                        reduceRadian))
                    this.dragRefreshData.endY = this.arrowPositionStartY + (this.dragRefreshData.radius * sin(
                        reduceRadian))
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
                } else { //清除上一次的数据
                    this.bottomWaterCmd = ""
                    this.middleWaterCmd = ""
                    this.waterTopPathCmd = ""
                    this.dragPathCmd = ""
                }
            },
            style: CatchupStyle.Burst
        )
    }

    // 刷新阳光功能
    func refreshSunFunction(): Unit {
        Timer.repeatDuring(
            model.refreshDuration,
            0 * Duration.millisecond,
            200 * Duration.millisecond,
            {
                => animateTo(
                    AnimateParam(
                        duration: 150,
                        delay: 50,
                        onFinish: {
                            => Image(pullRefreshImage)
                        }
                    ),
                    {
                        =>
                    }
                )
            }
        )
    }

    // 即将出现
    protected override func aboutToAppear(): Unit {
        this.model.setInitHeaderHeight(200.0).setHeaderHeight(200.0).setZHeaderIndex(99).setZMainIndex(-1).
            setBackgroundShadowColor(Color.WHITE)
        this.model.setRefreshHeaderCallback({=> this.ondraw()})
        if (this.model.initRefreshing) {
            this.model.refreshHeaderCallback()
            this.model.initRefreshing = false
        }
    }

    // 即将消失
    protected override func aboutToDisappear(): Unit {
        if (model.headerRefreshId.isSome()) {
            this.model.headerRefreshId.getOrThrow().cancel()
            model.headerRefreshId = Option<Timer>.None
        }
        if (sunRefreshID.isSome()) {
            this.sunRefreshID.getOrThrow().cancel()
            sunRefreshID = Option<Timer>.None
        }
    }

    // 构建
    func build() {
        Flex() {
            if (model.refreshState == 2) { //松开过后的刷新样式
                Stack() {
                    Image(pullRefreshImage).width(100.0).height(100.0).margin(top: 30.0)
                }.width(100.percent)
            } else if (model.refreshState == 1) { //拖住过程中的样式
                Stack(Alignment.Center) {
                    if (this.model.latestYOffset < 300.0 && this.model.latestYOffset > 75.0) {
                    } else {
                        Stack(Alignment.Center) {
                            Path().width(100.percent).height(this.model.headerHeight).commands(this.bottomWaterCmd).fill(
                                this.model.backgroundColor)
                            Path().width(100.percent).height(this.model.headerHeight).commands(this.middleWaterCmd).fill(
                                this.model.backgroundColor)
                            Path().width(100.percent).height(this.model.headerHeight).commands(this.waterTopPathCmd).
                                fill(this.model.backgroundColor)
                            Path().width(100.percent).height(this.model.headerHeight).commands(this.dragPathCmd).
                                strokeWidth(3).fill(this.model.backgroundColor).stroke(Color.WHITE).margin(top: 0.0,
                                left: 0.0)
                        }
                    }
                }
            }
        }.backgroundColor(Color.WHITE)
    }
}

@Observed
public class WaterSwipeModel {
    //画笔宽度
    @Publish
    var barWidth: Float64 = 5.0
    //轮圈宽度
    @Publish
    var rimWidth: Float64 = 5.0
    //画笔颜色
    var barColor: Color = Color(0X5588FF)
    // 大/小角度弧标志  0为小角度
    var angleFlag: UInt32 = 0
    // 圆弧最小角度
    var minAngle: Float64 = 16.0
    // 圆弧最大角度
    var maxAngle: Float64 = 270.0
    //半径
    var circleRadius: Float64 = 50.0
    //真实半径
    @Publish
    var radius: Float64 = 0.0
    // 在 minAngle 基础上，额外需要绘制的角度
    var barExtraLength: Float64 = 0.0
    // 需要绘制到的角度
    var targetAngle: Float64 = 0.0
    // 圆弧递增或递减的标记  true表示递增
    var barGrowingFromFront: Bool = true
    // 逆时针顺时针标志 1表示顺时针
    var directionFlag: Float64 = 1.0
    // svg路径
    @Publish
    var svgPath: String = ""
    // 绘制终点的X轴坐标
    @Publish
    var endX: Float64 = 0.0
    //绘制终点的Y轴坐标
    @Publish
    var endY: Float64 = 0.0
    //起始位置
    @Publish
    var startX: Float64 = 0.0
    @Publish
    var startY: Float64 = 0.0
    // 目标进度值
    var mTargetProgress: Float64 = 1.0
    // 进度值
    var mProgress: String = "0"
    // 起始角度
    var progress: Float64 = 0.0
    //轮圈颜色
    var rimColor: Color = Color.WHITE
    // 近似闭合的坐标
    var closureY: Float64 = 0.0
    // 每1ms的旋转角度，例：230 每1s旋转 230 度    (270-16)/0.46 = 230
    var spinSpeed: Float64 = 230.0
    //轮圈的svg路径
    var rimSvgPath: String = ""
    // 是否是动态进度轮
    var isSpinning: Bool = true
    // 是否是线性进度轮
    var linearProgress: Bool = false
    //圆弧处在最大或者最小角度时，保持当时状态的时间，简而言之，当圆弧为的角度为 barLength
    //圆弧处在最大或者最小角度时，保持当时状态的时间，简而言之，当圆弧为的角度为 barLength
    // 或者 barMaxLength 时，都会在 pauseGrowingTime 这个时间后才会继续变化，最大向最小变化，最小向最大变化，可以理解为 delayTime
    var pauseGrowingTime: Int64 = 200
    // 圆弧 递增/递减 已经经历时间
    var timeStartGrowing: Int64 = 0
    //圆弧 从最小到最大/从最大到最小 的总时间
    var barSpinCycleTime: Int64 = 460
    // 圆弧在 最大/最小 角度保持的时间
    var pausedTimeWithoutGrowing: Int64 = 0
    //上一次绘制的时间
    var lastTimeAnimated: Int64 = 0

    //初始化
    func initDate(): WaterSwipeModel {
        this.radius = this.circleRadius - this.barWidth
        this.startX = this.circleRadius
        this.startY = this.barWidth
        // 近似一个完整的回环(轮圈)
        let closureRadian = 359.99 * Float64.PI / 180.0
        // 近似闭合的坐标
        let closureX = this.circleRadius + (this.radius * sin(closureRadian))
        this.closureY = this.circleRadius - (this.radius * cos(closureRadian))
        this.rimSvgPath = "M${this.startX} ${this.startY} A ${this.radius} ${this.radius}, 0, 1, ${this.directionFlag}, ${closureX} ${this.closureY}Z"
        // 计算弧度
        if (this.isSpinning) {
            let radian = this.minAngle * Float64.PI / 180.0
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
