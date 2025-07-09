/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2025. All rights reserved.
 */
package refreshlayout.base

import ohos.state_macro_manage.*

@Component
public class MaterialHeaderLayout {
    @Link // 主体控制器
    var model: BaseModel

    @State // 头部内部控制器
    var headerModel: MaterialHeaderModel = MaterialHeaderModel()
    @State // TODO：拖拽控制器，后续应该删除，拖拽和其他绘制放在一起
    var dragRefreshData: MaterialHeaderModel = MaterialHeaderModel().initDate()

    @State // 背景绘制命令
    var shadowCommands: String = ""
    @State // 下拉时箭头的绘制命令
    var arrowPathCmd: String = ""
    @State // 下拉时圆环的绘制命令
    var dragPathCmd: String = ""

    // 刷新条的颜色
    private var colorArray: Array<Color> = []
    // 刷新条上次使用的颜色索引
    private var colorLatestIndex: Int64 = 0
    // 刷新条上次使用的颜色绘制的角度
    private var colorLatestAngle: Float64 = 0.0
    // 刷新条是否要切换颜色
    private var colorChangeFlag: Bool = false

    // 下拉刷新时的箭头半径
    private var ArrowRadius: Float64 = 30.0
    // 下拉刷新时的箭头角度
    private var arrowAngle: Float64 = 45.0

    private var arrowAngleFlag: Float64 = 0.0

    // 屏幕宽度
    private var screenWidth: Int32 = getDefaultDisplaySync().width

    // 动画刷新速率，30ms刷新一次
    private var timerRefreshRate: Duration = 30 * Duration.millisecond
    // 记录结束动画持续时长
    private var endAnimationTime: Duration = 0 * Duration.millisecond
    // 是否可以刷新，已经在刷新中为false，可以刷新为true
    private var refreshCanStart: Bool = true

    private var multiple3: Float64 = 3.0

    private var headerRefreshTimer: ?Timer = Option<Timer>.None

    protected override func aboutToAppear() {
        multiple3 = pxTovpRes()
        colorArray = model.progressBackgroundColorArray
        model.setHeaderDrawStartFunc({
            => draw()
        })
        headerModel.setBarColor(Color.BLACK).setCircleRadius(45.0).initDate()
        dragRefreshData.setCircleRadius(45.0)
        if (model.initRefreshing) {
            model.headerDrawStartFunc()
            model.initRefreshing = false
        }
    }

    func shadowCommand(): Unit {
        if (model.headerHeight < model.initHeaderHeight || model.refreshState == REFRESHING) {
            let height: Float64 = model.headerHeight * multiple3
            launch {
                shadowCommands = "M0 0 L0 ${height} L ${screenWidth} ${height} L ${screenWidth} 0 Z"
            }
        }
        if (model.headerHeight >= model.initHeaderHeight && model.refreshState == TO_REFRESH) {
            let height: Float64 = model.initHeaderHeight * multiple3
            launch {
                shadowCommands = "M0 0 L0 ${height}C0 ${height} ${(screenWidth / 2)} ${(height + (model.headerHeight - model.initHeaderHeight) * 0.9 * multiple3)} ${screenWidth} ${height} L ${screenWidth} ${height} L ${screenWidth} 0 Z"
            }
        }
    }

