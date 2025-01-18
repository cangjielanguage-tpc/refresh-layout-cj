/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights reserved.
 */
package refreshlayout.beziercircle

import ohos.state_macro_manage.*

@Component
public class BezierCircle {
    @Link
    var model: SmartRefreshSecondModel // model数据

    @State
    var bezierCircleModel: BezierCircleModel = BezierCircleModel() // 底部model数据

    @State
    var smoothPathCmd: String = "" // path路径

    var bounceCount: Int64 = 0

    var bounceMaxOffset: Int64 = 100

    var multiple3: Float64 = 3.0 // 获取当前手机的px/vp的比值

    var screenWidth: Int32 = getDefaultDisplaySync().width // 屏幕宽度

    var headerRefreshId: ?Timer = Option<Timer>.None // 定时器对象

    protected override func aboutToAppear(): Unit {
        multiple3 = pxTovpRes()
        bezierCircleModel
            .setBarColor(Color.WHITE)
            .setCircleRadius(110.0)
            .initData()
        model.setRefreshHeaderCallback({
            => draw()
        })
    }

    func draw(): Unit {
        headerRefreshId = Timer.repeat(
            0 * Duration.millisecond,
            50 * Duration.millisecond,
            {
                => spawn (Main) {
                    let initTopHeight = if (model.headerHeight < model.initHeaderHeight) {
                        model.headerHeight * multiple3
                    } else {
                        model.initHeaderHeight * multiple3
                    }
                    if (model.refreshState == RefreshStateEnum.TO_REFRESH) {
//                        bounceCount = 0
//                        let bottomCircleStartY = model.headerHeight * multiple3
//                        smoothPathCmd = "M0 0 L0 ${initTopHeight} S${screenWidth / 2} ${bottomCircleStartY} ${screenWidth} ${initTopHeight} L${screenWidth} 0 Z"
                    } else if (model.refreshState == RefreshStateEnum.REFRESHING) {
//                        var bottomCircleStartY: Float64 = 0.0
//                        if (bounceCount < 20) {
//                            // 1000/30 约等于66
//                            bounceCount += 1
//                            if (bounceMaxOffset <= 0) {
//                                bounceMaxOffset = 100 - bounceCount * 5 // 第二次在50位置开始
//                            }
//                            bottomCircleStartY = (model.initHeaderHeight - Float64(bounceMaxOffset)) * multiple3
//                            bounceMaxOffset -= 10
//                        } else {
//                            bottomCircleStartY = model.initHeaderHeight * multiple3
//                        }
//                        smoothPathCmd = "M0 0 L0 ${initTopHeight} S${screenWidth / 2} ${bottomCircleStartY} ${screenWidth} ${initTopHeight} L${screenWidth} 0 Z"
                    } else {
                        headerRefreshId?.cancel()
                        headerRefreshId = Option<Timer>.None
                    }
//                    onDraw()
                }
            },
            style: CatchupStyle.Burst
        )
    }

    func onDraw(): Unit {
        // 动态绘制
        if (bezierCircleModel.isSpinning) {
            if ((bezierCircleModel.barExtraLength + bezierCircleModel.minAngle) < 180.0) {
                bezierCircleModel.angleFlag = 0
            } else {
                bezierCircleModel.angleFlag = 1
            }
            // 增量时间
            let deltaTime = DateTime
                .now()
                .toUnixTimeStamp()
                .toNanoseconds() - bezierCircleModel.lastTimeAnimated
            let deltaNormalized = Float64(deltaTime) * bezierCircleModel.spinSpeed / 1000000000.0
            bezierCircleModel.mInitprogress += deltaNormalized
            if (bezierCircleModel.mInitprogress > 360.0) {
                bezierCircleModel.mInitprogress -= 360.0
            }
            let radian = bezierCircleModel.mInitprogress * Float64.PI / 180.0
            bezierCircleModel.startX = bezierCircleModel.circleRadius + (bezierCircleModel.radius * sin(radian))
            bezierCircleModel.startY = bezierCircleModel.circleRadius - (bezierCircleModel.radius * cos(radian))
            // 计算需要额外绘制的角度
            updateBarLength(deltaTime)
            bezierCircleModel.lastTimeAnimated = DateTime
                .now()
                .toUnixTimeStamp()
                .toNanoseconds()
            // 计算坐标
            calculation()
            bezierCircleModel.targetAngle = bezierCircleModel.mInitprogress + bezierCircleModel.barExtraLength + bezierCircleModel
                .minAngle
            if (bezierCircleModel.targetAngle > 360.0) {
                bezierCircleModel.targetAngle -= 360.0
            }
            bezierCircleModel.svgPath = "M${bezierCircleModel.startX} ${bezierCircleModel.startY} A ${bezierCircleModel.radius} ${bezierCircleModel.radius}, 0, ${bezierCircleModel.angleFlag}, ${bezierCircleModel.directionFlag}, ${bezierCircleModel.endX} ${bezierCircleModel.endY}"
            //            Hilog.info(0x0000, "BezierCircle 2", "bezierCircleModel.svgPath:${bezierCircleModel.svgPath}")
            bezierCircleModel.mProgress = "Progress:"
        }
    }

