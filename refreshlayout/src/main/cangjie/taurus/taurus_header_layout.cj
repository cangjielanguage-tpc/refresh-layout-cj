/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights reserved.
 */
package refreshlayout.taurus

import ohos.state_macro_manage.*
import ohos.hilog.Hilog

@Component
public class TaurusHeaderLayout {
    @Link
    var model: TaurusModel
    @State
    var angle: Int64 = 0
    @State
    var refresh: Bool = true
    var aircraftState: Bool = true
    var mScale: Float64 = 0.0
    var mUpDown: Float64 = 0.0
    @State
    var flyAway: Bool = false
    @State
    var x: Float64 = 0.0
    @State
    var y: Float64 = 0.0
    var airplanePaths: Array<String> = ["m23 81c0 0 0 -1 0 -1 0 -0.5 0 -1 1.5 -1 2 -1 2.6 -2 2 -2.5 -0.5 -1 -2 -1 -11.6 -2.5 -5 -1 -10 -1 -11 -1.5l-1 0 1 -1c1 -1 1 -1 2 -1 0.6 0 6 0 13 1 6 0 12 1 12.6 0.6l1 0 -1 -2C30 67 16 42 15 40.6l-0.5 -1 4 -1c2 -0.6 4 -1 4 -1 0 0 6 4 13 8.5 14.6 10 17 11 20 12 4.6 2 6 1.6 13 -0.6 13 -5 25 -9 26 -9 0.6 0 3.6 1 -24 -14L51 23 47 16 43 10 43.6 9c1 -1 1 -1 1 -0.5 0 0 4 3 7.5 6 4 3 7 6 7.5 6 0 0 13.6 3 29.5 6 16 3 32 6 35 7l6 1 3 -1c41.6 -14.6 68 -23 85 -28 15 -4 24 -5 32 -2.5 7 2 10 5 8 8 -1.6 2.5 -4.6 4.6 -10.6 7.5 -6 3 -10 4 -25 9 -8 2.6 -16.6 6 -39 14 -67 25 -88 31 -121.6 36 -14.5 2 -24 3 -34 3 -5 0 -5.5 0 -6 -0.5z"]
    var airplaneColors: Array<UInt32>  = [0xffffffff]
    var cloudPaths: Array<String> = [
        "M552 1A65 65 0 0 0 504 22A51 51 0 0 0 492 20A51 51 0 0 0 442 71A51 51 0 0 0 492 121A51 51 0 0 0 511 118A65 65 0 0 0 517 122L586 122A65 65 0 0 0 600 111A60 60 0 0 0 608 122L696 122A60 60 0 0 0 712 82A60 60 0 0 0 652 22A60 60 0 0 0 611 39A65 65 0 0 0 552 1zM246 2A55 55 0 0 0 195 37A47 47 0 0 0 168 28A47 47 0 0 0 121 75A47 47 0 0 0 168 121A47 47 0 0 0 209 97A55 55 0 0 0 246 111A55 55 0 0 0 269 107A39 39 0 0 0 281 122L328 122A39 39 0 0 0 343 91A39 39 0 0 0 304 52A39 39 0 0 0 301 52A55 55 0 0 0 246 2z",
        "m507 31a53 53 0 0 0 -53 53 53 53 0 0 0 16 38h75a53 53 0 0 0 2 -2 28 28 0 0 0 1 2h213a97 97 0 0 0 -87 -54.8 97 97 0 0 0 -73 34 28 28 0 0 0 -27 -19 28 28 0 0 0 -13 3 53 53 0 0 0 0 -1 53 53 0 0 0 -53 -53zM206 32a54 54 0 0 0 -50 34 74.9 74.9 0 0 0 -47 -17 74.9 74.9 0 0 0 -74 61 31 31 0 0 0 -10 -2 31 31 0 0 0 -26 14L301 122a38 38 0 0 0 0 -4 38 38 0 0 0 -38 -38 38 38 0 0 0 -4 0 54 54 0 0 0 -54 -49z",
        "m424 37a53 53 0 0 0 -41 19 53 53 0 0 0 -1 2 63 63 0 0 0 -5 0 63 63 0 0 0 -61 50 63 63 0 0 0 -1 4 16 16 0 0 0 -10 -4 16 16 0 0 0 -8 2 21 21 0 0 0 -18 -11 21 21 0 0 0 -19 13 22 22 0 0 0 -7 -1 22 22 0 0 0 -19 11L523 122a44 44 0 0 0 -43 -37 44 44 0 0 0 -3 0 53 53 0 0 0 -53 -48zM129 38a50 50 0 0 0 -50 50 50 50 0 0 0 2 15 15 16 0 0 0 -6 2 15 16 0 0 0 -1 1 17 16 0 0 0 -12 -5 17 16 0 0 0 -16 14 20 16 0 0 0 -15 7L224 122a43 43 0 0 0 1 -10 43 43 0 0 0 -43 -43 43 43 0 0 0 -7 1 50 50 0 0 0 -47 -32zM632 83a64 64 0 0 0 -45 18 27 27 0 0 0 -11 -2 27 27 0 0 0 -23 13 17 17 0 0 0 -7 -1 17 17 0 0 0 -16 12h160a64 64 0 0 0 -59 -39z"
    ]
    var windPath: Array<String> = [
        "M1000 175 L1150 175 L1150 181 L1000 181z",
        "M1030 245 L1200 245 L1200 251 L1030 251z"
    ]
    var cloudColors: Array<UInt32> = [0xaac7dcf1, 0xdde8f3fd, 0xfffdfdfd, 0xeee8f3fd]
    var Offset: Float64 = 0.0