    func draw(): Unit {
        // 触发主界面数据刷新，控制只触发一次
        if (model.refreshState == REFRESHING && refreshCanStart) {
            refreshCanStart = false
        }
        headerRefreshTimer = Timer.once(timerRefreshRate) {
            => if (model.refreshState == REFRESH_FINISH) { // 刷新完成后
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
                    onDraw() // 继续调用自己，保持刷新
                    shadowCommand()
                }
            } else if (model.refreshState == TO_REFRESH) {
                var increase_distanceToAngle: Float64 = 360.0 * model.headerHeight / 150.0
                let reduce_distanceToAngle: Float64 = 135.0 * model.headerHeight / 150.0
                if (increase_distanceToAngle > (reduce_distanceToAngle + 300.0)) {
                    increase_distanceToAngle = reduce_distanceToAngle + 300.0
                }
                var arrowTopRadian: Float64 = 0.0
                var arrowBottomRadian: Float64 = 0.0
                if ((increase_distanceToAngle - reduce_distanceToAngle) < 180.0) {
                    arrowAngleFlag = 0.0
                } else {
                    arrowTopRadian = (increase_distanceToAngle - arrowAngle - 10.0) * Float64.GetPI() / 180.0 //减10是基于效果
                    arrowBottomRadian = (increase_distanceToAngle - arrowAngle * 3.0 - 10.0) * Float64.GetPI() / 180.0
                    arrowAngleFlag = 1.0
                }
                let increaseRadian = increase_distanceToAngle * Float64.GetPI() / 180.0
                let reduceRadian = reduce_distanceToAngle * Float64.GetPI() / 180.0
                dragRefreshData.drawRadius = dragRefreshData.circleRadius - dragRefreshData.barWidth
                dragRefreshData.startX = 60.0 + (dragRefreshData.drawRadius * cos(increaseRadian))
                dragRefreshData.startY = 60.0 + (dragRefreshData.drawRadius * sin(increaseRadian))
                dragRefreshData.endX = 60.0 + (dragRefreshData.drawRadius * cos(reduceRadian))
                dragRefreshData.endY = 60.0 + (dragRefreshData.drawRadius * sin(reduceRadian))
                let arrowTopPointEndX = dragRefreshData.startX + (ArrowRadius * cos(arrowTopRadian))
                let arrowTopPointEndY = dragRefreshData.startY + (ArrowRadius * sin(arrowTopRadian))
                let arrowBottomPointEndX = dragRefreshData.startX + (ArrowRadius * cos(arrowBottomRadian))
                let arrowBottomPointEndY = dragRefreshData.startY + (ArrowRadius * sin(arrowBottomRadian))
                launch {
                    if (arrowAngleFlag == 0.0) {
                        dragPathCmd = "M${dragRefreshData.endX} ${dragRefreshData.endY} A ${dragRefreshData.drawRadius} ${dragRefreshData.drawRadius}, 0, ${arrowAngleFlag}, ${dragRefreshData.directionFlag}, ${dragRefreshData.startX} ${dragRefreshData.startY}"
                    } else {
                        dragPathCmd = "M ${dragRefreshData.endX} ${dragRefreshData.endY} A ${dragRefreshData.drawRadius} ${dragRefreshData.drawRadius}, 0, ${arrowAngleFlag}, ${dragRefreshData.directionFlag}, ${dragRefreshData.startX} ${dragRefreshData.startY}"
                        arrowPathCmd = "M${arrowTopPointEndX} ${arrowTopPointEndY}L ${dragRefreshData.startX} ${dragRefreshData.startY} L ${arrowBottomPointEndX} ${arrowBottomPointEndY}"
                    }
                }

                // 刷新数据
                onDraw()
                shadowCommand()
            } else { // 刷新中，调用自己
                onDraw()
                shadowCommand()
            }
        }
    }

    func onDraw(): Unit {
        // 动态绘制
        if (headerModel.isSpinning) {
            //刷新条的颜色控制
            if (headerModel.barExtraLength <= colorLatestAngle) {
                colorLatestAngle = headerModel.barExtraLength
                colorChangeFlag = true
            } else {
                colorLatestAngle = headerModel.barExtraLength
                if (colorChangeFlag) {
                    headerModel.setBarColor(colorArray[colorLatestIndex % colorArray.size])
                    colorLatestIndex += 1
                    colorChangeFlag = false
                }
            }
            if ((Float64(headerModel.barExtraLength) + headerModel.minAngle) < 180.0) {
                headerModel.angleFlag = 0
            } else {
                headerModel.angleFlag = 1
            }
            // 增量时间
            let deltaTime = DateTime.now().toUnixTimeStamp().toNanoseconds() - headerModel.lastTimeAnimated
            let deltaNormalized = Float64(deltaTime) * headerModel.spinSpeed / 1000000000.0
            headerModel.mInitprogress += deltaNormalized
            if (headerModel.mInitprogress > 360.0) {
                headerModel.mInitprogress -= 360.0
            }
            let radian = headerModel.mInitprogress * Float64.GetPI() / 180.0
            headerModel.startX = headerModel.circleRadius + (headerModel.drawRadius * sin(radian))
            headerModel.startY = headerModel.circleRadius - (headerModel.drawRadius * cos(radian))
            // 计算需要额外绘制的角度
            updateBarLength(deltaTime)
            headerModel.lastTimeAnimated = DateTime.now().toUnixTimeStamp().toNanoseconds()
            // 计算坐标
            calculation()
            headerModel.targetAngle = headerModel.mInitprogress + Float64(headerModel.barExtraLength) + headerModel
                .minAngle
            if (headerModel.targetAngle > 360.0) {
                headerModel.targetAngle = headerModel.targetAngle - 360.0
            }
            headerModel.mProgress = "Progress:"
            launch {
                headerModel.svgPath = "M${headerModel.startX} ${headerModel.startY} A ${headerModel.drawRadius} ${headerModel.drawRadius} , 0, ${headerModel.angleFlag}, ${headerModel.directionFlag}, ${headerModel.endX} ${headerModel.endY}"
            }
            draw()
        }
    }

    func calculation(): Unit {
        // 计算弧度
        let radian = headerModel.targetAngle * Float64.GetPI() / 180.0
        headerModel.endX = headerModel.circleRadius + (headerModel.drawRadius * sin(radian))
        headerModel.endY = headerModel.circleRadius - (headerModel.drawRadius * cos(radian))
        // 控制起点终点无限接近时正常画圆
        if ((headerModel.circleRadius - 1.0) < headerModel.endX && headerModel.endX < headerModel.circleRadius &&
            (headerModel.circleRadius - headerModel.endX) < 0.01) {
            headerModel.endX = headerModel.circleRadius - 0.01
        }
    }

    func updateBarLength(deltaTimeInMilliSeconds: Int64): Unit {
        // 到达最大小最小角的保持时间
        if (headerModel.pausedTimeWithoutGrowing >= headerModel.pauseGrowingTime) {
            headerModel.timeStartGrowing += deltaTimeInMilliSeconds
            // 计算递增递减
            if (headerModel.timeStartGrowing > headerModel.barSpinCycleTime) {
                headerModel.timeStartGrowing -= headerModel.barSpinCycleTime
                headerModel.pausedTimeWithoutGrowing = 0
                // 递增递减切换
                headerModel.barGrowingFromFront = !headerModel.barGrowingFromFront
            }
            let distance = cos(Float64(headerModel.timeStartGrowing / headerModel.barSpinCycleTime + 1) * Float64.GetPI()) /
                2.0 + 0.5
            // 目标角度
            let destLength = (headerModel.maxAngle - headerModel.minAngle)
            if (headerModel.barGrowingFromFront) {
                // 递增
                headerModel.barExtraLength = distance * destLength
            } else {
                //递减
                let newLength = destLength * (1.0 - distance)
                headerModel.mInitprogress += (headerModel.barExtraLength - newLength)
                headerModel.barExtraLength = newLength
            }
        } else {
            headerModel.pausedTimeWithoutGrowing += deltaTimeInMilliSeconds
        }
    }

    func getTopMarginValue(): Int64 {
        return if (model.headerHeight < model.initHeaderHeight) {
            Int64(model.headerHeight - model.initHeaderHeight)
        } else {
            if ((model.headerHeight - model.initHeaderHeight) < 48.0) {
                Int64(model.headerHeight - model.initHeaderHeight)
            } else {
                48
            }
        }
    }

    func build() {
        Flex() {
            if (model.refreshState == REFRESHING) { //松开过后的刷新样式
                Stack(Alignment.Start) {
                    Path().commands(shadowCommands).fill(model.getBackgroundShadowColor())
                    Path() //外圆的轨道
                        .strokeWidth(3.0)
                        .stroke(model.getBackgroundColor())
                        .commands("M0 80 A 80 80, 0, 1, 1, 0 79.99")
                        .width(100.percent)
                        .height(100.percent)
                        .fill(Color.WHITE)
                        .margin(left: Int64(screenWidth / 6) + 8, top: Int64((model.headerHeight / 2.0 - 70.0) * 3.0 +
                            45.0))
                    Path() //内圆的轨道
                        .strokeWidth(5.0)
                        .fillOpacity(0.0)
                        .stroke(headerModel.barColor)
                        .commands(headerModel.svgPath)
                        .width(100.percent)
                        .height(100.percent)
                        .zIndex(2)
                        .margin(left: Int64(screenWidth / 6 - 35) + 5,
                            top: Int64((model.headerHeight / 2.0 - 72.0) * 3.0 + 70.0))
                        .opacity(1)
                }
            } else if (model.refreshState == TO_REFRESH) {
                if (model.headerHeight > (model.initHeaderHeight * 3.0 / 4.0)) {
                    Stack(Alignment.Start) {
                        Path().commands(shadowCommands).fill(model.getBackgroundColor())
                        Path() //外圆的轨道
                            .strokeWidth(3.0)
                            .stroke(4)
                            .commands("M0 70 A 80 80, 0, 1, 1, 0 69.99")
                            .width(15.0 * multiple3)
                            .height(15.0 * multiple3)
                            .margin(left: Int64(screenWidth / 6) + 8, top: getTopMarginValue() - 2)
                            .fill(Color.WHITE)
                        Path() //内圆的轨道
                            .strokeWidth(headerModel.barWidth)
                            .fillOpacity(0.0)
                            .stroke(Color.BLUE)
                            .commands(dragPathCmd)
                            .width(15.0 * multiple3)
                            .height(15.0 * multiple3)
                            .zIndex(2)
                            .margin(top: getTopMarginValue() - 18, left: 185)
                            .opacity(1)
                        if (arrowAngleFlag == 1.0) {
                            Path() //箭头轨道
                                .strokeWidth(3.0)
                                .fillOpacity(0.0)
                                .stroke(Color.BLUE)
                                .commands(arrowPathCmd)
                                .width(15.0 * multiple3)
                                .height(15.0 * multiple3)
                                .zIndex(2)
                                .margin(top: getTopMarginValue(), left: 185)
                                .opacity(1)
                        }
                    }
                }
            }
        }.backgroundColor(Color.WHITE).width(100.percent).height(100.percent)
    }
}

