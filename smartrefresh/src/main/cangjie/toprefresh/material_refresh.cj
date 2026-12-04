package smartrefresh.toprefresh

import ohos.state_macro_manage.*
import std.math.*
import std.sync.*
import std.time.*
import ohos.hilog.*
import ohos.prompt_action.*
import ohos.concurrency.launch

@Component
public class Material {
    @Link
    var model: SmartRefreshModel
    @State
    var refreshData: MaterialSimpleModel = MaterialSimpleModel().initDate()
    @State
    var refreshState: Bool = false
    //拖拽变量
    private var dragRefreshData: MaterialSimpleModel = MaterialSimpleModel().initDate()
    private var dragPathCmd: String = ''

    // 刷新条的颜色
    private var refreshColor: Array<Color> = []
    private var latestIndex: Int64 = 0
    private var latestAngle: Float64 = 0.0
    private var flag: Bool = false
    //下拉刷新时的箭头
    private var ArrowRadius: Float64 = 30.0
    private var arrowAngle: Float64 = 45.0
    private var arrowPathCmd: String = ''
    private var arrowAngleFlag: Float64 = 0.0
    @State
    var shadowCommands: String = ''
    private var screenWidth: Int32 = getDefaultDisplaySync().width
    private var multiple3: Float64 = 3.0

    // 动画刷新速率，30ms刷新一次
    var timerRefreshRate: Duration = 30 * Duration.millisecond
    // 记录结束动画持续时长
    var endAnimationTime: Duration = 0 * Duration.millisecond
    // 是否可以刷新，已经在刷新中为false，可以刷新为true
    var refreshCanStart: Bool = true
    // 组件销毁后置为true，用于拦截已排队的launch任务，避免销毁后重新注册定时器
    private var isDisposed: Bool = false

    protected override func aboutToAppear() {
        model.headerHeight = model.initHeaderHeight
        refreshColor = model.progressBackgroundColorSchemeResource
        model.setRefreshHeaderCallback({
            => draw()
        })
        refreshData.setBarColor(Color.BLACK).setCircleRadius(45.0)
        dragRefreshData.setCircleRadius(45.0)
        if (model.initRefreshing) {
            model.refreshHeaderCallback()
            model.initRefreshing = false
        }
    }

    protected override func aboutToDisappear(): Unit {
        isDisposed = true
    }

    func shadowCommand(): Unit {
        if (model.headerHeight < model.initHeaderHeight || model.refreshState == 2) {
            let height: Float64 = model.headerHeight * multiple3
            shadowCommands = "M0 0 L0 ${height} L ${screenWidth} ${height} L ${screenWidth} 0 Z"
        }
        if (model.headerHeight >= model.initHeaderHeight && model.refreshState == 1) {
            let height: Float64 = model.initHeaderHeight * multiple3
            shadowCommands = "M0 0 L0 ${height}C0 ${height} ${(screenWidth / 2)} ${(height + (model.headerHeight - model.initHeaderHeight) * 0.9 * multiple3)} ${screenWidth} ${height} L ${screenWidth} ${height} L ${screenWidth} 0 Z"
        }
    }

    func draw(): Unit {
        refreshingPath()
    }

