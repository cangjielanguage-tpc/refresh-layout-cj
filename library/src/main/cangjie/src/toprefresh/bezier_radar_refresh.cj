/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights reserved.
 */
package smartrefresh.toprefresh

import ohos.state_macro_manage.*
import ohos.system_date_time.*
import ohos.concurrency.launch

import std.sync.*
import std.time.*
import std.math.*

import smartrefresh.utils.*

@Component
public class BezierRadar {
    @Link
    var smartModel: SmartRefreshForBezierRadarModel
    @State
    var radarModel: BezierRadarModel = BezierRadarModel().initData()
    @State
    var beforeEnableHorizontalDrag: Bool = false
    @State
    var beforePrimaryColor: Color = Color(0x0000FF)
    @State
    var beforeRadarFillColor: Color = Color(0xADD8E6)

    private let canvasSettings: RenderingContextSettings = RenderingContextSettings(antialias: true)
    private let canvasContext: CanvasRenderingContext2D = CanvasRenderingContext2D(this.canvasSettings)
    private var canvasReady: Bool = false
    private var status: RefreshStateEnum = RefreshStateEnum.NONE
    private var index: Int64 = 0
    private var screenWidth: Int32 = getDefaultDisplaySync().width
    private var screenHeight: Int32 = getDefaultDisplaySync().height

    private var drawTimer: ?Timer = None

    @State
    var isRefreshing: Bool = false
    @State
    var refreshGenerationId: Int64 = 0

    protected override func aboutToAppear(): Unit {
        smartModel.refreshHeaderFinishState = false
        radarModel.setMWidth(Int64(screenWidth))
        smartModel.setRefreshHeaderDraw({=> draw()})
        smartModel.setRefreshHeaderFinish({=> stopDraw()})
        if (smartModel.initRefreshing) {
            smartModel.refreshHeaderDraw()
            smartModel.initRefreshing = false
        }
    }

    protected override func aboutToDisappear(): Unit {
        stopDraw()
    }

    func draw(): Unit {
        drawTimer = Timer.repeatDuring(smartModel.refreshDuration, 50 * Duration.millisecond, 50 * Duration.millisecond,
            {
            => initConfig()
        }, style: CatchupStyle.Burst)
    }

    func stopDraw(): Unit {
        smartModel.refreshHeaderFinishState = true
        refreshGenerationId = 0
        drawTimer?.cancel()
        drawTimer = Option<Timer>.None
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

        refreshGenerationId++

        if (status == RefreshStateEnum.TO_REFRESH || radarModel.mRadarAngle >= 360.0) {
            radarModel.mRadarAngle = 0.0
        }
        if (radarModel.lastTime - radarModel.firstTime > 600) {
            radarModel.mRadarAngle += 13.0
        }
        status = smartModel.refreshState
    }

    func build() {
        Flex(FlexParams(justifyContent: FlexAlign.Center)) {
            if (smartModel.refreshState == RefreshStateEnum.REFRESHING || smartModel.refreshState == RefreshStateEnum.TO_REFRESH) {
                Stack() {
                    Text("${onDraw(refreshGenerationId)}").visibility(Visibility.None)
                    Canvas(canvasContext).width(100.percent).height(100.percent).onReady(
                        {
                            =>
                            canvasReady = true
                            canvasContext.lineWidth(3)
                        }
                    ).onAreaChange({
                        oldArea, newArea =>
                            radarModel.mWidth = Int64(newArea.width)
                            radarModel.mHeight = Int64(newArea.height)
                    })
                }.height(100.percent).width(100.percent)
            }
        }.width(100.percent).height(100.percent).backgroundColor(Color.WHITE)
    }