    func updateBarLength(deltaTimeInMilliSeconds: Int64): Unit {
        // 到达最大小最小角的保持时间
        if (bezierCircleModel.pausedTimeWithoutGrowing >= bezierCircleModel.pauseGrowingTime) {
            bezierCircleModel.timeStartGrowing += deltaTimeInMilliSeconds
            // 计算递增递减
            if (bezierCircleModel.timeStartGrowing > bezierCircleModel.barSpinCycleTime) {
                bezierCircleModel.timeStartGrowing -= bezierCircleModel.barSpinCycleTime
                bezierCircleModel.pausedTimeWithoutGrowing = 0
                // 递增递减切换
                bezierCircleModel.barGrowingFromFront = !bezierCircleModel.barGrowingFromFront
            }
            let distance = cos(
                Float64(bezierCircleModel.timeStartGrowing / bezierCircleModel.barSpinCycleTime + 1) * Float64.PI) / 2.0 +
                0.5
            // 目标角度
            let destLength = (bezierCircleModel.maxAngle - bezierCircleModel.minAngle)
            if (bezierCircleModel.barGrowingFromFront) {
                // 递增
                bezierCircleModel.barExtraLength = distance * destLength
            } else {
                //递减
                let newLength = destLength * (1.0 - distance)
                bezierCircleModel.mInitprogress += (bezierCircleModel.barExtraLength - newLength)
                bezierCircleModel.barExtraLength = newLength
            }
        } else {
            bezierCircleModel.pausedTimeWithoutGrowing += deltaTimeInMilliSeconds
        }
    }

    func calculation(): Unit {
        // 计算弧度
        let radian = bezierCircleModel.targetAngle * Float64.PI / 180.0
        bezierCircleModel.endX = bezierCircleModel.circleRadius + (bezierCircleModel.radius * sin(radian))
        bezierCircleModel.endY = bezierCircleModel.circleRadius - (bezierCircleModel.radius * cos(radian))
        // 控制起点终点无限接近时正常画圆
        if ((bezierCircleModel.circleRadius - 1.0) < bezierCircleModel.endX && bezierCircleModel.endX < bezierCircleModel
            .circleRadius && (bezierCircleModel.circleRadius - bezierCircleModel.endX) < 0.01) {
            bezierCircleModel.endX = bezierCircleModel.circleRadius - 0.01
        }
    }

    func build() {
        Flex() {
            if (model.refreshState == RefreshStateEnum.REFRESHING) {
                Text("2222222222222")
                    .width(100.percent)
                    .height(100.percent)
                    .textAlign(TextAlign.Center)
//                Stack(Alignment.Center) {
//                    Path()
//                        .width(100.percent)
//                        .height(model.headerHeight)
//                        .commands(smoothPathCmd)
//                        .backgroundColor(Color.WHITE)
//                        .fill(model.getBackgroundColor())
//                    Path()
//                        .strokeWidth(3.0)
//                        .stroke(Color.WHITE)
//                        .commands("M0 60 A 60 60, 1, 1, 1, 0 59.9")
//                        .width(100.percent)
//                        .height(100.percent)
//                        .margin(left: Float64(screenWidth) / 3.1, top: model.headerHeight / 2.0 + 25.0)
//                        .fill(Color.WHITE)
//                        .translate(x: 6, y: 3)
//                    Path()
//                        .strokeWidth(8.0)
//                        .fillOpacity(0)
//                        .stroke(bezierCircleModel.barColor)
//                        .commands(bezierCircleModel.svgPath)
//                        .width(100.percent)
//                        .height(100.percent)
//                        .zIndex(2)
//                        .margin(left: Float64(screenWidth / 4), top: model.headerHeight / 2.0)
//                        .opacity(1)
//                }
//                .width(100.percent)
//                .height(100.percent)
            } else if (model.refreshState == RefreshStateEnum.TO_REFRESH) { //拖住过程中的样式
                Text("11111111111")
                    .width(100.percent)
                    .height(100.percent)
                    .textAlign(TextAlign.Center)
//                Stack(Alignment.Center) {
//                    Path()
//                        .width(100.percent)
//                        .height(model.headerHeight)
//                        .commands(smoothPathCmd)
//                        .backgroundColor(Color.WHITE)
//                        .fill(model.getBackgroundColor())
//                }
            }
        }
        .backgroundColor(model.backgroundColor)
        .width(100.percent)
        .height(100.percent)
    }
}