    func refreshingPath(): Unit {
        // 触发主界面数据刷新，控制只触发一次
        if (model.refreshState == 2 && refreshCanStart) {
            refreshCanStart = false
            model.refreshHeaderStart()
        }
        model.headerRefreshId = Timer.once(timerRefreshRate) {
            =>
                launch {
                    if (isDisposed) {
                        return
                    }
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
                            shadowCommand()
                        }
                    } else if (model.refreshState == 1) {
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
                            arrowTopRadian = (increase_distanceToAngle - arrowAngle - 10.0) * Float64.getPI() / 180.0 //减10是基于效果
                            arrowBottomRadian = (increase_distanceToAngle - arrowAngle * 3.0 - 10.0) * Float64.getPI() / 180.0
                            arrowAngleFlag = 1.0
                        }
                        let increaseRadian = increase_distanceToAngle * Float64.getPI() / 180.0
                        let reduceRadian = reduce_distanceToAngle * Float64.getPI() / 180.0
                        dragRefreshData.radius = dragRefreshData.circleRadius - dragRefreshData.barWidth
                        dragRefreshData.startX = 60.0 + (dragRefreshData.radius * cos(increaseRadian))
                        dragRefreshData.startY = 60.0 + (dragRefreshData.radius * sin(increaseRadian))
                        dragRefreshData.endX = 60.0 + (dragRefreshData.radius * cos(reduceRadian))
                        dragRefreshData.endY = 60.0 + (dragRefreshData.radius * sin(reduceRadian))
                        let arrowTopPointEndX = dragRefreshData.startX + (ArrowRadius * cos(arrowTopRadian))
                        let arrowTopPointEndY = dragRefreshData.startY + (ArrowRadius * sin(arrowTopRadian))
                        let arrowBottomPointEndX = dragRefreshData.startX + (ArrowRadius * cos(arrowBottomRadian))
                        let arrowBottomPointEndY = dragRefreshData.startY + (ArrowRadius * sin(arrowBottomRadian))
                        if (arrowAngleFlag == 0.0) {
                            dragPathCmd = "M${dragRefreshData.endX} ${dragRefreshData.endY} A ${dragRefreshData.radius} ${dragRefreshData.radius}, 0, ${arrowAngleFlag}, ${dragRefreshData.directionFlag}, ${dragRefreshData.startX} ${dragRefreshData.startY}"
                        } else {
                            dragPathCmd = "M ${dragRefreshData.endX} ${dragRefreshData.endY} A ${dragRefreshData.radius} ${dragRefreshData.radius}, 0, ${arrowAngleFlag}, ${dragRefreshData.directionFlag}, ${dragRefreshData.startX} ${dragRefreshData.startY}"
                            arrowPathCmd = "M${arrowTopPointEndX} ${arrowTopPointEndY}L ${dragRefreshData.startX} ${dragRefreshData.startY} L ${arrowBottomPointEndX} ${arrowBottomPointEndY}"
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
    }

    func onDraw(): Unit {
        Hilog.info(0x0000, "meterialpage", "onDraw：${refreshData.isSpinning}")
        // 动态绘制
        if (refreshData.isSpinning) {
            //刷新条的颜色控制
            if (refreshData.barExtraLength <= latestAngle) {
                latestAngle = refreshData.barExtraLength
                flag = true
            } else {
                latestAngle = refreshData.barExtraLength
                if (flag) {
                    refreshData.setBarColor(refreshColor[latestIndex % refreshColor.size])
                    latestIndex += 1
                    flag = false
                }
            }
            if ((Float64(refreshData.barExtraLength) + refreshData.minAngle) < 180.0) {
                refreshData.angleFlag = 0
            } else {
                refreshData.angleFlag = 1
            }
            // 增量时间
            let deltaTime = DateTime.now().toUnixTimeStamp().toNanoseconds() - refreshData.lastTimeAnimated
            let deltaNormalized = Float64(deltaTime) * refreshData.spinSpeed / 1000000000.0
            refreshData.mInitprogress += deltaNormalized
            if (refreshData.mInitprogress > 360.0) {
                refreshData.mInitprogress -= 360.0
            }
            let radian = refreshData.mInitprogress * Float64.getPI() / 180.0
            refreshData.startX = refreshData.circleRadius + (refreshData.radius * sin(radian))
            refreshData.startY = refreshData.circleRadius - (refreshData.radius * cos(radian))
            // 计算需要额外绘制的角度
            updateBarLength(deltaTime)
            refreshData.lastTimeAnimated = DateTime.now().toUnixTimeStamp().toNanoseconds()
            // 计算坐标
            calculation()
            refreshData.targetAngle = refreshData.mInitprogress + Float64(refreshData.barExtraLength) + refreshData.
                minAngle
            if (refreshData.targetAngle > 360.0) {
                refreshData.targetAngle = refreshData.targetAngle - 360.0
            }
            refreshData.mProgress = "Progress:"
            refreshData.svgPath = "M${refreshData.startX} ${refreshData.startY} A ${refreshData.radius} ${refreshData.radius} , 0, ${refreshData.angleFlag}, ${refreshData.directionFlag}, ${refreshData.endX} ${refreshData.endY}"
            refreshingPath()
        }
    }

    func calculation(): Unit {
        // 计算弧度
        let radian = refreshData.targetAngle * Float64.getPI() / 180.0
        refreshData.endX = refreshData.circleRadius + (refreshData.radius * sin(radian))
        refreshData.endY = refreshData.circleRadius - (refreshData.radius * cos(radian))
        // 控制起点终点无限接近时正常画圆
        if ((refreshData.circleRadius - 1.0) < refreshData.endX && refreshData.endX < refreshData.circleRadius &&
            (refreshData.circleRadius - refreshData.endX) < 0.01) {
            refreshData.endX = refreshData.circleRadius - 0.01
        }
    }

    func updateBarLength(deltaTimeInMilliSeconds: Int64): Unit {
        // 到达最大小最小角的保持时间
        if (refreshData.pausedTimeWithoutGrowing >= refreshData.pauseGrowingTime) {
            refreshData.timeStartGrowing += deltaTimeInMilliSeconds
            // 计算递增递减
            if (refreshData.timeStartGrowing > refreshData.barSpinCycleTime) {
                refreshData.timeStartGrowing -= refreshData.barSpinCycleTime
                refreshData.pausedTimeWithoutGrowing = 0
                // 递增递减切换
                refreshData.barGrowingFromFront = !refreshData.barGrowingFromFront
            }
            let distance = cos(Float64(refreshData.timeStartGrowing / refreshData.barSpinCycleTime + 1) * Float64.getPI()) /
                2.0 + 0.5
            // 目标角度
            let destLength = (refreshData.maxAngle - refreshData.minAngle)
            if (refreshData.barGrowingFromFront) {
                // 递增
                refreshData.barExtraLength = distance * destLength
            } else {
                //递减
                let newLength = destLength * (1.0 - distance)
                refreshData.mInitprogress += (refreshData.barExtraLength - newLength)
                refreshData.barExtraLength = newLength
            }
        } else {
            refreshData.pausedTimeWithoutGrowing += deltaTimeInMilliSeconds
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
            if (model.refreshState == 2) { //松开过后的刷新样式
                Stack(Alignment.Start) {
                    Path()
                    .commands(shadowCommands)
                    .fill(model.getAccentColor())
                    Path() //外圆的轨道
                        .strokeWidth(3)
                        .stroke(model.backgroundColor)
                        .commands("M0 80 A 80 80, 0, 1, 1, 0 79.99")
                        .width(100.percent)
                        .height(100.percent)
                        .fill(Color.WHITE)
                        .margin(left: Int64(screenWidth / 6) + 8, top: Int64((model.headerHeight / 2.0 - 70.0) * 3.0 + 45.0))
                    Path() //内圆的轨道
                        .strokeWidth(5)
                        .fillOpacity(0)
                        .stroke(refreshData.barColor)
                        .commands(refreshData.svgPath)
                        .width(100.percent)
                        .height(100.percent)
                        .zIndex(2)
                        .margin(left: Int64(screenWidth / 6 - 35) + 5, top: Int64((model.headerHeight / 2.0 - 72.0) * 3.0 + 70.0))
                        .opacity(1)
                }
            } else if (model.refreshState == 1) {
                if (model.headerHeight > (model.initHeaderHeight * 3.0 / 4.0)) {
                    Stack(Alignment.Start) {
                        Path()
                            .commands(shadowCommands)
                            .fill(model.getBackgroundColor())
                        Path() //外圆的轨道
                            .strokeWidth(3)
                            .stroke(4)
                            .commands("M0 70 A 80 80, 0, 1, 1, 0 69.99")
                            .width(50)
                            .height(50)
                            .margin(left: Int64(screenWidth / 6) + 8, top: getTopMarginValue() - 2)
                            .fill(Color.WHITE)
                        Path() //内圆的轨道
                            .strokeWidth(refreshData.barWidth)
                            .fillOpacity(0)
                            .stroke(Color.BLUE)
                            .commands(dragPathCmd)
                            .width(50)
                            .height(50)
                            .zIndex(2)
                            .margin(top: getTopMarginValue() - 18, left: 185)
                            .opacity(1)
                        if (arrowAngleFlag == 1.0) {
                            Path() //箭头轨道
                                .strokeWidth(3).fillOpacity(0).stroke(Color.BLUE).commands(arrowPathCmd).width(50).
                                height(50).zIndex(2).margin(top: getTopMarginValue(), left: 185).opacity(1)
                        }
                    }
                }
            }
        }.backgroundColor(Color.WHITE).width(100.percent).height(100.percent)
    }

}


@Observed
public class MaterialSimpleModel {
    //画笔宽度
    @Publish var barWidth: Float64 = 5.0
    //轮圈宽度
    @Publish var rimWidth: Float64 = 5.0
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
    @Publish var svgPath: String = ""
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
    @Publish var mProgress: String = "0"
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
    // 定时器
    //var intervalID: ?Timer

