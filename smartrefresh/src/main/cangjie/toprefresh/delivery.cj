/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights reserved.
 */
package smartrefresh.toprefresh

import ohos.state_macro_manage.*
import std.math.*
import std.time.*
import std.sync.*

import std.collection.Stack as CollectionStack
import smartrefresh.utils.*
import ohos.concurrency.launch

@Component
public class Delivery {
    @Link
    var model: SmartRefreshForDeliverySampleModel
    @State
    var time: Int64 = 0
    var umbrellaPaths: Array<DeliveryDrawablePathsParam> = [
        DeliveryDrawablePathsParam(0, "m114,329 5,2 16,28h-1zM2,144.5c-4,-77 50,-122 96,-135 6,0 7.1,.2 13,3.5v4.5C63,55.1 56,97.1 43,154.5 37.6,195 16,191 2,144.5Z"),
        DeliveryDrawablePathsParam(1, "m134,359 -1,-27h2.6l-1,26zm-24,-34.6c0,-1 -2,-3.6 -4.5,-6C88,300 7,218.5 2,144.5c18,43.6 33,45 41,10 0,-71 34,-125.5 68,-137 2,3 4,4.5 8,7.5C97,91 96.5,109.4 95.5,175.4 86.5,205 58,208.5 43,154.5c14,64 32,101.6 60.6,147 6,8 15.4,18.5 15.4,29.5 -3.8,-1.3 -8.27988,-2.8 -9,-6.6zM98.5,9.5c4.6,-1.5 18,-4.6 34,-5 1,1 1,2 1,3 -9,1 -16,3 -22,6 -2.5,-1 -8,-3 -13,-4z"),
        DeliveryDrawablePathsParam(2, "m119,331c-1,-7.6 -4,-12 -6.5,-16 -37,-55 -64,-98.9 -69.5,-160.5 20,46 41.5,48.5 52.5,20.9C93.5,122.9 87,84 119,25l31,-.1c40,60.5 25.2,136.5 22.2,150.1 -14,53 -66.7,33.4 -76.7,.4 11.5,50.5 19.7,89.1 29.7,136.1 4,10 4.2,10.1 5,21.5 -3,0 -8,-1 -11,-2z"),
        DeliveryDrawablePathsParam(3, "m172,174.5c5,-51.6 -2,-106 -22,-149.6 2.5,-3 3,-4 6.6,-6 48,22.5 77.5,63 69,140 -24.8,55.8 -48.1,39.2703 -53.6,15.6zM154.6,14C148,11 142.4,9 133,7c0,-1 -.5,-1.5 -.5,-2.5 16,0 31.5,3.5 40.9,6.5C167.9,11 158.6,12 154.6,14Z"),
        DeliveryDrawablePathsParam(4, "m134,359 15,-28 2,-1 -16,29zm7,-26c0,-12 2,-14.4 4,-21.9 12,-47 16,-77.5 27,-137 12,38.5 37.1,22.9 53.6,-15.2 -4,54 -44.6,120.2 -69.6,154.2 -6,9.5 -7.4,16.9 -5,16.9 -2.4,1.4 -6.5,2.4 -10,3z"),
        DeliveryDrawablePathsParam(5, "m225.6,159c1.6,-52 -22,-117 -69,-140 -1.5,-2 -1.6,-2 -2,-5 4,-3 9,-5 15,-4 48.6,10 103,67 96.6,132 -10,46 -35.5,52 -40.6,17z"),
        DeliveryDrawablePathsParam(6, "m156,313.1c33,-59 54.6,-86.2 69.6,-154.2 12,38 28.9,22.1 40.5,-16.9 -2,50.6 -43,113 -99.6,171 -4.6,5 -8,9 -8,10 0,2 -3.5,5 -7,7 -4.6,1 1.5,-13.9 4.5,-16.9z"),
        DeliveryDrawablePathsParam(7, "m130,333c-.5,-11.5 -1.4,-12 -5,-22 -11,-30 -23.5,-89.1 -29.5,-135.6 16.5,39 59.5,33.1 76.5,-.9 -6,59 -11,88.5 -27,139 -2,7 -3,11.6 -4,19.5 -3,.5 -6.5,.5 -11,0zM119,25c-3.5,-1 -7,-3.5 -8,-7.5V13c2.5,-4.5 14.5,-6 22,-6 5,0 15,1 21,6 2,1.6 3.2,3.9 2.6,5.9 -1,3 -4,5 -6.6,6 -14.8,4.2 -31.0,.1 -31,.1z")
    ]
    var umbrellaColors: Array<Color> = [
        Color(0xff92dfeb),
        Color(0xff6dd0e9),
        Color(0xff4fc3e7),
        Color(0xff2fb6e6),
        Color(0xff25a9de),
        Color(0xff11abe4),
        Color(0xff0e9bd8),
        Color(0xff40b7e1)
    ]
    var cloudPaths: Array<DeliveryDrawablePathsParam> = [
        DeliveryDrawablePathsParam(0, "M63,0A22.6,22 0,0 0,42 14,17 17,0 0,0 30.9,10 17,17 0,0 0,13.7 26,9 9,0 0,0 9,24 9,9 0,0 0,0 32h99a8,8 0,0 0,0 -.6,8 8,0 0,0 -8,-8 8,8 0,0 0,-6 2.6,22.6 22,0 0,0 0,-3.6A22.6,22 0,0 0,63 0Z")
    ]
    var cloudColors: Array<Color> = [
        Color(0xffffffff)
    ]
    var boxPaths: Array<DeliveryDrawablePathsParam> = [
        DeliveryDrawablePathsParam(0, "M0,17.5 L3,30 2.9,76 47.5,93 92.8,76V30L95,18 47,.5Z"),
        DeliveryDrawablePathsParam(1, "M3,30 L48,46 47.5,93 2.9,76ZM0,17.5 L48,35 48,46 0,29Z"),
        DeliveryDrawablePathsParam(2, "m56.5,18c0,2 -3.8,3.8 -8.5,3.8 -4.7,0 -8.5,-1.7 -8.5,-3.8 0,-2 3.8,-3.8 8.5,-3.8 4.7,0 8.5,1.7 8.5,3.8zM3,30 L3,34.7l44.7,17 0,-5z"),
        DeliveryDrawablePathsParam(3, "M48,35 L47.5,93 92.8,76V30l2,-.8 0,-10.9z"),
        DeliveryDrawablePathsParam(4, "M82.6,80 L92.8,62 92.8,76ZM47.6,80 L60,88 47.5,93ZM48,46 L92.8,30 92.8,34 48,51.6Z")
    ]
    var boxColors: Array<Color> = [
        Color(0xfff8b147),
        Color(0xfff2973c),
        Color(0xffed8030),
        Color(0xfffec051),
        Color(0xfff7ad49)
    ]
    var lastRefreshState: RefreshStateEnum = RefreshStateEnum.NONE