    // 动画刷新速率，单位毫秒
    private var timerRefreshRate: Duration = 50 * Duration.millisecond
    // 记录结束动画持续时长
    private var endAnimationTime: Duration = 0 * Duration.millisecond
    // 是否可以刷新，已经在刷新中为false，可以刷新为true
    private var refreshCanStart: Bool = true

    // 定时器
    private var headerRefreshTimer: ?Timer = Option<Timer>.None
    var multiple3: Float64 = 3.0

    @Builder
    func Clouds(path: String, color: UInt32, xPosition: Float64) {
        Path()
            .commands(path)
            .fill(Color(color))
            .position(x: xPosition, y: yValue(Offset))
            .scale(
                x: Float32(1.0 + this.mScale + scaleValue(model.getOffset())),
                y: Float32(1.3 + this.mScale + scaleValue(model.getOffset())),
                z: 1.0,
                centerX: 50.percent,
                centerY: 100.percent
            )
            .zIndex(1)
    }

    @Builder
    func drawWind(index:Int64) {
        Path()
            .commands(windPath[index])
            .fill(0x6fffffff)
            .translate(x: -this.angle * 30 % 1800, y: 25.0 * multiple3)
    }

    protected override func aboutToAppear(): Unit {
        multiple3 = pxTovpRes()
        model.setHeaderDrawStartFunc({
            => startDraw()
        })
        if (model.initRefreshing) {
            model.headerDrawStartFunc()
            model.initRefreshing = false
        }
    }

    protected override func aboutToDisappear(): Unit {
        headerRefreshTimer?.cancel()
        headerRefreshTimer = Option<Timer>.None
    }

    func startDraw(): Unit {
        Offset = model.getOffset()

        headerRefreshTimer = Timer.once(timerRefreshRate) {
            => spawn (Main) {
                if (model.refreshState == REFRESH_FINISH) { // 刷新完成后
                    refreshCanStart = true
                    // 更新持续时间
                    endAnimationTime += timerRefreshRate
                    // 判断持续时间是否超过设置
                    if (endAnimationTime >= model.getRefreshFinishStopDuration()) {
                        // 超过就通知主界面结束刷新
                        endAnimationTime = 0 * Duration.millisecond
                        model.headerDrawStopFunc()
                        headerRefreshTimer?.cancel()
                        headerRefreshTimer = Option<Timer>.None
                    } else {
                        drawRefreshing()
                    }
                } else if (model.refreshState == TO_REFRESH) { // 调用自己
                    drawToRefresh()
                } else if (model.refreshState == REFRESHING){
                    drawRefreshing()
                }
            }
        }
    }

    func drawRefreshing(): Unit {
        angle = (angle + 1) % 65535
        if (Int64(floor(Float64(angle / 30))) % 2 == 0) {
            mScale = mScale + 0.002
            mUpDown = mUpDown + 0.25
        } else if (Int64(floor(Float64(angle / 30))) % 2 == 1) {
            mScale = mScale - 0.002
            mUpDown = mUpDown - 0.25
        }
        if (flyAway == true) {
            x = x + 25.0
            y = y - 5.0
        }
        if (aircraftState) {
            this.aircraftState = false
            Timer.once(2500 * Duration.millisecond) {
                =>
                flyAway = true
            }
        }
        startDraw()
    }

    func drawToRefresh(): Unit {
        angle = (angle + 1) % 65535
        aircraftState = true
        flyAway = false
        x = 0.0
        y = 0.0
        startDraw()
    }

