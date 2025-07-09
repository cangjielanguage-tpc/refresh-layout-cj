/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights reserved.
 */
package refreshlayout.taurus

import ohos.state_macro_manage.*

@Component
public class PhoenixHeaderLayout {
    @Link
    var model: TaurusModel
    @State
    var angle: Int64 = 0
    @State
    var refresh: Bool = true
    @State
    var mYCenter: Float64 = 140.0
    var pullRefreshImage1: AppResource = @r(app.media.cloud)
    var pullRefreshImage2: AppResource = @r(app.media.sun)
    var pullRefreshImage3: AppResource = @r(app.media.city)

    // 动画刷新速率，30ms刷新一次
    private var timerRefreshRate: Duration = 30 * Duration.millisecond
    // 记录结束动画持续时长
    private var endAnimationTime: Duration = 0 * Duration.millisecond
    // 是否可以刷新，已经在刷新中为false，可以刷新为true
    private var refreshCanStart: Bool = true

    // 定时器
    private var headerRefreshTimer: ?Timer = Option<Timer>.None
    private var multiple3: Float64 = 3.0

    protected override func aboutToAppear() {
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

    func startDraw() {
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
                        onDraw()
                    }
                } else if (model.refreshState == TO_REFRESH || model.refreshState == REFRESHING) { // 刷新中，调用自己
                    onDraw()
                } else {}
            }
        }
    }

    func onDraw(): Unit {
        // 动态绘制
        angle = (angle + 5) % 720
        startDraw()
    }

    func getOffsetValue(condition: Bool, value1: Float64, value2: Float64): Float64 {
        if (condition) {
            return value1
        }
        return value2
    }

    func build() {
        Flex(FlexParams(direction: FlexDirection.Column, alignItems: ItemAlign.Center, justifyContent: FlexAlign.Start)) {
            if (model.showTitle) {
                Flex() {
                    Text(model.titleName).width(100.percent).fontColor(model.titleTextColor).padding(30).fontSize(55)
                }.height(model.initHeaderTitleHeight).zIndex(10).backgroundColor(model.backgroundColor)
            }

            if (model.refreshState == REFRESHING) {
                Stack(Alignment.Bottom) {
                    Image(pullRefreshImage1).width(100.percent).height(100.percent)
                    Image(pullRefreshImage2)
                        .width(18.46 * multiple3)
                        .height(18.46 * multiple3)
                        .position(x: 221.54 * multiple3 / 3.0, y: model.headerHeight / 5.0)
                        .scale(x: 1.0, y: 1.0, z: 1.0, centerX: 50.percent, centerY: 50.percent)
                        .rotate(x: 0.0, y: 0.0, z: 1.0, centerX: 50.percent, centerY: 50.percent, angle: Float32(angle))
                    Image(pullRefreshImage3)
                        .width(100.percent)
                        .height(100.percent)
                        .scale(x: 1.0, y: 1.0, z: 1.0, centerX: 50.percent, centerY: 50.percent)
                }.width(100.percent).height(100.percent).zIndex(5).backgroundColor(model.backgroundColor)
            } else if (model.refreshState == TO_REFRESH) {
                Stack(Alignment.Bottom) {
                    Image(pullRefreshImage1).width(100.percent).height(100.percent)
                    Image(pullRefreshImage2)
                        .width(18.46 * multiple3)
                        .height(18.46 * multiple3)
                        .position(x: 221.54 * multiple3 / 3.0, y: model.headerHeight / 5.0)
                        .scale(
                            x: Float32(getOffsetValue(model.getOffset() >= 1.0, 1.0 - (model.getOffset() - 1.0), 1.0)),
                            y: Float32(getOffsetValue(model.getOffset() >= 1.0, 1.0 - (model.getOffset() - 1.0), 1.0)),
                            z: 1.0,
                            centerX: 50.percent,
                            centerY: 50.percent
                        )
                        .rotate(x: 0.0, y: 0.0, z: 1.0, centerX: 50.percent, centerY: 50.percent, angle: Float32(angle))
                    Image(pullRefreshImage3)
                        .width(100.percent)
                        .height(100.percent)
                        .scale(
                            x: Float32(getOffsetValue(model.getOffset() >= 1.0, model.getOffset(), 1.0)),
                            y: Float32(getOffsetValue(model.getOffset() >= 1.0, model.getOffset(), 1.0)),
                            z: 1.0,
                            centerX: 50.percent,
                            centerY: 100.percent
                        )
                }.width(100.percent).height(100.percent).zIndex(5)
            }
        }.backgroundColor(model.backgroundColor).width(100.percent).height(model.getInitAllHeaderHeight())
    }
}
