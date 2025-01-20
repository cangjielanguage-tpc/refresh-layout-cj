/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights reserved.
 */
package refreshlayout.beziercircle

import ohos.state_macro_manage.*

@Component
public class BezierCircleBottom {
    @Link
    var model: SmartRefreshSecondModel // model数据

    @State
    var classicsSimple: BezierCircleBottomModel = BezierCircleBottomModel() // 底部model数据

    @State
    var smoothPathCmd: String = '' // path路径

    var bounceCount: Int64 = 0

    var bounceMaxOffset: Float64 = 100.0

    var multiple3: Float64 = 3.0 // 获取当前手机的px/vp的比值

    var screenWidth: Int32 = getDefaultDisplaySync().width // 屏幕宽度

    public var footerRefreshId: ?Timer = Option<Timer>.None // 定时器对象

    protected override func aboutToAppear(): Unit {
        multiple3 = pxTovpRes()
        classicsSimple
            .setBarColor(Color.WHITE)
            .setCircleRadius(110.0)
            .initData()
        model.setRefreshBottomCallback({
            => draw()
        })
    }

    func draw(): Unit {
        footerRefreshId = Timer.repeat(
            Duration.Zero,
            50 * Duration.millisecond,
            {
                =>
                    spawn (Main) {
//                    let topHeight = model.initFooterHeight * multiple3
                    if (RefreshStateEnum.TO_REFRESH == model.refreshState) {
//                        bounceCount = 0
//                        let bottomCircleStartY = model.footerHeight * multiple3
//                        smoothPathCmd = "M0 0 L0 ${topHeight} S${screenWidth / 2} ${bottomCircleStartY} ${screenWidth} ${topHeight} L${screenWidth} 0 Z"
                    } else if (RefreshStateEnum.REFRESHING == model.refreshState) {
//                        var bottomCircleStartY = 0.0
//                        if (bounceCount < 20) { // 1000/30 约等于66
//                            bounceCount += 1
//                            if (bounceMaxOffset <= 0.0) {
//                                bounceMaxOffset = 100.0 - Float64(bounceCount) * 5.0 // 第二次在50位置开始
//                            }
//                            bottomCircleStartY = (model.initFooterHeight - bounceMaxOffset) * multiple3
//                            bounceMaxOffset -= 10.0
//                        } else {
//                            bottomCircleStartY = model.initFooterHeight * multiple3
//                        }
//                        smoothPathCmd = "M0 0 L0 ${topHeight} S${screenWidth / 2} ${bottomCircleStartY} ${screenWidth} ${topHeight} L${screenWidth} 0 Z"
//                        onDraw()
                    } else {
                        footerRefreshId?.cancel()
                        footerRefreshId = Option<Timer>.None
                    }
                }
            },
            style: CatchupStyle.Burst
        )
    }

    func onDraw() {
        // 动态绘制
        if (classicsSimple.isSpinning) {
            if ((classicsSimple.barExtraLength + classicsSimple.minAngle) < 180.0) {
                classicsSimple.angleFlag = 0
            } else {
                classicsSimple.angleFlag = 1
            }
            // 增量时间
            let deltaTime = DateTime
                .now()
                .toUnixTimeStamp()
                .toNanoseconds() - classicsSimple.lastTimeAnimated
            let deltaNormalized = Float64(deltaTime) * classicsSimple.spinSpeed / 1000000000.0
            classicsSimple.progress += deltaNormalized
            if (classicsSimple.progress > 360.0) {
                classicsSimple.progress -= 360.0
            }
            let radian = classicsSimple.progress * Float64.PI / 180.0
            classicsSimple.startX = classicsSimple.circleRadius + (classicsSimple.radius * sin(radian))
            classicsSimple.startY = classicsSimple.circleRadius - (classicsSimple.radius * cos(radian))
            // 计算需要额外绘制的角度
            updateBarLength(deltaTime)
            classicsSimple.lastTimeAnimated = DateTime
                .now()
                .toUnixTimeStamp()
                .toNanoseconds()
            // 计算坐标
            calculation()
            classicsSimple.targetAngle = classicsSimple.progress + classicsSimple.barExtraLength + classicsSimple
                .minAngle
            if (classicsSimple.targetAngle > 360.0) {
                classicsSimple.targetAngle = classicsSimple.targetAngle - 360.0
            }
            classicsSimple.svgPath = "M${classicsSimple.startX} ${classicsSimple.startY} A ${classicsSimple.radius} ${classicsSimple.radius}, 0, ${classicsSimple.angleFlag}, ${classicsSimple.directionFlag}, ${classicsSimple.endX} ${classicsSimple.endY}"
            classicsSimple.mProgress = "Progress:"
        }
    }