    func scaleValue(Offset: Float64): Float64 {
        if (Offset >= 1.0) {
        	return (Offset - 1.0) * 0.6
        } else {
            return 0.0
        }
    }

    func yValue(Offset: Float64): Float64 {
        var value: Float64
        if (Offset >= 1.0) {
        	value = model.initHeaderHeight * Offset + 9.0 * multiple3
        } else {
            value = model.initHeaderHeight + 9.0 * multiple3
        }
        return value
    }

    func getAngleValue(Offset: Float64): Float32 {
        if (Offset >= 1.0) {
        	return Float32((Offset -1.0) * 20.0)
        } else {
            return 0.0
        }
    }

    func binaryOperation(condition:Bool, value1: Float64, value2: Float64) {
        if (condition) {
        	return value1
        } else {
            return value2
        }
    }

    func dasd():Length {
        return 100.0 + mUpDown + y
    }

    func build() {
        Flex(FlexParams(direction: FlexDirection.Column, alignItems: ItemAlign.Center, justifyContent: FlexAlign.Start)) {
            if (model.showTitle) {
                Flex() {
                    Text(model.titleName).width(100.percent).fontColor(model.titleTextColor).padding(30).fontSize(55)
                }.height(model.initHeaderTitleHeight).zIndex(10).backgroundColor(model.backgroundColor)
            }

            if (model.refreshState == REFRESHING) {
            	Stack(Alignment.TopStart) {
                    Path()
                        .commands(windPath[0])
                        .fill(0x6fffffff)
                        .translate(x: -angle * 30 % 1800, y: 25.0 * multiple3)
                    drawWind(1)
                    Clouds(cloudPaths[1], cloudColors[0], 43.0 * multiple3)
                    Clouds(cloudPaths[0], cloudColors[0], 43.0 * multiple3)
                    Clouds(cloudPaths[0], cloudColors[0], -15.0 * multiple3)
                    Clouds(cloudPaths[1], cloudColors[0], -15.0 * multiple3)
                    Clouds(cloudPaths[0], cloudColors[0], 18.0 * multiple3)
                    Clouds(cloudPaths[1], cloudColors[1], 18.0 * multiple3)
                    Clouds(cloudPaths[2], cloudColors[2], 18.0 * multiple3)
                    Path()
                        .width(100.percent)
                        .height(model.headerHeight)
                        .position(x: 80.0 + x, y: 107.0 + mUpDown + y)
//                        .position(x: 80.0 + x, y: dasd())
                        .commands(airplanePaths[0])
                        .fill(airplaneColors[0])
                        .scale(x: 0.5, y: 0.5)
                        .rotate(
                            x: 0.0,
                            y: 0.0,
                            z: 1.0,
                            centerX: 85.vp,
                            centerY: 20.vp,
                            angle: getAngleValue(Offset)
                        )
            	}
                .width(100.percent)
                .height(100.percent)
                .backgroundColor(model.backgroundColor)
            } else if (model.refreshState == TO_REFRESH) {
                Stack(Alignment.TopStart) {
                    Clouds(cloudPaths[1], cloudColors[0], 43.0 * multiple3)
                    Clouds(cloudPaths[0], cloudColors[0], 43.0 * multiple3)
                    Clouds(cloudPaths[0], cloudColors[0], -15.0 * multiple3)
                    Clouds(cloudPaths[1], cloudColors[0], -15.0 * multiple3)
                    Clouds(cloudPaths[0], cloudColors[0], 18.0 * multiple3)
                    Clouds(cloudPaths[1], cloudColors[1], 18.0 * multiple3)
                    Clouds(cloudPaths[2], cloudColors[2], 18.0 * multiple3)
                    Path()
                        .width(100.percent)
                        .height(model.headerHeight)
                        .position(
                            x: -52.0 * multiple3 + binaryOperation(model.getOffset() <= 1.0, model.getOffset() * (77.0 * multiple3), (77.0 * multiple3)),
                            y: 82.0 * multiple3 - binaryOperation(model.getOffset() <= 1.0, model.getOffset() * (46.2 * multiple3), (46.2 * multiple3))
                        )
                        .scale(x: 0.5, y: 0.5)
                        .commands(airplanePaths[0])
                        .fill(airplaneColors[0])
                        .rotate(
                            x: 0.0,
                            y: 0.0,
                            z: 1.0,
                            centerX: 85.vp,
                            centerY: 20.vp,
                            angle: getAngleValue(Offset)
                        )
                }
                .width(100.percent)
                .height(100.percent)
                .backgroundColor(model.backgroundColor)
            }
        }.backgroundColor(model.backgroundColor).width(100.percent).height(model.getInitAllHeaderHeight())
    }
}