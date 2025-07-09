/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights reserved.
 */
package refreshlayout.dropbox

import ohos.state_macro_manage.*

@Component
public class DropBox {
    @Link
    var model: SmartRefreshForDropBoxModel
    @State
    var boxColor: Array<Color> = [Color(0xff4169E1), Color(0xff6ea9ff)]
    @State
    var time: Int64 = -20
    @State
    var refresh: Bool = false
    var drawable1Paths: Array<DropBoxPathParam> = [
        DropBoxPathParam(0, "M3 2h18v20h-18z"),
        DropBoxPathParam(
            1,
            "m4 1c-1 0 -2 1 -2 2v18c0 1 1 2 2 2h16c1 0 2 -1 2 -2v-18c0 -1 -1 -2 -2 -2h-16zM3.5 3h1c0 0 .5 0 .5 .5v1c0 0 0 .5 -.5 .5h-1c-0 0 -.5 0 -.5 -.5v-1c0 0 0 -.5 .5 -.5zM19.5 3h1c0 0 .5 0 .5 .5v1c0 0 0 .5 -.5 .5h-1c-0 0 -.5 0 -.5 -.5v-1c0 0 0 -.5 .5 -.5zM3.5 6h1c0 0 .5 0 .5 .5v1c0 0 0 .5 -.5 .5h-1c-0 0 -.5 0 -.5 -.5v-1c0 0 0 -.5 .5 -.5zM19.5 6h1c0 0 .5 0 .5 .5v1c0 0 0 .5 -.5 .5h-1c-0 0 -.5 0 -.5 -.5v-1c0 0 0 -.5 .5 -.5zM3.5 9h1c0 0 .5 0 .5 .5v1c0 0 0 .5 -.5 .5h-1c-0 0 -.5 0 -.5 -.5v-1c0 0 0 -.5 .5 -.5zM19.5 9h1c0 0 .5 0 .5 .5v1c0 0 0 .5 -.5 .5h-1c-0 0 -.5 0 -.5 -.5v-1c0 0 0 -.5 .5 -.5zM3.5 12h1c0 0 .5 0 .5 .5v1c0 0 0 .5 -.5 .5h-1c-0 0 -.5 0 -.5 -.5v-1c0 0 0 -.5 .5 -.5zM19.5 12h1c0 0 .5 0 .5 .5v1c0 0 0 .5 -.5 .5h-1c-0 0 -.5 0 -.5 -.5v-1c0 0 0 -.5 .5 -.5zM3.5 15h1c0 0 .5 0 .5 .5v1c0 0 0 .5 -.5 .5h-1c-0 0 -.5 0 -.5 -.5v-1c0 0 0 -.5 .5 -.5zM19.5 15h1c0 0 .5 0 .5 .5v1c0 0 0 .5 -.5 .5h-1c-0 0 -.5 0 -.5 -.5v-1c0 0 0 -.5 .5 -.5zM3.5 18h1c0 0 .5 0 .5 .5v1c0 0 0 .5 -.5 .5h-1c-0 0 -.5 0 -.5 -.5v-1c0 0 0 -.5 .5 -.5zM19.5 18h1c0 0 .5 0 .5 .5v1c0 0 0 .5 -.5 .5h-1c-0 0 -.5 0 -.5 -.5v-1c0 0 0 -.5 .5 -.5z"
        )
    ]
    var drawable1Colors: Array<Color> = [Color(0xffecf0f1), Color(0xfffc4108)]
    var drawable2Paths: Array<DropBoxPathParam> = [
        DropBoxPathParam(0, "M49,16.5l-14,-14l-27,0l0,53l41,0z"),
        DropBoxPathParam(1,
            "m16,23.5h25c0.55,0 1,-.45 1,-1 0,-.55 -.45,-1 -1,-1L16,21.5c-.55,0 -1,.45 -1,1 0,.55 .45,1 1,1z"),
        DropBoxPathParam(2,
            "m16,15.5h10c0.55,0 1,-.45 1,-1 0,-.55 -.45,-1 -1,-1L16,13.5c-.55,0 -1,.45 -1,1 0,.55 .45,1 1,1z"),
        DropBoxPathParam(3,
            "M41,29.5L16,29.5c-.55,0 -1,.45 -1,1 0,.55 .45,1 1,1h25c0.55,0 1,-.45 1,-1 0,-.55 -.45,-1 -1,-1z"),
        DropBoxPathParam(4,
            "M41,37.5L16,37.5c-.55,0 -1,.45 -1,1 0,.55 .45,1 1,1h25c0.55,0 1,-.45 1,-1 0,-.55 -.45,-1 -1,-1z"),
        DropBoxPathParam(5,
            "M41,45.5L16,45.5c-.55,0 -1,.45 -1,1 0,.55 .45,1 1,1h25c0.55,0 1,-.45 1,-1 0,-.55 -.45,-1 -1,-1z"),
        DropBoxPathParam(6, "M49,16.5l-14,-14l0,14z")
    ]
    var drawable2Colors: Array<Color> = [Color(0xfffed469), Color(0xffd5ae57), Color(0xffffff)]
    var drawable3Paths: Array<DropBoxPathParam> = [
        DropBoxPathParam(
            0,
            "M6,2.1L6,11.3C5.4,11.3 4.8,11.4 4.2,11.6C2.6,12.3 1.6,13.7 2.1,14.8C2.6,15.9 4.2,16.2 5.8,15.6C7.1,15.1 7.8,14.1 7.9,13.2L7.9,4.3L15,3L15,9.4C14.4,9.3 13.7,9.4 13,9.7C11.4,10.3 10.5,11.7 11,12.8C11.4,13.9 13.1,14.3 14.7,13.6C15.9,13.1 16.8,12.2 16.9,11.3L16.9,0L6,2.1L6,2.1Z"
        )
    ]
    var drawable3Colors: Array<Color> = [Color(0xff98d761)]
    var lastRefreshState: RefreshStateEnum = RefreshStateEnum.NONE_REFRESH
    private var multiple3: Float64 = 3.0

