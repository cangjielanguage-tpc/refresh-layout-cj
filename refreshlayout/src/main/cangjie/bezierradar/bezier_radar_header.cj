/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights reserved.
 */
package refreshlayout.bezierradar

import ohos.state_macro_manage.*

@Component
public class BezierRadarHeaderLayout {
    @Link
    var smartModel: BezierRadarModel
    @State
    var radarModel: BezierRadarHeaderModel = BezierRadarHeaderModel().initData()
    @State
    var beforeEnableHorizontalDrag: Bool = false
    @State
    var beforePrimaryColor: Color = Color(0x0000FF)
    @State
    var beforeRadarFillColor: Color = Color(0xADD8E6)

    private let canvasSettings: RenderingContextSettings = RenderingContextSettings(antialias: true)
    private let canvasContext: CanvasRenderingContext2D = CanvasRenderingContext2D(this.canvasSettings)
    private var canvasReady: Bool = false
    private var status: RefreshStateEnum = NONE_REFRESH
    private var index: Int64 = 0
    private var screenWidth: Int32 = getDefaultDisplaySync().width
    private var screenHeight: Int32 = getDefaultDisplaySync().height

    var headerRefreshTimer: ?Timer = None

    // 动画刷新速率，30ms刷新一次
    var timerRefreshRate: Duration = 30 * Duration.millisecond
    // 记录结束动画持续时长
    var endAnimationTime: Duration = 0 * Duration.millisecond
    // 是否可以刷新，已经在刷新中为false，可以刷新为true
    var refreshCanStart: Bool = true

    var multiple3: Float64 = 3.0
    var bounceCount: Int64 = 0
    @State
    var smoothPathCmd: String = ""

    protected override func aboutToAppear(): Unit {
        multiple3 = pxTovpRes()
        radarModel.setMWidth(Int64(screenWidth))
        smartModel.setHeaderDrawStartFunc({=> draw()})
        if (smartModel.initRefreshing) {
            smartModel.headerDrawStartFunc()
            smartModel.initRefreshing = false
        }
    }

    protected override func aboutToDisappear(): Unit {
        headerRefreshTimer?.cancel()
        headerRefreshTimer = Option<Timer>.None
    }

    func draw(): Unit {
        // 触发主界面数据刷新，控制只触发一次
        if (smartModel.refreshState == REFRESHING && refreshCanStart) {
            refreshCanStart = false
        }
        headerRefreshTimer = Timer.once(timerRefreshRate) {
            =>
                let initTopHeight = if (smartModel.headerHeight < smartModel.initHeaderHeight) {
                    smartModel.headerHeight * multiple3
                } else {
                    smartModel.initHeaderHeight * multiple3
                }

                if (smartModel.refreshState == TO_REFRESH) {
                    bounceCount = 0
                    let bottomCircleStartY = smartModel.headerHeight * multiple3
                    launch {
                        smoothPathCmd = "M0 0 L0 ${initTopHeight} S${screenWidth / 2} ${bottomCircleStartY} ${screenWidth} ${initTopHeight} L${screenWidth} 0 Z"
                    }
                    onDraw()
                }else if (smartModel.refreshState == REFRESH_FINISH) { // 刷新完成后
                    refreshCanStart = true
                    // 更新持续时间
                    endAnimationTime += timerRefreshRate
                    // 判断持续时间是否超过设置
                    if (endAnimationTime >= smartModel.getRefreshFinishStopDuration()) {
                        // 超过就通知主界面结束刷新
                        endAnimationTime = 0 * Duration.millisecond
                        headerRefreshTimer?.cancel()
                        headerRefreshTimer = Option<Timer>.None
                        smartModel.headerDrawStopFunc()
                    } else {
                        initConfig() // 继续调用自己，保持刷新
                    }
                } else { // 刷新中，调用自己
                    initConfig()
                }
        }
    }

