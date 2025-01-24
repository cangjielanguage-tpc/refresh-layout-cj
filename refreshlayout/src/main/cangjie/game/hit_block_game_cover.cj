/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights reserved.
 */
package refreshlayout.game

import ohos.state_macro_manage.*

@Component
public class HitBlockGameCover {
    @Link
    var modelCover: SmartRefreshForGameModel
    @State
    @Watch[onGameChange]
    var gameState: Bool = false
    var maxHeight: Float64 = 0.0
//    @Prop
//    @Watch[onYchange]
//    var downY: Float64
//    var textColor: Color
    @State
    var topAnimy: Float32 = 1.0
    @State
    var bottomAnimY: Float32 = 1.0
    @State
    var tipText: String = '下拉开始游戏!'

    var alignItems: ItemAlign = ItemAlign.Center
    var justifyContent1: FlexAlign = FlexAlign.Center
    var justifyContent2: FlexAlign = FlexAlign.End
    var justifyContent3: FlexAlign = FlexAlign.Start

    func onGameChange() {
        if (gameState) {
            bottomAnimY = 0.0
            topAnimy = 0.0
        } else {
            bottomAnimY = 1.0
            topAnimy = 1.0
        }
    }


    func fontColor(): Color {
        if (modelCover.backgroundColor.toUInt32() == Color.WHITE.toUInt32()) {
            return Color.BLACK
        } else {
            return Color.WHITE
        }
    }

//    func onYchange() {
//        if (modelCover.downY < maxHeight) {
//            tipText = this.modelCover.maskTextTopPull
//        } else {
//            tipText = this.modelCover.maskTextTopRelease
//        }
//    }

//    func getBackgroundColor(): Color {
//        if (textColor.toUInt32() == Color.BLUE.toUInt32()) {
//            textColor = Color.WHITE
//        }
//        if (textColor.toUInt32() == Color.WHITE.toUInt32()) {
//            return Color.BLACK
//        } else {
//            return Color.WHITE
//        }
//    }

    func animateOpt1(): AnimateParam {
        return AnimateParam(
            duration: 500,
            curve: Curve.EaseOut,
            delay: 50,
            iterations: 1,
            playMode: PlayMode.Normal
        )
    }

    func animateOpt2(): AnimateParam {
        return AnimateParam(
            duration: 500,
            curve: Curve.EaseOut,
            delay: 10,
            iterations: 1,
            playMode: PlayMode.Normal
        )
    }

    func build() {
        Flex(FlexParams(direction: FlexDirection.Column, alignItems: alignItems, justifyContent: justifyContent1)) {
            Flex(FlexParams(direction: FlexDirection.Column, alignItems: alignItems, justifyContent: justifyContent2)) {
                Text(tipText).fontSize(px2fp(modelCover.maskTextSizeTop.px).getOrThrow().value).fontColor(fontColor())
            }.width(100.percent).height(50.percent).backgroundColor(modelCover.backgroundColor).scale(
                y: topAnimy,
                centerX: 0.percent,
                centerY: 0.percent
            ).animationStart(animateOpt1())

            Flex(FlexParams(direction: FlexDirection.Column, alignItems: alignItems, justifyContent: justifyContent3)) {
                Text(modelCover.maskTextBottom).fontSize(px2fp(modelCover.maskTextSizeBottom.px).getOrThrow().value).
                    fontColor(fontColor())
            }.width(100.percent).height(50.percent).backgroundColor(modelCover.backgroundColor).scale(
                y: bottomAnimY,
                centerX: 100.percent,
                centerY: 100.percent
            ).animationStart(animateOpt2())
        }.width(100.percent).height(100.percent)
    }
}