    func calculation() {
        // 计算弧度
        let radian = classicsSimple.targetAngle * Float64.PI / 180.0
        classicsSimple.endX = classicsSimple.circleRadius + (classicsSimple.radius * sin(radian))
        classicsSimple.endY = classicsSimple.circleRadius - (classicsSimple.radius * cos(radian))
        // 控制起点终点无限接近时正常画圆
        if ((classicsSimple.circleRadius - 1.0) < classicsSimple.endX && classicsSimple.endX < classicsSimple
            .circleRadius && (classicsSimple.circleRadius - classicsSimple.endX) < 0.01) {
            classicsSimple.endX = classicsSimple.circleRadius - 0.01
        }
    }

    func updateBarLength(deltaTimeInMilliSeconds: Int64) {
        // 到达最大小最小角的保持时间
        if (classicsSimple.pausedTimeWithoutGrowing >= classicsSimple.pauseGrowingTime) {
            classicsSimple.timeStartGrowing += deltaTimeInMilliSeconds
            // 计算递增递减
            if (classicsSimple.timeStartGrowing > classicsSimple.barSpinCycleTime) {
                classicsSimple.timeStartGrowing -= classicsSimple.barSpinCycleTime
                classicsSimple.pausedTimeWithoutGrowing = 0
                // 递增递减切换
                classicsSimple.barGrowingFromFront = !classicsSimple.barGrowingFromFront
            }
            let distance = cos(Float64(classicsSimple.timeStartGrowing / classicsSimple.barSpinCycleTime + 1) * Float64
                .PI) / 2.0 + 0.5
            // 目标角度
            let destLength = (classicsSimple.maxAngle - classicsSimple.minAngle)
            if (classicsSimple.barGrowingFromFront) {
                // 递增
                classicsSimple.barExtraLength = distance * destLength
            } else {
                //递减
                let newLength = destLength * (1.0 - distance)
                classicsSimple.progress += (classicsSimple.barExtraLength - newLength)
                classicsSimple.barExtraLength = newLength
            }
        } else {
            classicsSimple.pausedTimeWithoutGrowing += deltaTimeInMilliSeconds
        }
    }

    func build() {
        Flex() {
            if (model.refreshState == RefreshStateEnum.REFRESHING) { //松开过后的刷新样式
                Text("22222222222")
                    .width(100.percent)
                    .height(100.percent)
                    .textAlign(TextAlign.Center)
//                Stack(Alignment.Center) {
//                    Path()
//                        .width(100.percent)
//                        .height(model.headerHeight)
//                        .commands(smoothPathCmd)
//                        .backgroundColor(Color.GRAY)
//                        .fill(model.getBackgroundColor())
//                        .translate(x: -11, y: -17)
//                    Circle(width: 40, height: 40)
//                        .fillOpacity(3)
//                        .stroke(Color.WHITE)
//                        .strokeWidth(2.0)
//                        .fill(Color.WHITE)
//                        .translate(x: 0, y: 3)
//                    Path()
//                        .strokeWidth(8.0)
//                        .fillOpacity(0)
//                        .stroke(classicsSimple.barColor)
//                        .commands(classicsSimple.svgPath)
//                        .width(80)
//                        .height(80)
//                        .zIndex(2)
//                        .margin(left: 23, right: 18)
//                        .opacity(1)
//                        .translate(x: 4.0, y: 9.5)
//                }
//                .width(100.percent)
//                .height(100.percent)
            } else if (model.refreshState == RefreshStateEnum.TO_REFRESH) {
                Text("11111111111")
                    .width(100.percent)
                    .height(100.percent)
                    .textAlign(TextAlign.Center)
//                Stack(Alignment.Center) {
//                    Path()
//                        .width(100.percent)
//                        .height(model.headerHeight)
//                        .commands(smoothPathCmd)
//                        .backgroundColor(Color.GRAY)
//                        .fill(model.getBackgroundColor())
//                        .translate(x: -11)
//                }
////                .width(100.percent)
////                .height(100.percent)
            }
        }
        .backgroundColor(model.backgroundColor)
        .width(100.percent)
        .height(100.percent)
    }
}

@Observed
public class BezierCircleBottomModel {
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
    var circleRadius: Float64 = 60.0
    //真实半径
    var radius: Float64 = 0.0
    // 在 minAngle 基础上，额外需要绘制的角度
    var barExtraLength: Float64 = 0.0
    // 需要绘制到的角度
    var targetAngle: Float64 = 0.0
    // 圆弧递增或递减的标记  true表示递增
    var barGrowingFromFront: Bool = true
    // 逆时针顺时针标志 1表示顺时针
    var directionFlag: UInt32 = 1
    // svg路径
    @Publish
    var svgPath: String = ""
    // 绘制终点的X轴坐标
    var endX: Float64 = 0.0
    //绘制终点的Y轴坐标
    var endY: Float64 = 0.0
    //起始位置
    var startX: Float64 = 0.0
    var startY: Float64 = 0.0
    // 目标进度值
    var mTargetProgress: Float64 = 1.0
    // 进度值
    @Publish
    var mProgress: String = "0"
    // 起始角度
    var progress: Float64 = 0.0
    //轮圈颜色
    var rimColor: UInt32 = 0xffffff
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
    var lastTimeAnimated: Int64 = DateTime
        .now()
        .toUnixTimeStamp()
        .toNanoseconds()
    var intervalId: ?Timer = Option<Timer>.None