    protected override func aboutToAppear() {
        multiple3 = pxTovpRes()
        model.setRefreshHeaderCallback({
            => draw()
        })
        if (model.initRefreshing) {
            model.refreshHeaderCallback()
            model.initRefreshing = false
        }
    }

    protected override func aboutToDisappear(): Unit {
        model.headerRefreshId?.cancel()
        model.headerRefreshId = Option<Timer>.None
    }

    func draw(): Unit {
        model.headerRefreshId = Timer.repeat(
            Duration.Zero,
            20 * Duration.millisecond,
            {
                => launch {
                    if (lastRefreshState == RefreshStateEnum.TO_REFRESH && model.refreshState == RefreshStateEnum.
                        REFRESHING) {
                        time = -20
                    }

                    time = 1 + time
                    refresh = !refresh
                    lastRefreshState = model.refreshState
                }
            }
        )
    }

    @Builder
    func boxPath(str: String, color: Color) {
        Path().commands(str).fill(color).width(100.percent).height(model.headerHeight).scale(
            x: 0.6,
            y: 0.6,
            centerX: 0.vp,
            centerY: 0.vp
        ).translate(
            x: -6.15 * multiple3,
            y: model.headerHeight - 110.0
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

    func arrayIndexDetermination(array: Array<Color>, index: Int64): Int64 {
        if (index < array.size) {
            return index
        }
        return array.size - 1
    }

    func build() {
        Flex() {
            if (model.refreshState == RefreshStateEnum.REFRESHING) {
                Stack(Alignment.TopStart) {
                    Path().commands("M0 149L85 198L170 149Q170 99 170 49L85 0L0 49Q0 99 0 149Z").fill(boxColor[0]).width(
                        100.percent).height(model.headerHeight).scale(x: 0.6, y: 0.6, centerX: 0.vp, centerY: 0.vp).
                        translate(x: -4.77 * multiple3, y: model.headerHeight - 32.3 * multiple3)
                    Path().commands(
                        "M0 49L85 0L${25 + binaryOperation(time % 40 < 20 && time > 0, 20 * Int64(sin(Float64(binaryOperation(time % 40 < 20, time % 40, 20 - time % 40)) * Float64.GetPI() / 90.0)), 0)} ${-30 - binaryOperation(time % 40 < 20 && time > 0, 20 * Int64(cos(Float64(binaryOperation(time % 40 < 10, time % 40, 20 - time % 40)) * Float64.GetPI() / 90.0)), 0)}L${-60 + binaryOperation(time % 40 < 20 && time > 0, 20 * Int64(sin(Float64(binaryOperation(time % 40 < 20, time % 40, 20 - time % 40)) * Float64.GetPI() / 90.0)), 0)} ${19 - binaryOperation(time % 40 < 20 && time > 0, 20 * Int64(cos(Float64(binaryOperation(time % 40 < 10, time % 40, 20 - time % 40)) * Float64.GetPI() / 90.0)), 0)} Z M170 49L85 0L${145 - binaryOperation(time % 40 < 20 && time > 0, 20 * Int64(sin(Float64(binaryOperation(time % 40 < 20, time % 40, 20 - time % 40)) * Float64.GetPI() / 90.0)), 0)} ${-30 - binaryOperation(time % 40 < 20 && time > 0, 20 * Int64(cos(Float64(binaryOperation(time % 40 < 10, time % 40, 20 - time % 40)) * Float64.GetPI() / 90.0)), 0)}L${230 - binaryOperation(time % 40 < 20 && time > 0, 20 * Int64(sin(Float64(binaryOperation(time % 40 < 20, time % 40, 20 - time % 40)) * Float64.GetPI() / 90.0)), 0)} ${19 - binaryOperation(time % 40 < 20 && time > 0, 20 * Int64(cos(Float64(binaryOperation(time % 40 < 10, time % 40, 20 - time % 40)) * Float64.GetPI() / 90.0)), 0)} Z"
                    ).fill(boxColor[1]).width(100.percent).height(model.headerHeight).scale(x: 0.6, y: 0.6,
                        centerX: 0.vp, centerY: 0.vp).translate(x: -4.77 * multiple3, y: model.headerHeight - 32.3 * multiple3)
                    ForEach(
                        drawable1Paths,
                        itemGeneratorFunc: {
                            item: DropBoxPathParam, idx: Int64 => Path().commands(item.content).fill(
                                drawable1Colors[item.index]).height(model.headerHeight).scale(
                                x: 3.0,
                                y: 3.0,
                                centerX: 0.vp,
                                centerY: 0.vp
                            ).translate(
                                x: -3.67 * multiple3,
                                y: (model.headerHeight - model.initHeaderHeight) / 3.0 + 30.77 * multiple3 + Float64(binaryOperation(
                                time < 0, time * 4, 0))).height(model.headerHeight)
                        },
                        keyGeneratorFunc: {
                            item: DropBoxPathParam, idx: Int64 => item.index.toString()
                        }
                    )
                    ForEach(
                        drawable1Paths,
                        itemGeneratorFunc: {
                            item: DropBoxPathParam, idx: Int64 => Path().commands(item.content).fill(
                                drawable1Colors[item.index]).height(model.headerHeight).scale(
                                x: 3.0,
                                y: 3.0,
                                centerX: 0.vp,
                                centerY: 0.vp
                            ).translate(
                                x: -3.67 * multiple3,
                                y: (model.headerHeight - model.initHeaderHeight) / 3.0 + 30.77 * multiple3 + Float64(binaryOperation(
                                time > 100, binaryOperation(time % 120 > 100 && time % 120 < 120, (time % 120 - 120) * 4,
                                0), 1000))).height(model.headerHeight)
                        },
                        keyGeneratorFunc: {
                            item: DropBoxPathParam, idx: Int64 => item.index.toString()
                        }
                    )
                    ForEach(
                        drawable2Paths,
                        itemGeneratorFunc: {
                            item: DropBoxPathParam, idx: Int64 => Path().commands(item.content).fill(
                                drawable2Colors[arrayIndexDetermination(drawable2Colors, item.index)]).height(
                                model.headerHeight).scale(
                                x: 1.25,
                                y: 1.25,
                                centerX: 0.vp,
                                centerY: 0.vp
                            ).translate(
                                x: -3.67 * multiple3,
                                y: (model.headerHeight - model.initHeaderHeight) / 1.25 + 30.77 * multiple3 + Float64(binaryOperation(
                                time > 20, binaryOperation(time < 40, (time - 40) * 4, 0), 1000)))
                        },
                        keyGeneratorFunc: {
                            item: DropBoxPathParam, idx: Int64 => item.index.toString()
                        }
                    )
                    ForEach(
                        drawable2Paths,
                        itemGeneratorFunc: {
                            item: DropBoxPathParam, idx: Int64 => Path().commands(item.content).fill(
                                drawable2Colors[arrayIndexDetermination(drawable2Colors, item.index)]).height(
                                model.headerHeight).scale(
                                x: 1.25,
                                y: 1.25,
                                centerX: 0.vp,
                                centerY: 0.vp
                            ).translate(
                                x: -3.67 * multiple3,
                                y: (model.headerHeight - model.initHeaderHeight) / 1.25 + 30.77 * multiple3 + Float64(binaryOperation(
                                time > 140, binaryOperation(time % 120 > 20 && time % 120 < 40, (time % 120 - 40) * 4, 0
                            ), 1000)))
                        },
                        keyGeneratorFunc: {
                            item: DropBoxPathParam, idx: Int64 => item.index.toString()
                        }
                    )
                    ForEach(
                        drawable3Paths,
                        itemGeneratorFunc: {
                            item: DropBoxPathParam, idx: Int64 => Path().commands(item.content).fill(
                                drawable3Colors[item.index]).height(model.headerHeight).scale(
                                x: 4.0,
                                y: 4.0,
                                centerX: 0.vp,
                                centerY: 0.vp
                            ).translate(
                                x: -3.67 * multiple3,
                                y: (model.headerHeight - model.initHeaderHeight) / 4.0 + 30.77 * multiple3 + Float64(binaryOperation(
                                time > 60, binaryOperation(time < 80, (time - 80) * 4, 0), 1000)))
                        },
                        keyGeneratorFunc: {
                            item: DropBoxPathParam, idx: Int64 => item.index.toString()
                        }
                    )
                    ForEach(
                        drawable3Paths,
                        itemGeneratorFunc: {
                            item: DropBoxPathParam, idx: Int64 => Path().commands(item.content).fill(
                                drawable3Colors[item.index]).height(model.headerHeight).scale(
                                x: 4.0,
                                y: 4.0,
                                centerX: 0.vp,
                                centerY: 0.vp
                            ).translate(
                                x: -3.67 * multiple3,
                                y: (model.headerHeight - model.initHeaderHeight) / 4.0 + 30.77 * multiple3 + Float64(binaryOperation(
                                time > 180, binaryOperation(time % 120 > 60 && time % 120 < 80, (time % 120 - 80) * 4, 0
                            ), 1000)))
                        },
                        keyGeneratorFunc: {
                            item: DropBoxPathParam, idx: Int64 => item.index.toString()
                        }
                    )
                    Path().commands(
                        "M0 149L85 198L170 149Q${170 + binaryOperation(time % 40 < 20, binaryOperation(time % 40 < 10, time % 40, 20 - time % 40) * 4, 0)} 99 170 49L85 100L0 49Q${ - (binaryOperation(time % 40 < 20, binaryOperation(time % 40 < 10, time % 40, 20 - time % 40) * 4, 0))} 99 0 149Z"
                    ).fill(boxColor[0]).width(100.percent).height(model.headerHeight).scale(
                        x: 0.6,
                        y: 0.6,
                        centerX: 0.vp,
                        centerY: 0.vp
                    ).translate(
                        x: -4.77 * multiple3,
                        y: model.headerHeight - 32.3 * multiple3
                    )
                    Path().commands(
                        "M170 49L85 99L${145.0 + binaryOperation(time % 40 < 20 && time > 0, 20.0 * sin(Float64(binaryOperation(time % 40 < 20, time % 40, 20 - time % 40)) * (Float64.GetPI() / 90.0)), 0.0)} ${129.0 - binaryOperation(time % 40 < 20 && time > 0, 20.0 * cos(Float64(binaryOperation(time % 40 < 10, time % 40, 20 - time % 40)) * (Float64.GetPI() / 90.0)), 0.0)}L${230.0 + binaryOperation(time % 40 < 20 && time > 0, 20.0 * sin(Float64(binaryOperation(time % 40 < 20, time % 40, 20 - time % 40)) * (Float64.GetPI() / 90.0)), 0.0)} ${79.0 - binaryOperation(time % 40 < 20 && time > 0, 20.0 * cos(Float64(binaryOperation(time % 40 < 10, time % 40, 20 - time % 40)) * (Float64.GetPI() / 90.0)), 0.0)} Z M0 49L85 99L${25.0 + binaryOperation(time % 40 < 20 && time > 0, 20.0 * sin(Float64(binaryOperation(time % 40 < 20, time % 40, 20 - time % 40)) * (Float64.GetPI() / 90.0)), 0.0)} ${129.0 - binaryOperation(time % 40 < 20 && time > 0, 20.0 * cos(Float64(binaryOperation(time % 40 < 10, time % 40, 20 - time % 40)) * (Float64.GetPI() / 90.0)), 0.0)}L${-60.0 + binaryOperation(time % 40 < 20 && time > 0, 20.0 * sin(Float64(binaryOperation(time % 40 < 20, time % 40, 20 - time % 40)) * (Float64.GetPI() / 90.0)), 0.0)} ${79.0 - binaryOperation(time % 40 < 20 && time > 0, 20.0 * cos(Float64(binaryOperation(time % 40 < 10, time % 40, 20 - time % 40)) * (Float64.GetPI() / 90.0)), 0.0)} Z"
                    ).fill(boxColor[1]).width(100.percent).height(model.headerHeight).scale(
                        x: 0.6,
                        y: 0.6,
                        centerX: 0.vp,
                        centerY: 0.vp
                    ).translate(
                        x: -4.77 * multiple3,
                        y: model.headerHeight - 32.3 * multiple3
                    )
                }.width(100.percent).translate(x: 50.percent)
            } else if (model.refreshState == RefreshStateEnum.TO_REFRESH) {
                Stack(Alignment.TopStart) {
                    Path().commands("M0 149L85 198L170 149Q170 99 170 49L85 0L0 49Q0 99 0 149Z").fill(boxColor[0]).width(
                        100.percent).height(model.headerHeight).scale(
                        x: 0.6,
                        y: 0.6,
                        centerX: 0.vp,
                        centerY: 0.vp
                    ).translate(
                        x: -4.77 * multiple3,
                        y: model.headerHeight - 33.85 * multiple3
                    )
                    Path().commands(
                        "M0 49L85 0L25 -30L-60 19ZM170 49L85 0L145 -30L230 19ZM170 49L85 99L145 129L230 79ZM0 49L85 99L25 129L-60 79Z"
                    ).fill(boxColor[1]).width(100.percent).height(model.headerHeight).scale(
                        x: 0.6,
                        y: 0.6,
                        centerX: 0.vp,
                        centerY: 0.vp
                    ).translate(
                        x: -4.77 * multiple3,
                        y: model.headerHeight - 33.85 * multiple3
                    )
                }.width(100.percent).translate(x: 50.percent)
            }
        }
    }
}

public class DropBoxPathParam {
    var index: Int64 = 0
    var content: String = ""

    public init(index: Int64, content: String) {
        this.index = index
        this.content = content
    }
}