@Observed
public class MaterialHeaderModel {
    @Publish // 画笔宽度
    var barWidth: Float64 = 5.0
    @Publish // 轮圈宽度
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
    var drawRadius: Float64 = 0.0

    // 在 minAngle 基础上，额外需要绘制的角度
    var barExtraLength: Float64 = 0.0
    // 需要绘制到的角度
    var targetAngle: Float64 = 0.0

    // 圆弧递增或递减的标记  true表示递增
    var barGrowingFromFront: Bool = true
    // 逆时针顺时针标志 1表示顺时针
    var directionFlag: UInt32 = 1

    @Publish // svg路径
    var svgPath: String = ""
    // 绘制起始位置
    var startX: Float64 = 0.0
    var startY: Float64 = 0.0
    // 绘制终点位置
    var endX: Float64 = 0.0
    var endY: Float64 = 0.0

    // 目标进度值
    var mTargetProgress: Float64 = 1.0
    @Publish // 进度值显示文字
    var mProgress: String = "0"

    // 起始角度
    var mInitprogress: Float64 = 0.0
    // 轮圈颜色
    var rimColor: UInt32 = 0xffffff
    // 近似闭合的坐标
    var closureY: Float64 = 0.0

    //轮圈的svg路径
    var rimSvgPath: String = ""
    // 是否是动态进度轮
    var isSpinning: Bool = true
    // 是否是线性进度轮
    var linearProgress: Bool = false