@Observed
public class BezierCircleModel {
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
    var circleRadius: Float64 = 550.0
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
    var mInitprogress: Float64 = 0.0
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
    var lastTimeAnimated: Int64 = 0

    //初始化
    func initData(): BezierCircleModel {
        radius = circleRadius - barWidth
        startX = 0.0 //circleRadius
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
        return this
    }

    func setCircleRadius(circleRadius: Float64): BezierCircleModel {
        this.circleRadius = circleRadius
        return this
    }

    func getCircleRadius(): Float64 {
        return circleRadius
    }

    func setBarColor(barColor: Color): BezierCircleModel {
        this.barColor = barColor
        return this
    }

    func getBarColor(): Color {
        return barColor
    }

    func setRimColor(rimColor: UInt32): BezierCircleModel {
        this.rimColor = rimColor
        return this
    }

    func getRimColor(): UInt32 {
        return rimColor
    }

    func setRimWidth(rimWidth: Float64): BezierCircleModel {
        this.rimWidth = rimWidth
        return this
    }

    func getRimWidth(): Float64 {
        return rimWidth
    }

    func setBarWidth(barWidth: Float64): BezierCircleModel {
        this.barWidth = barWidth
        return this
    }

    func getBarWidth(): Float64 {
        return barWidth
    }

    func setProgress(targetProgress: Float64): BezierCircleModel {
        if (isSpinning) {
            mInitprogress = 0.0
            isSpinning = false
        }
        if (targetProgress > 1.0) {
            mTargetProgress = 1.0
        } else if (targetProgress < 0.0) {
            mTargetProgress = 0.0
        }
        return this
    }
    // 获取当前的进度值
    func getProgress(): String {
        return mProgress
    }

    func setSpinning(isSpinning: Bool): BezierCircleModel {
        this.isSpinning = isSpinning
        return this
    }

    func setLinearProgress(linearProgress: Bool): BezierCircleModel {
        this.linearProgress = linearProgress
        return this
    }

    func setSpinSpeed(spinSpeed: Float64): BezierCircleModel {
        this.spinSpeed = spinSpeed
        return this
    }

    func getSpinSpeed(): Float64 {
        return spinSpeed
    }

    // Reset the count (in increment mode)
    func resetCount(): Unit {
        mInitprogress = 0.0
        mTargetProgress = 0.0
    }

    func stopSpinning(): Unit {
        isSpinning = false
        mInitprogress = 0.0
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
    func setInstantProgress(initProgress: Float64): Unit {
        if (isSpinning) {
            mInitprogress = 0.0
            isSpinning = false
        }
        var progress = initProgress
        if (initProgress > 1.0) {
            progress = initProgress - 1.0
        } else if (initProgress < 0.0) {
            progress = 0.0
        }
        if (progress == mTargetProgress) {
            return
        }
        mTargetProgress = min(progress * 360.0, 360.0)
        mInitprogress = mTargetProgress
        lastTimeAnimated = DateTime
            .now()
            .toUnixTimeStamp()
            .toNanoseconds()
    }

    func spinning(): Bool {
        return isSpinning
    }
}

/**
 * 获取当前手机的px/vp的比值
 */
func pxTovpRes(): Float64 {
    var pxTovp: Float64 = 0.0
    let optValue: Float64 = 55.0
    let res = px2vp(optValue.px).getOrThrow().value
    pxTovp = optValue / res
    return pxTovp
}