    func initConfig(): Unit {
        if (beforeEnableHorizontalDrag != smartModel.getEnableHorizontalDrag()) {
            radarModel.setMEnableHorizontalDrag(smartModel.getEnableHorizontalDrag())
            beforeEnableHorizontalDrag = smartModel.getEnableHorizontalDrag()
        }

        if (beforePrimaryColor.toUInt32() != smartModel.getBackWaveColor().toUInt32()) {
            radarModel.setMBackWaveColor(smartModel.getBackWaveColor())
            radarModel.setMRadarFillColor(smartModel.getRadarFillColor())
            beforePrimaryColor = smartModel.getBackWaveColor()
            beforeRadarFillColor = smartModel.getRadarFillColor()
        }

        if (status == RefreshStateEnum.TO_REFRESH || radarModel.mRadarAngle >= 360.0) {
            radarModel.mRadarAngle = 0.0
        }
        if (radarModel.lastTime - radarModel.firstTime > 600) {
            radarModel.mRadarAngle += 13.0
        }
        status = smartModel.refreshState
        onDraw()
    }

    func build() {
        Flex(FlexParams(justifyContent: FlexAlign.Center)) {
            if (smartModel.refreshState == TO_REFRESH) { //拖住过程中的样式
                Stack(Alignment.Center) {
                    Path()
                        .width(100.percent)
                        .height(smartModel.headerHeight)
                        .commands(smoothPathCmd)
                        .fill(radarModel.mBackWaveColor)
                }
            } else if (smartModel.refreshState == RefreshStateEnum.REFRESHING) {
                Stack(Alignment.Center) {
                    Canvas(canvasContext)
                        .width(100.percent)
                        .onReady(
                            {
                                =>
                                canvasReady = true
                                canvasContext.lineWidth(3)
                            }
                        )
                        .onAreaChange(
                            {
                                oldArea, newArea =>
                                                            radarModel.mWidth = Int64(vp2px(newArea.width.vp).getOrThrow().value)
                                                            radarModel.mHeight = Int64(vp2px(newArea.height.vp).getOrThrow().value)
//                                radarModel.mWidth = Int64(newArea.width)
//                                radarModel.mHeight = Int64(newArea.height)
                            }
                        ).backgroundColor(Color.RED)
                    .align(Alignment.Center)
//                        .translate(x: 50.0)

                }.height(100.percent).width(100.percent).backgroundColor(Color.BLUE)
            }
        }.width(100.percent).height(100.percent).backgroundColor(Color.WHITE)
    }

    func onDraw(): Unit {
        if (!canvasReady) {
            return
        }
        let width: Int64 = radarModel.mWidth
        let height: Int64 = radarModel.mHeight

        if (smartModel.refreshState == RefreshStateEnum.REFRESHING) {
            radarModel.mWaveOffsetX = -1.0
            if (radarModel.isFirstGetTime) {
                radarModel.firstTime = SystemDateTime.getTime(isNano: false)
                radarModel.isFirstGetTime = false
            }
            radarModel.lastTime = SystemDateTime.getTime(isNano: false)
            if (radarModel.lastTime - radarModel.firstTime <= 600) { // 600ms内绘制贝塞尔效果
                if (index < radarModel.waveArray.size) {
                    radarModel.mWaveHeight = radarModel.waveArray[index]
                } else {
                    radarModel.mWaveHeight = 0.0
                }
                launch{
                    radarModel.drawWave(canvasContext, width)
                }
                index++
            } else { // 绘制雷达效果
                launch{
                    radarModel.drawRadar(canvasContext, width, height)
                }
            }
        } else if (smartModel.refreshState == RefreshStateEnum.REFRESH_FINISH) {
            // 绘制结束动画
            radarModel.mRippleRadius += radarModel.mRippleRadiusAdd
            launch{
                radarModel.drawRipple(canvasContext, width, height)
            }
        }
        draw()
    }

    func getOffset(): Float64 {
        if (smartModel.headerHeight > smartModel.initHeaderHeight) {
            return smartModel.headerHeight / smartModel.initHeaderHeight
        } else {
            return (smartModel.headerHeight - smartModel.latestYOffset) / smartModel.initHeaderHeight
        }
    }
}