    // TODO: 计算时间应该在循环绘制里面，不该在控制器里面设置
    // 或者 barMaxLength 时，都会在 pauseGrowingTime 这个时间后才会继续变化，最大向最小变化，最小向最大变化，可以理解为 delayTime
    var pauseGrowingTime: Int64 = 200
    // 圆弧 递增/递减 已经经历时间
    var timeStartGrowing: Int64 = 0
    //圆弧 从最小到最大/从最大到最小 的总时间
    var barSpinCycleTime: Int64 = 460
    // 圆弧在 最大/最小 角度保持的时间
    var pausedTimeWithoutGrowing: Int64 = 0
    // 上一次绘制的时间
    var lastTimeAnimated: Int64 = 0

    // 每1ms的旋转角度，例：230 每1s旋转 230 度    (270-16)/0.46 = 230
    var spinSpeed: Float64 = 230.0

    //初始化
    func initDate(): MaterialHeaderModel {
        drawRadius = circleRadius - barWidth
        startX = 0.0 // circleRadius
        startY = barWidth
        // 近似一个完整的回环(轮圈)
        let closureRadian = 359.99 * Float64.GetPI() / 180.0
        // 近似闭合的坐标
        let closureX = circleRadius + (drawRadius * sin(closureRadian))
        closureY = circleRadius - (drawRadius * cos(closureRadian))
        rimSvgPath = "M${startX} ${startY} A ${drawRadius} ${drawRadius}, 0, 1, ${directionFlag}, ${closureX} ${closureY} Z"
        // 计算弧度
        if (isSpinning) {
            let radian = minAngle * Float64.GetPI() / 180.0
            endX = circleRadius + (drawRadius * sin(radian))
            endY = circleRadius - (drawRadius * cos(radian))
            svgPath = "M${startX} ${startY} A ${drawRadius} ${drawRadius}, 0, ${angleFlag}, ${directionFlag}, ${endX} ${endY}"
        } else {
            if (mTargetProgress == 1.0) {
                maxAngle = 359.99
            } else {
                maxAngle = mTargetProgress * 360.0
            }
        }
        lastTimeAnimated = DateTime.now().toUnixTimeStamp().toNanoseconds()
        return this
    }

    func setCircleRadius(circleRadius: Float64): MaterialHeaderModel {
        this.circleRadius = circleRadius
        return this
    }

    func getCircleRadius(): Float64 {
        return circleRadius
    }

    func setBarColor(barColor: Color): MaterialHeaderModel {
        this.barColor = barColor
        return this
    }

    func getBarColor(): Color {
        return barColor
    }

    func setRimColor(rimColor: UInt32): MaterialHeaderModel {
        this.rimColor = rimColor
        return this
    }

    func getRimColor(): UInt32 {
        return rimColor
    }

    func setRimWidth(rimWidth: Float64): MaterialHeaderModel {
        this.rimWidth = rimWidth
        return this
    }

    func getRimWidth(): Float64 {
        return rimWidth
    }

    func setBarWidth(barWidth: Float64): MaterialHeaderModel {
        this.barWidth = barWidth
        return this
    }

    func getBarWidth(): Float64 {
        return barWidth
    }

    func setSpinSpeed(spinSpeed: Float64): MaterialHeaderModel {
        this.spinSpeed = spinSpeed
        return this
    }

    func getSpinSpeed(): Float64 {
        return spinSpeed
    }
}
