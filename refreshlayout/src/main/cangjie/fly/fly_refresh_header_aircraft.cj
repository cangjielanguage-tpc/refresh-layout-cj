/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights reserved.
 */
package refreshlayout.fly

import ohos.state_macro_manage.*

@Component
public class FlyRefreshHeaderAircraft {
    @Link
    var modelParam: SmartRefreshForFlyRefreshModel
    var x: Float64 = 0.0
    var y: Float64 = 0.0
    @State
    var angle: Float32 = 0.0
    var isClick: Bool = true
    var isAdd: Bool = false
    var initHeight = 0.0
    var isRefreshState: Bool = false
    var isEnd: Bool = false
    var isToRefresh: Int8 = 0
    var multiple3: Float64 = 3.0

    protected override func aboutToAppear(): Unit {
        multiple3 = pxTovpRes()
        isEnd = true
        modelParam.setRefreshHeaderCallback({
            => startDraw()
        })
        if (modelParam.initRefreshing) {
            modelParam.refreshHeaderCallback()
            modelParam.initRefreshing = false
        }
    }

    func startDraw(): Unit {
        Timer.once(50 * Duration.millisecond) {
            if (modelParam.refreshState != RefreshStateEnum.NONE_REFRESH) {
                if (modelParam.refreshState == RefreshStateEnum.TO_REFRESH) { //下拉中
                    angle = Float32(-9.23 * multiple3)
                    isToRefresh = 1
                } else if (modelParam.refreshState == RefreshStateEnum.REFRESHING) { //刷新中0
                    isToRefresh = 2
                    if (!isRefreshState) { //不在刷新中
                        isRefreshState = true
                        initHeight = modelParam.initHeaderHeight
                        if (isClick) {
                            isClick = false
                            x = 221.5 * multiple3
                            y = -137.0 * multiple3
                            angle = 0.0
                            Timer.once(4200 * Duration.millisecond) {
                                flyPositionFinish()
                            }
                            Timer.once(2200 * Duration.millisecond) {
                                x = -92.3 * multiple3
                                y = -3.0 * multiple3
                                angle = Float32(-55.38 * multiple3)
                            }
                            Timer.once(1200 * Duration.millisecond) {
                                x = 613.2 * multiple3
                                y = -30.77 * multiple3
                                angle = Float32(-55.38 * multiple3)
                            }
                        }
                        return
                    }
                }
            startDraw()
            } else {
                if (isToRefresh == 1) {
                    isToRefresh = 0
                    angle = 0.0
                }
            }
        }
    }

    func build() {
        Flex(FlexParams(direction: FlexDirection.Column, alignItems: ItemAlign.Center, justifyContent: FlexAlign.Start)) {
            Stack() {
                Circle()
                    .width(24.6 * multiple3)
                    .height(24.6 * multiple3)
                    .fill(modelParam.backgroundColor)
                Path()
                    .animationStart(
                        AnimateParam(duration: 1500, curve: Curve.EaseOut, delay: 200, iterations: 1,
                            playMode: PlayMode.Normal))
                    .commands('M4.02 42 L46 24 L4.02 6 L4 20 L36 24 L4 28z')
                    .fill(Color.WHITE)
                    .translate(x: x, y: y)
                    .rotate(z: 1.0, centerX: 50.percent, centerY: 50.percent, angle: angle)
                    .zIndex(999)
                    .animationEnd()
            }
                .onClick(
                    {
                        event => if (modelParam.refreshState == RefreshStateEnum.NONE_REFRESH) {
                            modelParam.refreshState = RefreshStateEnum.REFRESHING // 更改为刷新态
                            modelParam.headerHeight = modelParam.initHeaderHeight // 重置头部高度
                            modelParam.initAllHeaderHeight = modelParam.initHeaderTitleHeight + modelParam.headerHeight // 重置头部高度
                            modelParam
                                .scroller
                                .scrollEdge(Edge.Top)
                            modelParam.setHeaderHeight(140.0)
                            asdasdd()
                            Timer.once(1000 * Duration.millisecond) {
                                launch({
                                    => modelParam.headerHeight = 0.0 // 重置头部高度
                                })
                            }
                        }
                    })
                .position(x: 6.15 * multiple3, y: modelParam.initAllHeaderHeight - 40.0)
        }
            .width(100.percent)
            .height(100.percent)
    }

    func asdasdd(): Unit {
        Timer.once(30 * Duration.millisecond) {
            angle = Float32(-9.23 * multiple3)
            if (modelParam.headerHeight != 0.0) {
                asdasdd()
            } else {
                modelParam.initAllHeaderHeight = modelParam.initHeaderTitleHeight + modelParam.headerHeight // 重置头部高度
                flyPosition()
                // 头部布局开始刷新
                modelParam.topCallback(
                    {
                        =>
                        modelParam.refreshState = RefreshStateEnum.REFRESH_FINISH
                        // 刷新结束回调
                        Timer.once(0 * Duration.millisecond) {
                            refreshClose()
                        }
                    }
                )
            }
        }
    }

    func refreshClose(): Unit {
        if (modelParam.isAnimationEnd) {
            modelParam.isAnimationEnd = false
            modelParam.headerHeight = 0.0 // 头部实际高度置为0
            modelParam.initAllHeaderHeight = modelParam.initHeaderTitleHeight
            modelParam.refreshState = RefreshStateEnum.NONE_REFRESH // 刷新状态更新 - 初始状态未刷新
        } else {
            Timer.once(0 * Duration.millisecond) {
                refreshClose()
            }
        }
    }

    func flyPosition() {
        if (isClick) {
            isClick = false
            x = 221.54 * multiple3
            y = -136.9 * multiple3
            angle = 0.0
            Timer.once(4200 * Duration.millisecond) {
                flyPositionFinish()
            }
            Timer.once(2200 * Duration.millisecond) {
                x = -92.3 * multiple3
                y = -3.0 * multiple3
                angle = Float32(-55.38 * multiple3)
            }
            Timer.once(1200 * Duration.millisecond) {
                x = 613.23 * multiple3
                y = -30.77 * multiple3
                angle = Float32(-55.38 * multiple3)
            }
        }
    }

    func flyPositionFinish(): Unit {
        if (modelParam.refreshState == RefreshStateEnum.REFRESH_FINISH) {
            x = 0.0
            y = 0.0
            angle = 0.0
            isRefreshState = false
            isClick = true
            isAdd = true
            isEnd = true
            modelParam.isAnimationEnd = true
        } else {
            Timer.once(1 * Duration.millisecond) {
                flyPositionFinish()
            }
        }
    }
}
