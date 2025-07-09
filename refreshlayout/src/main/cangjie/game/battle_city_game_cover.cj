/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights reserved.
 */
package refreshlayout.game

import ohos.state_macro_manage.*

@Component
public class AirplaneGameCover {
    @Link
    var model: SmartRefreshForGameModel // model数据
    var alignItems: ItemAlign = ItemAlign.Center // 位置设置
    var justifyContent1: FlexAlign = FlexAlign.Center // 整体位置设置
    var justifyContent2: FlexAlign = FlexAlign.End // 文本1位置设置
    var justifyContent3: FlexAlign = FlexAlign.Start // 文本2位置设置

    func build() {
        Flex(FlexParams(direction: FlexDirection.Column, alignItems: alignItems, justifyContent: justifyContent1)) {
            Flex(FlexParams(direction: FlexDirection.Column, alignItems: alignItems, justifyContent: justifyContent2)) {
                Text(textString())
                    .fontSize(model.maskTextSizeTop)
                    .fontColor(fontColor())
            }
            .animationStart(animateOpt1())
            .width(100.percent)
            .height(50.percent)
            .backgroundColor(model.backgroundColor)
            .scale(y: scaleAnimY(), centerX: 0.percent, centerY: 0.percent)
            .animationEnd()
            Flex(FlexParams(direction: FlexDirection.Column, alignItems: alignItems, justifyContent: justifyContent3)) {
                Text(model.maskTextBottom)
                    .fontSize(model.maskTextSizeBottom)
                    .fontColor(fontColor())
            }
            .animationStart(animateOpt2())
            .width(100.percent)
            .height(50.percent)
            .backgroundColor(model.backgroundColor)
            .scale(y: scaleAnimY(), centerX: 100.percent, centerY: 100.percent)
            .animationEnd()
        }
        .width(100.percent)
        .height(100.percent)
    }

    /**
     * 设置文本信息
     */
    func textString(): String {
        return if (model.headerHeight < model.initHeaderHeight) {
            model.maskTextTopPull
        } else {
            model.maskTextTopRelease
        }
    }

    /**
     * 设置动画转场
     */
    func scaleAnimY(): Float32 {
        return if (model.refreshState == RefreshStateEnum.REFRESHING && model.gameState == GameStateEnum.NONE) {
            0.0
        } else {
            1.0
        }
    }

    /**
     * 文本1动画
     */
    func animateOpt1(): AnimateParam {
        AnimateParam(duration: 500, curve: Curve.EaseOut, delay: 50, iterations: 1, playMode: PlayMode.Normal)
    }

    /**
     * 文本2动画
     */
    func animateOpt2(): AnimateParam {
        return AnimateParam(duration: 500, curve: Curve.EaseOut, delay: 10, iterations: 1, playMode: PlayMode.Normal)
    }

    /**
     * 文本颜色 - 和背景色相反
     */
    func fontColor(): Color {
        return if (model.backgroundColor.toUInt32() == Color.WHITE.toUInt32()) {
            Color.BLACK
        } else {
            Color.WHITE
        }
    }
}