@Observed
public class BezierRadarHeaderModel {
    @Publish
    var mWidth: Int64 = 720
    @Publish
    var mHeight: Int64 = 1280
    @Publish
    var mAccentColor: Color = Color(255, 255, 255, alpha: Float32(1))
    @Publish
    var mBackWaveColor: Color = Color(0x333333)
    @Publish
    var mRadarFillColor: Color = Color(180, 180, 180, alpha: Float32(0.5))
    @Publish
    var mWavePulling: Bool = true
    @Publish
    var mEnableHorizontalDrag: Bool = false
    @Publish
    var mWaveTop: Float64 = 200.0
    @Publish
    var mWaveHeight: Float64 = 0.0
    @Publish
    var mWaveOffsetX: Float64 = -1.0
    @Publish
    var mDotAlpha: UInt8 = 255
    @Publish
    var mDotFraction: Float64 = 0.0
    @Publish
    var mDotRadius: Float64 = 0.0
    @Publish
    var mRippleRadius: Float64 = 480.0
    @Publish
    var mRippleRadiusAdd: Float64 = 10.0
    @Publish
    var mRadarAngle: Float64 = 0.0
    @Publish
    var mRadarRadius: Float64 = 0.0
    @Publish
    var mRadarCircle: Float64 = 0.0
    @Publish
    var mRadarScale: Float64 = 1.0
    @Publish
    var firstTime: Int64 = 0
    @Publish
    var lastTime: Int64 = 0
    @Publish
    var isFirstGetTime: Bool = true
    @Publish
    var location: Float64 = 2.0
    @Publish
    var waveArray: Array<Float64> = [-30.0, -70.0, -100.0, -130.0, -160.0, -180.0, -20.0, -80.0, -60.0, -40.0, -20.0]

    let pointNumber: Int64 = 7

    func initData(): BezierRadarHeaderModel {
        mDotRadius = if (let Some(v) <- vp2px(7.0.vp)) {
            v.value
        } else {
            0.0
        }
        mRadarRadius = if (let Some(v) <- vp2px(20.0.vp)) {
            v.value
        } else {
            0.0
        }
        mRadarCircle = if (let Some(v) <- vp2px(7.0.vp)) {
            v.value
        } else {
            0.0
        }
        mRadarScale = 1.0
        waveArray.concat(Array<Float64>(20, repeat:0.0))
        return this
    }

    func drawWave(canvas: CanvasRenderingContext2D, width: Int64) {
//        canvas.clearRect(0, 0, mWidth, mHeight)
        canvas.beginPath()
        canvas.moveTo(0, 0)
        canvas.lineTo(0.0, mWaveTop)

        var cpx = 0.0
        var cpy = mWaveTop + mWaveHeight

        var x = if (let Some(v) <- px2vp(width.px)) {
            v.value
        } else {
            0.0
        }
        var y = mWaveTop

        if (mWaveOffsetX >= 0.0) {
            cpx = mWaveOffsetX
        } else {
            cpx = if (let Some(v) <- px2vp((width / 2).px)) {
                v.value
            } else {
                0.0
            }
        }
        canvas.quadraticCurveTo(cpx, cpy, x, y)

        canvas.lineTo(x, 0.0)
        canvas.fillStyle(mBackWaveColor)
        canvas.fill()
    }

    func drawDot(canvas: CanvasRenderingContext2D, width: Int64, height: Int64) {
        if (mDotAlpha > 0) {
            canvas.fillStyle(mAccentColor)

            var wide: Float64 = 0.0
            var high: Float64 = 0.0

            if (mDotFraction > 1.0) {
                wide = (1.0 * Float64(width) / Float64(pointNumber)) * mDotFraction -
                    (mDotFraction - 1.0) * (1.0 * Float64(width) / Float64(pointNumber)) / mDotFraction
                high = Float64(height) - ((mDotFraction - 1.0) * Float64(height) / location / mDotFraction)
            } else {
                wide = (1.0 * Float64(width) / Float64(pointNumber)) * mDotFraction
                high = Float64(height)
            }

            for (i in 0..pointNumber) {
                let index: Int64 = 1 + i - (1 + pointNumber) / 2
                let alpha: Float32 = Float32(1.0 - (Float64(abs(index)) / Float64(pointNumber) * 2.0))

                let color: Color = Color(255, 255, 255, alpha: alpha)
                canvas.fillStyle(color)

                var radius: Float64 = mDotRadius * (1.0 - 1.0 / (Float64(height) / 10.0 + 1.0))
                var x: Float64 = Float64(width) / 2.0 - radius / 2.0 + wide * Float64(index)
                var y: Float64 = high / location

                var startAngle: Float64 = 0.0
                var endAngle: Float64 = Float64.GetPI() * 2.0

                canvas.beginPath()
                canvas.arc(if (let Some(v) <- px2vp(x.px)) {
                    v.value
                } else {
                    0.0
                }, if (let Some(v) <- px2vp(y.px)) {
                    v.value
                } else {
                    0.0
                }, if (let Some(v) <- px2vp(radius.px)) {
                    v.value
                } else {
                    0.0
                }, startAngle, endAngle)
                canvas.fill()
            }
        }
    }