    func onDraw(id: Int64): Int8 {
        if (!canvasReady) {
            return -1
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
            if (radarModel.lastTime - radarModel.firstTime <= 600) {
                if (index < radarModel.waveArray.size) {
                	radarModel.mWaveHeight = radarModel.waveArray[index]
                } else {
                	radarModel.mWaveHeight = 0.0
                }
                radarModel.drawWave(canvasContext, width)
                index++
            } else if ((radarModel.lastTime - radarModel.firstTime > 600) && (radarModel.lastTime - radarModel.firstTime <=
                smartModel.getRefreshDuration() - 200)) {
                radarModel.drawRadar(canvasContext, width, height)
            } else if (radarModel.lastTime - radarModel.firstTime <= smartModel.getRefreshDuration() - 200) {
                radarModel.mRippleRadius += radarModel.mRippleRadiusAdd
                radarModel.drawRipple(canvasContext, width, height)
            }
        } else if (smartModel.refreshState == RefreshStateEnum.TO_REFRESH) {
            radarModel.isFirstGetTime = true
            radarModel.mWaveHeight = 0.0
            radarModel.firstTime = 0
            radarModel.lastTime = 0
            radarModel.mRippleRadius = 500.0
            index = 0
            if (smartModel.getOffset() >= 1.0) {
                if (radarModel.mWavePulling) {
                    radarModel.mWaveHeight = (smartModel.getOffset() - 1.0) * 500.0
                }

                if (radarModel.mEnableHorizontalDrag) {
                    radarModel.mWaveOffsetX = vp2px(Length(smartModel.getCurrentMouseX(), unitType: LengthType.vp)).
                        getOrThrow().value
                }
            }
            radarModel.drawWave(canvasContext, width)
            radarModel.mDotFraction = smartModel.getOffset()
            radarModel.drawDot(canvasContext, width, height)
        }
        return 0
    }
}

@Observed
public class BezierRadarModel {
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
    var mWaveTop: Float64 = 300.0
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

    func initData(): BezierRadarModel {
        mDotRadius = if (let Some(v) <- vp2px(Length(7.0, unitType: LengthType.vp))) {
        	v.value
        } else {
        	0.0
        }
        mRadarRadius = if (let Some(v) <- vp2px(Length(20.0, unitType: LengthType.vp))) {
        	v.value
        } else {
        	0.0
        }
        mRadarCircle = if (let Some(v) <- vp2px(Length(7.0, unitType: LengthType.vp))) {
        	v.value
        } else {
        	0.0
        }
        mRadarScale = 1.0
        waveArray.concat(Array<Float64>(20, item: 0.0))
        return this
    }

