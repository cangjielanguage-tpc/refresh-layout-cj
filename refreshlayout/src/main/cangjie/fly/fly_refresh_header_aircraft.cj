/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights reserved.
 */
package refreshlayout.fly

import ohos.state_macro_manage.*

@Component
public class FlyRefreshHeaderAircraft {
    @Link
    var modelParam: SmartRefreshForFlyRefreshModel
    var x: Int64 = 0
    var y: Int64 = 0
    @State
    var angle: Float32 = 0.0

    protected override func aboutToAppear() {
    }

    func build() {
        Flex(FlexParams(direction: FlexDirection.Column, alignItems: ItemAlign.Center, justifyContent: FlexAlign.Start)) {
            Stack() {
                Circle()
                    .width(80)
                    .height(80)
                    .fill(modelParam.backgroundColor)
                Path()
                    .animationStart(AnimateParam(duration: 1500,curve: Curve.EaseOut,delay: 200,iterations: 1,playMode: PlayMode.Normal))
                    .commands('M4.02 42 L46 24 L4.02 6 L4 20 L36 24 L4 28z')
                    .fill(Color.WHITE)
                    .translate(x: x, y: y)
                    .rotate(z: 1.0,centerX: 50.percent,centerY: 50.percent,angle: angle)
                    .zIndex(999)
                    .animationEnd()
            }.onClick(
                {
                    event =>
                        if(modelParam.refreshState == RefreshStateEnum.NONE_REFRESH){
                            modelParam.refreshState = RefreshStateEnum.REFRESHING // 更改为刷新态
                            modelParam.headerHeight = modelParam.initHeaderHeight // 重置头部高度
                            modelParam.initAllHeaderHeight = modelParam.initHeaderTitleHeight + modelParam.headerHeight // 重置头部高度
                            modelParam.scroller.scrollEdge(Edge.Top)
                            Hilog.info(0x0000, "BezierCircle 2", "------REFRESHING")
                            Timer.once(300 * Duration.millisecond) {
                                launch({
                                    =>
                                    modelParam.headerHeight = 0.0 // 重置头部高度
                                    modelParam.initAllHeaderHeight = modelParam.initHeaderTitleHeight + modelParam.headerHeight // 重置头部高度
                                    // 头部布局开始刷新
                                    modelParam.topCallback({
                                        =>
                                        // 刷新结束回调
                                        refreshClose()
                                    })
                                })
                            }
                        }
                }
            )
            .position(x: 20.0, y: (modelParam.initAllHeaderHeight - 40.0))
        }
        .width(100.percent)
        .height(100.percent)
    }

    /**
     * 刷新结束，重置数据状态
     */
    func refreshClose() {
        modelParam.headerHeight = 0.0 // 头部实际高度置为0
        modelParam.initAllHeaderHeight = modelParam.initHeaderTitleHeight
        modelParam.refreshState = RefreshStateEnum.NONE_REFRESH // 刷新状态更新 - 初始状态未刷新
    }
}