    //初始化
    func initData(): BezierCircleBottomModel {
        radius = circleRadius - barWidth
        startX = circleRadius
        startY = barWidth
        // 近似一个完整的回环(轮圈)
        let closureRadian = 359.99 * Float64.PI / 180.0
        // 近似闭合的坐标
        let closureX = circleRadius + (radius * sin(closureRadian))
        closureY = circleRadius - (radius * cos(closureRadian))
        rimSvgPath = "M${startX} ${startY} A ${radius} ${radius}, 0, 1, ${directionFlag}, ${closureX} ${closureY} Z"
        // 计算弧度
        if (isSpinning) {
            let radian = minAngle * Float64.PI / 180.0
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
        lastTimeAnimated = DateTime
            .now()
            .toUnixTimeStamp()
            .toNanoseconds()
        if (intervalId == Option<Timer>.None) {
            closeTimer()
        }
        return this
    }

    func setCircleRadius(circleRadius: Float64): BezierCircleBottomModel {
        this.circleRadius = circleRadius
        return this
    }

    func getCircleRadius(): Float64 {
        return circleRadius
    }

    func setBarColor(barColor: Color): BezierCircleBottomModel {
        this.barColor = barColor
        return this
    }

    func getBarColor(): Color {
        return barColor
    }

    func setRimColor(rimColor: UInt32): BezierCircleBottomModel {
        this.rimColor = rimColor
        return this
    }

    func getRimColor(): UInt32 {
        return rimColor
    }

    func setRimWidth(rimWidth: Float64): BezierCircleBottomModel {
        this.rimWidth = rimWidth
        return this
    }

    func getRimWidth(): Float64 {
        return rimWidth
    }

    func setBarWidth(barWidth: Float64): BezierCircleBottomModel {
        this.barWidth = barWidth
        return this
    }

    func getBarWidth(): Float64 {
        return barWidth
    }

    func setProgress(targetProgress: Float64): BezierCircleBottomModel {
        if (isSpinning) {
            progress = 0.0
            isSpinning = false
        }
        if (targetProgress > 1.0) {
            mTargetProgress = 1.0
        } else if (targetProgress < 0.0) {
            mTargetProgress = 0.0
        } else {
            mTargetProgress = mTargetProgress
        }
        return this
    }
    // 获取当前的进度值
    func getProgress(): String {
        return mProgress
    }

    func setSpinning(isSpinning: Bool): BezierCircleBottomModel {
        this.isSpinning = isSpinning
        return this
    }

    func setLinearProgress(linearProgress: Bool): BezierCircleBottomModel {
        this.linearProgress = linearProgress
        return this
    }

    func setSpinSpeed(spinSpeed: Float64): BezierCircleBottomModel {
        this.spinSpeed = spinSpeed
        return this
    }

    func getSpinSpeed(): Float64 {
        return spinSpeed
    }

    // Reset the count (in increment mode)
    func resetCount(): Unit {
        progress = 0.0
        mTargetProgress = 0.0
    }

    func stopSpinning(): Unit {
        isSpinning = false
        progress = 0.0
        mTargetProgress = 0.0
    }

    // Puts the view on spin mode
    func spin(): Unit {
        lastTimeAnimated = DateTime
            .now()
            .toUnixTimeStamp()
            .toNanoseconds()
        isSpinning = true
    }

    // 将进度设置为特定值，栏将立即设置为该值 @param progress 0 和 1 之间的进度
    func setInstantProgress(progress: Float64): Unit {
        var tempProgress: Float64 = progress
        if (isSpinning) {
            this.progress = 0.0
            isSpinning = false
        }
        if (tempProgress > 1.0) {
            tempProgress = tempProgress - 1.0
        } else if (progress < 0.0) {
            tempProgress = 0.0
        }
        if (tempProgress == mTargetProgress) {
            return
        }
        mTargetProgress = min(tempProgress * 360.0, 360.0)
        this.progress = mTargetProgress
        lastTimeAnimated = DateTime
            .now()
            .toUnixTimeStamp()
            .toNanoseconds()
    }

    func spinning(): Bool {
        return isSpinning
    }

    func closeTimer() {
        intervalId?.cancel()
    }
}