    func drawWave(canvas: CanvasRenderingContext2D, width: Int64) {
        launch {
            canvas.clearRect(0, 0, mWidth, mHeight)
            canvas.beginPath()
            canvas.moveTo(0, 0)
            canvas.lineTo(0.0, if (let Some(v) <- px2vp(Length(mWaveTop, unitType: LengthType.px))) {
                v.value
            } else {
                0.0
            })

            var cpx = 0.0
            var cpy = if (let Some(v) <- px2vp(Length((mWaveTop + mWaveHeight), unitType: LengthType.px))) {
                v.value
            } else {
                0.0
            }

            var x = if (let Some(v) <- px2vp(Length(width, unitType: LengthType.px))) {
                v.value
            } else {
                0.0
            }
            var y = if (let Some(v) <- px2vp(Length(mWaveTop, unitType: LengthType.px))) {
                v.value
            } else {
                0.0
            }

            if (mWaveOffsetX >= 0.0) {
                cpx = if (let Some(v) <- px2vp(Length(mWaveOffsetX, unitType: LengthType.px))) {
                    v.value
                } else {
                    0.0
                }
            } else {
                cpx = if (let Some(v) <- px2vp(Length((width / 2), unitType: LengthType.px))) {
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
    }

    func drawDot(canvas: CanvasRenderingContext2D, width: Int64, height: Int64) {
        if (mDotAlpha > 0) {
            launch {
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
                    var endAngle: Float64 = Float64.PI * 2.0

                    canvas.beginPath()
                    canvas.arc(
                        if (let Some(v) <- px2vp(Length(x, unitType: LengthType.px))) {
                            v.value
                        } else {
                            0.0
                        },
                        if (let Some(v) <- px2vp(Length(y, unitType: LengthType.px))) {
                            v.value
                        } else {
                            0.0
                        },
                        if (let Some(v) <- px2vp(Length(radius, unitType: LengthType.px))) {
                            v.value
                        } else {
                            0.0
                        },
                        startAngle, endAngle)
                    canvas.fill()
                }
            }
        }
    }

    func drawRadar(canvas: CanvasRenderingContext2D, width: Int64, height: Int64) {
        launch {
            var radius: Float64 = mRadarRadius * mRadarScale
            var circle: Float64 = mRadarCircle * mRadarScale
            canvas.fillStyle(mAccentColor)
            canvas.strokeStyle(mAccentColor)
            canvas.beginPath()
            canvas.arc(
                if (let Some(v) <- px2vp(Length(Float64(width) / 2.0, unitType: LengthType.px))) {
                    v.value
                } else {
                    0.0
                },
                if (let Some(v) <- px2vp(Length(Float64(height) / location, unitType: LengthType.px))) {
                    v.value
                } else {
                    0.0
                },
                if (let Some(v) <- px2vp(Length(radius, unitType: LengthType.px))) {
                    v.value
                } else {
                    0.0
                },
                0.0, Float64.PI * 2.0)
            canvas.fill()
            canvas.beginPath()
            canvas.arc(
                if (let Some(v) <- px2vp(Length(Float64(width) / 2.0, unitType: LengthType.px))) {
                    v.value
                } else {
                    0.0
                },
                if (let Some(v) <- px2vp(Length(Float64(height) / location, unitType: LengthType.px))) {
                    v.value
                } else {
                    0.0
                },
                if (let Some(v) <- px2vp(Length(radius + circle, unitType: LengthType.px))) {
                    v.value
                } else {
                    0.0
                },
                0.0, Float64.PI * 2.0)
            canvas.stroke()
            canvas.strokeStyle(mRadarFillColor)
            canvas.fillStyle(mRadarFillColor)
            canvas.beginPath()
            canvas.arc(
                if (let Some(v) <- px2vp(Length(Float64(width) / 2.0, unitType: LengthType.px))) {
                    v.value
                } else {
                    0.0
                },
                if (let Some(v) <- px2vp(Length(Float64(height) / location, unitType: LengthType.px))) {
                    v.value
                } else {
                    0.0
                },
                if (let Some(v) <- px2vp(Length(radius, unitType: LengthType.px))) {
                    v.value
                } else {
                    0.0
                },
                (-90.0) * Float64.PI / 180.0,
                (-90.0 + mRadarAngle) * Float64.PI / 180.0
            )
            canvas.lineTo(
                if (let Some(v) <- px2vp(Length(Float64(width) / 2.0, unitType: LengthType.px))) {
                    v.value
                } else {
                    0.0
                },
                if (let Some(v) <- px2vp(Length(Float64(height) / location, unitType: LengthType.px))) {
                    v.value
                } else {
                    0.0
                })
            canvas.fill()
            radius = radius + circle
            canvas.beginPath()
            canvas.arc(
                if (let Some(v) <- px2vp(Length(Float64(width) / 2.0, unitType: LengthType.px))) {
                    v.value
                } else {
                    0.0
                },
                if (let Some(v) <- px2vp(Length(Float64(height) / location, unitType: LengthType.px))) {
                    v.value
                } else {
                    0.0
                },
                if (let Some(v) <- px2vp(Length(radius, unitType: LengthType.px))) {
                    v.value
                } else {
                    0.0
                },
                (-90.0) * Float64.PI / 180.0,
                (-90.0 + mRadarAngle) * Float64.PI / 180.0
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
                    if (let Some(v) <- px2vp(Length(Float64(width) / 2.0, unitType: LengthType.px))) {
                        v.value
                    } else {
                        0.0
                    },
                    if (let Some(v) <- px2vp(Length(Float64(height) / location, unitType: LengthType.px))) {
                        v.value
                    } else {
                        0.0
                    },
                    if (let Some(v) <- px2vp(Length(mRippleRadius, unitType: LengthType.px))) {
                        v.value
                    } else {
                        0.0
                    },
                    Float64.PI - (Float64.PI / 7.0),
                    Float64.PI * 2.0 + Float64.PI / 7.0
                )
                canvas.fill()
            }
        }
    }

    func setMWidth(mWidth: Int64): BezierRadarModel {
        this.mWidth = mWidth
        return this
    }

    func getMWidth(): Int64 {
        return mWidth
    }

    func setMHeight(mHeight: Int64): BezierRadarModel {
        this.mHeight = mHeight
        return this
    }

    func getMHeight(): Int64 {
        return mHeight
    }

    func setMWaveOffsetX(mWaveOffsetX: Float64): BezierRadarModel {
        this.mWaveOffsetX = mWaveOffsetX
        return this
    }

    func getMWaveOffsetX(): Float64 {
        return mWaveOffsetX
    }

    func setMRippleRadius(mRippleRadius: Float64): BezierRadarModel {
        this.mRippleRadius = mRippleRadius
        return this
    }

    func getMRippleRadius(): Float64 {
        return mRippleRadius
    }

    func setMRippleRadiusAdd(mRippleRadiusAdd: Float64): BezierRadarModel {
        this.mRippleRadiusAdd = mRippleRadiusAdd
        return this
    }

    func getMRippleRadiusAdd(): Float64 {
        return mRippleRadiusAdd
    }

    func setMEnableHorizontalDrag(mEnableHorizontalDrag: Bool): BezierRadarModel {
        this.mEnableHorizontalDrag = mEnableHorizontalDrag
        return this
    }

    func getMEnableHorizontalDrag(): Bool {
        return mEnableHorizontalDrag
    }

    func setMBackWaveColor(mBackWaveColor: Color): BezierRadarModel {
        this.mBackWaveColor = mBackWaveColor
        return this
    }

    func getMBackWaveColor(): Color {
        return mBackWaveColor
    }

    func setMRadarFillColor(mRadarFillColor: Color): BezierRadarModel {
        this.mRadarFillColor = mRadarFillColor
        return this
    }

    func getMRadarFillColor(): Color {
        return mRadarFillColor
    }

    func setMAccentColor(mAccentColor: Color): BezierRadarModel {
        this.mAccentColor = mAccentColor
        return this
    }

    func getMAccentColor(): Color {
        return mAccentColor
    }

    func setMWavePulling(mWavePulling: Bool): BezierRadarModel {
        this.mWavePulling = mWavePulling
        return this
    }

    func getMWavePulling(): Bool {
        return mWavePulling
    }

    func setMWaveTop(mWaveTop: Float64): BezierRadarModel {
        this.mWaveTop = mWaveTop
        return this
    }

    func getMWaveTop(): Float64 {
        return mWaveTop
    }

    func setMWaveHeight(mWaveHeight: Float64): BezierRadarModel {
        this.mWaveHeight = mWaveHeight
        return this
    }

    func getMWaveHeight(): Float64 {
        return mWaveHeight
    }

    func setMDotAlpha(mDotAlpha: UInt8): BezierRadarModel {
        this.mDotAlpha = mDotAlpha
        return this
    }

    func getMDotAlpha(): UInt8 {
        return mDotAlpha
    }

    func setMDotRadius(mDotRadius: Float64): BezierRadarModel {
        this.mDotRadius = mDotRadius
        return this
    }

    func getMDotRadius(): Float64 {
        return mDotRadius
    }

    func setMRadarAngle(mRadarAngle: Float64): BezierRadarModel {
        this.mRadarAngle = mRadarAngle
        return this
    }

    func getMRadarAngle(): Float64 {
        return mRadarAngle
    }

    func setLocation(location: Float64): BezierRadarModel {
        this.location = location
        return this
    }

    func getLocation(): Float64 {
        return location
    }

    func setMRadarRadius(mRadarRadius: Float64): BezierRadarModel {
        this.mRadarRadius = mRadarRadius
        return this
    }

    func getMRadarRadius(): Float64 {
        return mRadarRadius
    }

    func setMRadarCircle(mRadarCircle: Float64): BezierRadarModel {
        this.mRadarCircle = mRadarCircle
        return this
    }

    func getMRadarCircle(): Float64 {
        return mRadarCircle
    }

    func setMRadarScale(mRadarScale: Float64): BezierRadarModel {
        this.mRadarScale = mRadarScale
        return this
    }

    func getMRadarScale(): Float64 {
        return mRadarScale
    }
}