    func drawRadar(canvas: CanvasRenderingContext2D, width: Int64, height: Int64) {
        launch {
//            canvas.fillStyle(mBackWaveColor)
//            canvas.rect(0, 0, mWidth, mHeight)

            var radius: Float64 = mRadarRadius * mRadarScale
            var circle: Float64 = mRadarCircle * mRadarScale
            canvas.fillStyle(mAccentColor)
            canvas.strokeStyle(mAccentColor)
            canvas.beginPath()
            canvas.arc(if (let Some(v) <- px2vp((Float64(width) / 2.0).px)) {
                v.value
            } else {
                0.0
            }, if (let Some(v) <- px2vp((Float64(height) / location).px)) {
                v.value
            } else {
                0.0
            }, if (let Some(v) <- px2vp(radius.px)) {
                v.value
            } else {
                0.0
            }, 0.0, Float64.GetPI() * 2.0)
            canvas.fill()
            canvas.beginPath()
            canvas.arc(if (let Some(v) <- px2vp((Float64(width) / 2.0).px)) {
                v.value
            } else {
                0.0
            }, if (let Some(v) <- px2vp((Float64(height) / location).px)) {
                v.value
            } else {
                0.0
            }, if (let Some(v) <- px2vp((radius + circle).px)) {
                v.value
            } else {
                0.0
            }, 0.0, Float64.GetPI() * 2.0)
            canvas.stroke()
            canvas.strokeStyle(mRadarFillColor)
            canvas.fillStyle(mRadarFillColor)
            canvas.beginPath()
            canvas.arc(
                if (let Some(v) <- px2vp((Float64(width) / 2.0).px)) {
                    v.value
                } else {
                    0.0
                },
                if (let Some(v) <- px2vp((Float64(height) / location).px)) {
                    v.value
                } else {
                    0.0
                },
                if (let Some(v) <- px2vp(radius.px)) {
                    v.value
                } else {
                    0.0
                },
                (-90.0) * Float64.GetPI() / 180.0,
                (-90.0 + mRadarAngle) * Float64.GetPI() / 180.0
            )
            canvas.lineTo(
                if (let Some(v) <- px2vp((Float64(width) / 2.0).px)) {
                    v.value
                } else {
                    0.0
                },
                if (let Some(v) <- px2vp((Float64(height) / location).px)) {
                    v.value
                } else {
                    0.0
                }
            )
            canvas.fill()
            radius = radius + circle
            canvas.beginPath()
            canvas.arc(
                if (let Some(v) <- px2vp((Float64(width) / 2.0).px)) {
                    v.value
                } else {
                    0.0
                },
                if (let Some(v) <- px2vp((Float64(height) / location).px)) {
                    v.value
                } else {
                    0.0
                },
                if (let Some(v) <- px2vp(radius.px)) {
                    v.value
                } else {
                    0.0
                },
                (-90.0) * Float64.GetPI() / 180.0,
                (-90.0 + mRadarAngle) * Float64.GetPI() / 180.0
            )
            canvas.stroke()
        }
    }

    func drawRipple(canvas: CanvasRenderingContext2D, width: Int64, height: Int64) {
        if (mRippleRadius > 0.0) {
            launch {
                canvas.fillStyle(mAccentColor)
                canvas.beginPath()
                canvas.arc(
                    if (let Some(v) <- px2vp((Float64(width) / 2.0).px)) {
                        v.value
                    } else {
                        0.0
                    },
                    if (let Some(v) <- px2vp((Float64(height) / location).px)) {
                        v.value
                    } else {
                        0.0
                    },
                    if (let Some(v) <- px2vp(mRippleRadius.px)) {
                        v.value
                    } else {
                        0.0
                    },
                    Float64.GetPI() - (Float64.GetPI() / 7.0),
                    Float64.GetPI() * 2.0 + Float64.GetPI() / 7.0
                )
                canvas.fill()
            }
        }
    }

    func setMWidth(mWidth: Int64): BezierRadarHeaderModel {
        this.mWidth = mWidth
        return this
    }