    //初始化
    func initDate(): MaterialSimpleModel {
        radius = circleRadius - barWidth
        startX = 0.0 //circleRadius
        startY = barWidth
        // 近似一个完整的回环(轮圈)
        let closureRadian = 359.99 * Float64.getPI() / 180.0
        // 近似闭合的坐标
        let closureX = circleRadius + (radius * sin(closureRadian))
        closureY = circleRadius - (radius * cos(closureRadian))
        rimSvgPath = "M${startX} ${startY} A ${radius} ${radius}, 0, 1, ${directionFlag}, ${closureX} ${closureY} Z"
        // 计算弧度
        if (isSpinning) {
            let radian = minAngle * Float64.getPI() / 180.0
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
        lastTimeAnimated = DateTime.now().toUnixTimeStamp().toNanoseconds()
        return this
    }

    func setCircleRadius(circleRadius: Float64): MaterialSimpleModel {
        this.circleRadius = circleRadius
        return this
    }

    func getCircleRadius(): Float64 {
        return circleRadius
    }

    func setBarColor(barColor: Color): MaterialSimpleModel {
        this.barColor = barColor
        return this
    }

    func getBarColor(): Color {
        return barColor
    }

    func setRimColor(rimColor: UInt32): MaterialSimpleModel {
        this.rimColor = rimColor
        return this
    }

    func getRimColor(): UInt32 {
        return rimColor
    }

    func setRimWidth(rimWidth: Float64): MaterialSimpleModel {
        this.rimWidth = rimWidth
        return this
    }

    func getRimWidth(): Float64 {
        return rimWidth
    }

    func setBarWidth(barWidth: Float64): MaterialSimpleModel {
        this.barWidth = barWidth
        return this
    }

    func getBarWidth(): Float64 {
        return barWidth
    }

    func setProgress(targetProgress: Float64): MaterialSimpleModel {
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

    func setSpinning(isSpinning: Bool): MaterialSimpleModel {
        this.isSpinning = isSpinning
        return this
    }

    func setLinearProgress(linearProgress: Bool): MaterialSimpleModel {
        this.linearProgress = linearProgress
        return this
    }

    func setSpinSpeed(spinSpeed: Float64): MaterialSimpleModel {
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
        lastTimeAnimated = DateTime.now().toUnixTimeStamp().toNanoseconds()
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
        lastTimeAnimated = DateTime.now().toUnixTimeStamp().toNanoseconds()
    }

    func spinning(): Bool {
        return isSpinning
    }
}