    protected open func aboutToAppear() {
//        var xs = ((180 + time * 25) % Int64(px2vp(lpx2px(720.lpx).getOrThrow().value.px).getOrThrow().valuex) - 20).vp
//        Hilog.info(0x0000, "Delivery", "Delivery:${xs}")
        model.setRefreshHeaderCallback({
            => draw()
        })
        if (model.initRefreshing) {
            model.refreshHeaderCallback()
            model.initRefreshing = false
        }
    }

    protected open func aboutToDisappear() {
        if (model.headerRefreshId != Option<Timer>.None) {
            model.headerRefreshId?.cancel()
            model.headerRefreshId = Option<Timer>.None
        }
    }

    func draw() {
        model.headerRefreshId = Timer.repeat(
            Duration.Zero,
            50 * Duration.millisecond,
            {
                => launch {
                    if (lastRefreshState == RefreshStateEnum.TO_REFRESH && model.refreshState == RefreshStateEnum.
                        REFRESHING) {
                        time = 0
                    }
                    time = 1 + time
                    lastRefreshState = model.refreshState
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

    func get720LpxToVp(): Float64 {
        return px2vp(lpx2px(720.lpx).getOrThrow().value.px).getOrThrow().value
    }

    func get360LpxToVp(): Float64 {
        return px2vp(lpx2px(360.lpx).getOrThrow().value.px).getOrThrow().value
    }

    func build() {
        Flex() {
            if (model.refreshState == RefreshStateEnum.REFRESHING) {
                Stack(Alignment.TopStart) {
                    ForEach(
                        cloudPaths,
                        itemGeneratorFunc: {
                            item: DeliveryDrawablePathsParam, idx: Int64 => Path().commands(item.content).fill(
                                cloudColors[item.index]).width(100.percent).height(model.headerHeight).scale(
                                x: 0.6,
                                y: 0.6
                            ).translate(
                                x: ((180 + time * 25) % Int64(get720LpxToVp()) - 20).vp,
                                y: (model.initHeaderHeight / 1.5 + 30.0).vp
                            )
                        },
                        keyGeneratorFunc: {
                            item: DeliveryDrawablePathsParam, idx: Int64 => item.index.toString()
                        }
                    )
                    ForEach(
                        cloudPaths,
                        itemGeneratorFunc: {
                            item: DeliveryDrawablePathsParam, idx: Int64 => Path().commands(item.content).fill(
                                cloudColors[item.index]).width(100.percent).height(model.headerHeight).scale(
                                x: 0.6,
                                y: 0.6
                            ).translate(
                                x: ((250 + time * 10) % Int64(get720LpxToVp()) - 20).vp,
                                y: (model.initHeaderHeight / 1.5).vp
                            )
                        },
                        keyGeneratorFunc: {
                            item: DeliveryDrawablePathsParam, idx: Int64 => item.index.toString()
                        }
                    )
                    ForEach(
                        cloudPaths,
                        itemGeneratorFunc: {
                            item: DeliveryDrawablePathsParam, idx: Int64 => Path().commands(item.content).fill(
                                cloudColors[item.index]).width(100.percent).height(model.headerHeight).scale(
                                x: 0.6,
                                y: 0.6
                            ).translate(
                                x: ((50 + time * 20) % Int64(get720LpxToVp()) - 20).vp,
                                y: (model.initHeaderHeight / 1.5 - 30.0).vp
                            )
                        },
                        keyGeneratorFunc: {
                            item: DeliveryDrawablePathsParam, idx: Int64 => item.index.toString()
                        }
                    )
                    ForEach(
                        boxPaths,
                        itemGeneratorFunc: {
                            item: DeliveryDrawablePathsParam, idx: Int64 => Path().commands(item.content).fill(
                                boxColors[item.index]).width(100.percent).height(model.headerHeight).rotate(
                                x: 0.6,
                                y: 0.6,
                                z: 0.0,
                                angle: Float32(binaryOperation(model.getOffset() == 1.0, binaryOperation(time % 40 > 20, time % 20 - 10, -(time % 40 - 10)), 0)) * 0.5,
                                centerX: 50.percent,
                                centerY: 50.percent
                            ).scale(
                                x: 0.6,
                                y: 0.6
                            ).translate(
                                x: (get360LpxToVp() - 50.0 + 1.5 * Float64(binaryOperation(this.model.getOffset() <= 1.0, binaryOperation(this.time % 40 > 20, this.time % 20 - 10, -(this.time % 40 - 10)), 0))).vp,
                                y: (this.model.initHeaderHeight - 90.0 + binaryOperation(this.model.getOffset() > 1.0, (this.model.getOffset() - 1.0) * this.model.initHeaderHeight, 0.0)
                + binaryOperation(this.model.getOffset() == 1.0, Float64(binaryOperation(this.time % 40 > 20, this.time % 20 - 10, -(this.time % 40 - 10))), 0.0)).vp
                            )
                        },
                        keyGeneratorFunc: {
                            item: DeliveryDrawablePathsParam, idx: Int64 => item.index.toString()
                        }
                    )
                    ForEach(
                        umbrellaPaths,
                        itemGeneratorFunc: {
                            item: DeliveryDrawablePathsParam, idx: Int64 => Path().commands(item.content).fill(
                                umbrellaColors[item.index]).width(100.percent).height(model.headerHeight).scale(
                                x: 0.6,
                                y: 0.6
                            )
                            .rotate(
                                x: 0.0,
                                y: 1.0,
                                z: 0.0,
                                angle: Float32(binaryOperation(model.getOffset() == 1.0, binaryOperation(time % 40 > 20, time % 20 - 10, -(time % 40 - 10)), 0)) * 0.5,
                                centerX: 50.percent,
                                centerY: 50.percent
                            )
                            .margin(left: 45, top: 160)
                            .translate(
                                x: (get360LpxToVp() - 110.0 + 1.5 * Float64(binaryOperation(model.getOffset() <= 1.0, binaryOperation(time % 40 > 20, time % 20 - 10, -(time % 40 - 10)), 0))).vp,
                                y: (-110.0 - binaryOperation(model.getOffset() > 1.0, (model.getOffset() - 1.0) * model.initHeaderHeight / 2.0, 0.0) + Float64(binaryOperation(model.getOffset() == 1.0, binaryOperation(time % 40 > 20, time % 20 - 10, -(time % 40 - 10)), 0)) + Float64(binaryOperation(time < 20, (time - 20) * 4, 0))).vp
                            )
                        },
                        keyGeneratorFunc: {
                            item: DeliveryDrawablePathsParam, idx: Int64 => item.index.toString()
                        }
                    )
                }.width(100.percent)
            } else if (model.refreshState == RefreshStateEnum.TO_REFRESH) {
                Stack(Alignment.TopStart) {
                    ForEach(
                        boxPaths,
                        itemGeneratorFunc: {
                            item: DeliveryDrawablePathsParam, idx: Int64 => Path().commands(item.content).fill(
                                boxColors[item.index]).width(100.percent).height(model.headerHeight).scale(
                                x: 0.5,
                                y: 0.5
                            ).translate(
                                x: (get360LpxToVp() - 20.0).vp,
                                y: (model.headerHeight - 40.0).vp
                            )
                        },
                        keyGeneratorFunc: {
                            item: DeliveryDrawablePathsParam, idx: Int64 => item.index.toString()
                        }
                    )
                }.width(100.percent)
            }
        }
    }
}

public class DeliveryDrawablePathsParam{
    var index: Int64 = 0;
    var content: String = ""

    public init(index: Int64, content: String) {
        this.index = index
        this.content = content
    }
}