    func getMWidth(): Int64 {
        return mWidth
    }

    func setMHeight(mHeight: Int64): BezierRadarHeaderModel {
        this.mHeight = mHeight
        return this
    }

    func getMHeight(): Int64 {
        return mHeight
    }

    func setMWaveOffsetX(mWaveOffsetX: Float64): BezierRadarHeaderModel {
        this.mWaveOffsetX = mWaveOffsetX
        return this
    }

    func getMWaveOffsetX(): Float64 {
        return mWaveOffsetX
    }

    func setMRippleRadius(mRippleRadius: Float64): BezierRadarHeaderModel {
        this.mRippleRadius = mRippleRadius
        return this
    }

    func getMRippleRadius(): Float64 {
        return mRippleRadius
    }

    func setMRippleRadiusAdd(mRippleRadiusAdd: Float64): BezierRadarHeaderModel {
        this.mRippleRadiusAdd = mRippleRadiusAdd
        return this
    }

    func getMRippleRadiusAdd(): Float64 {
        return mRippleRadiusAdd
    }

    func setMEnableHorizontalDrag(mEnableHorizontalDrag: Bool): BezierRadarHeaderModel {
        this.mEnableHorizontalDrag = mEnableHorizontalDrag
        return this
    }

    func getMEnableHorizontalDrag(): Bool {
        return mEnableHorizontalDrag
    }

    func setMBackWaveColor(mBackWaveColor: Color): BezierRadarHeaderModel {
        this.mBackWaveColor = mBackWaveColor
        return this
    }

    func getMBackWaveColor(): Color {
        return mBackWaveColor
    }

    func setMRadarFillColor(mRadarFillColor: Color): BezierRadarHeaderModel {
        this.mRadarFillColor = mRadarFillColor
        return this
    }

    func getMRadarFillColor(): Color {
        return mRadarFillColor
    }

    func setMAccentColor(mAccentColor: Color): BezierRadarHeaderModel {
        this.mAccentColor = mAccentColor
        return this
    }

    func getMAccentColor(): Color {
        return mAccentColor
    }

    func setMWavePulling(mWavePulling: Bool): BezierRadarHeaderModel {
        this.mWavePulling = mWavePulling
        return this
    }

    func getMWavePulling(): Bool {
        return mWavePulling
    }

    func setMWaveTop(mWaveTop: Float64): BezierRadarHeaderModel {
        this.mWaveTop = mWaveTop
        return this
    }

    func getMWaveTop(): Float64 {
        return mWaveTop
    }

    func setMWaveHeight(mWaveHeight: Float64): BezierRadarHeaderModel {
        this.mWaveHeight = mWaveHeight
        return this
    }

    func getMWaveHeight(): Float64 {
        return mWaveHeight
    }

    func setMDotAlpha(mDotAlpha: UInt8): BezierRadarHeaderModel {
        this.mDotAlpha = mDotAlpha
        return this
    }

    func getMDotAlpha(): UInt8 {
        return mDotAlpha
    }

    func setMDotRadius(mDotRadius: Float64): BezierRadarHeaderModel {
        this.mDotRadius = mDotRadius
        return this
    }

    func getMDotRadius(): Float64 {
        return mDotRadius
    }

    func setMRadarAngle(mRadarAngle: Float64): BezierRadarHeaderModel {
        this.mRadarAngle = mRadarAngle
        return this
    }

    func getMRadarAngle(): Float64 {
        return mRadarAngle
    }

    func setLocation(location: Float64): BezierRadarHeaderModel {
        this.location = location
        return this
    }

    func getLocation(): Float64 {
        return location
    }

    func setMRadarRadius(mRadarRadius: Float64): BezierRadarHeaderModel {
        this.mRadarRadius = mRadarRadius
        return this
    }

    func getMRadarRadius(): Float64 {
        return mRadarRadius
    }

    func setMRadarCircle(mRadarCircle: Float64): BezierRadarHeaderModel {
        this.mRadarCircle = mRadarCircle
        return this
    }

    func getMRadarCircle(): Float64 {
        return mRadarCircle
    }

    func setMRadarScale(mRadarScale: Float64): BezierRadarHeaderModel {
        this.mRadarScale = mRadarScale
        return this
    }

    func getMRadarScale(): Float64 {
        return mRadarScale
    }
}
