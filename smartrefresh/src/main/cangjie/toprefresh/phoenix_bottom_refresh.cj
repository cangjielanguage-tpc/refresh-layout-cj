package smartrefresh.toprefresh

import ohos.state_macro_manage.*
import ohos.system_date_time.*
import std.sync.*
import std.time.*
import ohos.state_manage.*
import std.math.*
import smartrefresh.utils.*
import ohos.concurrency.launch

@Component
public class PhoenixBottomRefresh {
    @Link
    var model: SmartRefreshForTaurusModel
    @State
    var angle: Int64 = 0
    @State
    var refresh: Bool = true
    @State
    var mYCenter: Float64 = 140.0
    var index: Int64 = 0
    var pullRefreshImage1: AppResource = @r(app.media.cloud)
    var pullRefreshImage2: AppResource = @r(app.media.sun)
    var pullRefreshImage3: AppResource = @r(app.media.city)
    // 组件销毁后置为true，用于拦截已排队的launch任务，避免销毁后更新状态
    private var isDisposed: Bool = false

    protected override func aboutToAppear() {
        model.setZFooterHeight(-1).setInitFooterHeight(200.0)
        model.setRefreshBottomCallback({ => this.startDraw()})
        index++
    }

    protected override func aboutToDisappear(): Unit {
        isDisposed = true
        model.headerRefreshId?.cancel()
        model.headerRefreshId = Option<Timer>.None
    }

    func startDraw() {
        model.headerRefreshId = Timer.repeat(
            Duration.Zero,
            50 * Duration.millisecond,
            {
                =>
                launch {
                    if (isDisposed) {
                        return
                    }
                    angle = (angle + 5) % 720
                    refresh = !refresh
                }
            }
        )
    }

    func binaryOperation(condition: Bool, trueValue: Int64, falseValue: Int64): Int64 {
        if (condition) {
            return trueValue
        }
        return falseValue
    }

    func binaryOperation(condition: Bool, trueValue: Float64, falseValue: Float64): Float64 {
        if (condition) {
            return trueValue
        }
        return falseValue
    }

    func build() {
        Flex() {
            if (model.refreshState == 2) {
                Stack(Alignment.TopStart) {
                    Text("")
                    .backgroundColor(model.backgroundColor)
                    .width(100.percent)
                    .height(100.percent)
                    Image(pullRefreshImage1)
                    .width(100.percent)
                    .height(100.percent)
                    Image(pullRefreshImage2)
                    .width(60)
                    .height(60)
                    .position(x: 720.0 / 3.0, y: model.footerHeight / 5.0)
                    .scale(
                        x: 1.0,
                        y: 1.0,
                        z: 1.0,
                        centerX: 50.percent,
                        centerY: 50.percent
                    )
                    .rotate(
                        x: 0.0,
                        y: 0.0,
                        z: 1.0,
                        angle: Float32(angle),
                        centerX: 50.percent,
                        centerY: 50.percent
                    )
                    Image(pullRefreshImage3)
                    .width(100.percent)
                    .height(100.percent)
                    .scale(
                        x: 1.0,
                        y: 1.0,
                        z: 1.0,
                        centerX: 50.percent,
                        centerY: 50.percent
                    )
                }
                .width(100.percent)
                .height(100.percent)
                .backgroundColor(0xff11bbff)
            } else if (this.model.refreshState == 1 || this.model.refreshState == 0) {
                Stack(Alignment.TopStart) {
                    Text("")
                    .backgroundColor(model.backgroundColor)
                    .width(100.percent)
                    .height(100.percent)
                    Image(pullRefreshImage1)
                    .width(100.percent)
                    .height(100.percent)
                    Image(pullRefreshImage2)
                    .width(60)
                    .height(60)
                    .position(x: 720.0 / 3.0, y: model.footerHeight / 5.0)
                    .scale(
                        x: Float32(binaryOperation(model.getOffset() >= 1.0, (1.0 - (this.model.getOffset() - 1.0)), 1.0)),
                        y: Float32(binaryOperation(model.getOffset() >= 1.0, (1.0 - (this.model.getOffset() - 1.0)), 1.0)),
                        z: 1.0,
                        centerX: 50.percent,
                        centerY: 50.percent
                    )
                    .rotate(
                        x: 0.0,
                        y: 0.0,
                        z: 1.0,
                        angle: Float32(angle),
                        centerX: 50.percent,
                        centerY: 50.percent
                    )
                    Image(pullRefreshImage3)
                    .width(100.percent)
                    .height(100.percent)
                    .scale(
                        x: Float32(binaryOperation(model.getOffset() >= 1.0, model.getOffset(), 1.0)),
                        y: Float32(binaryOperation(model.getOffset() >= 1.0, model.getOffset(), 1.0)),
                        z: 1.0,
                        centerX: 50.percent,
                        centerY: 100.percent
                    )
                }
                .width(100.percent)
                .height(100.percent)
                .backgroundColor(0xff11bbff)
            }
        }
    }
}
