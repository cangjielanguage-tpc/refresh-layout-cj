/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights reserved.
 */
package smartrefresh.toprefresh

import ohos.state_macro_manage.*
import std.math.*
import std.time.*
import std.sync.*
import std.collection.Stack as CollectionStack
import ohos.concurrency.launch

@Component
public class Phoenix {
    @Link
    var model: SmartRefreshForTaurusModel
    @State
    var angle: Int64 = 0
    @State
    var refresh: Bool = true
    @State
    var mYCenter: Float64 = 140.0
    var pullRefreshImage1: AppResource = @r(app.media.cloud)
    var pullRefreshImage2: AppResource = @r(app.media.sun)
    var pullRefreshImage3: AppResource = @r(app.media.city)
    var i: Int64 = 0

    protected override func aboutToAppear() {
        model.setZFooterHeight(-1)
        model.setRefreshHeaderCallback({=> startDraw()})
        if (model.initRefreshing) {
            model.refreshHeaderCallback()
            model.initRefreshing = false
        }
        i = i + 1
    }

    func startDraw() {
        model.headerRefreshId = Timer.repeat(
            Duration.Zero,
            50 * Duration.millisecond,
            {
                =>
                launch {
                    angle = (angle + 5) % 720
                    refresh = !refresh
                }
            }
        )
    }

    func getOffsetValue(condition: Bool, value1: Float64, value2: Float64): Float64 {
        if (condition) {
            return value1
        }
        return value2
    }

    func build() {
        Flex() {
            if (model.refreshState == 2) {
                Stack(Alignment.TopStart) {
                    Text('').backgroundColor(model.backgroundColor).width(100.percent).height(100.percent)
                    Image(pullRefreshImage1).width(100.percent).height(100.percent)
                    Image(pullRefreshImage2).width(60).height(60).position(x: 720.0 / 3.0, y: model.headerHeight / 5.0).
                        scale(x: 1.0, y: 1.0, z: 1.0, centerX: 50.percent, centerY: 50.percent).rotate(x: 0.0, y: 0.0,
                        z: 1.0, centerX: 50.percent, centerY: 50.percent, angle: Float32(angle))
                    Image(pullRefreshImage3).width(100.percent).height(100.percent).scale(x: 1.0, y: 1.0, z: 1.0,
                        centerX: 50.percent, centerY: 50.percent)
                }.width(100.percent).height(100.percent).backgroundColor(0xff11bbff)
            } else if (model.refreshState == 1 || model.refreshState == 0) {
                Stack(Alignment.TopStart) {
                    Text('').backgroundColor(model.backgroundColor).width(100.percent).height(100.percent)
                    Image(pullRefreshImage1).width(100.percent).height(100.percent)
                    Image(pullRefreshImage2).width(60).height(60).position(x: 720.0 / 3.0, y: model.headerHeight / 5.0).
                        scale(
                        x: Float32(getOffsetValue(model.getOffset() >= 1.0, 1.0 - (model.getOffset() - 1.0), 1.0)),
                        y: Float32(getOffsetValue(model.getOffset() >= 1.0, 1.0 - (model.getOffset() - 1.0), 1.0)),
                        z: 1.0,
                        centerX: 50.percent,
                        centerY: 50.percent
                    ).rotate(x: 0.0, y: 0.0, z: 1.0, centerX: 50.percent, centerY: 50.percent, angle: Float32(angle))
                    Image(pullRefreshImage3).width(100.percent).height(100.percent).scale(
                        x: Float32(getOffsetValue(model.getOffset() >= 1.0, model.getOffset(), 1.0)),
                        y: Float32(getOffsetValue(model.getOffset() >= 1.0, model.getOffset(), 1.0)),
                        z: 1.0,
                        centerX: 50.percent,
                        centerY: 100.percent
                    )
                }.width(100.percent).height(100.percent)
            }
        }
    }
}
