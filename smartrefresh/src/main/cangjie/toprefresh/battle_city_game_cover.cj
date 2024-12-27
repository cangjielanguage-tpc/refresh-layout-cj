/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights reserved.
 */
package smartrefresh.toprefresh

import ohos.state_macro_manage.*
import std.math.*
import std.time.*
import std.sync.*

import std.collection.Stack as CollectionStack

@Component
public class AirplaneGameCover {
    @Link
    var model: SmartRefreshForGameModel
    @State
    @Watch[onGameChange]
    var gameState: Bool = false
    var maxHeight: Float64 = 0.0
    @Prop
    @Watch[onYChange]
    var downY: Float64
    var textColor: Color
    @State
    var topAnimY: Float32 = 1.0
    @State
    var bottomAnimY: Float32 = 1.0
    @State
    var tipText: String = '下拉开始游戏!'
    var alignItems: ItemAlign = ItemAlign.Center
    var justifyContent1: FlexAlign = FlexAlign.Center
    var justifyContent2: FlexAlign = FlexAlign.End
    var justifyContent3: FlexAlign = FlexAlign.Start

    func onGameChange() {
        if (this.gameState) {
            this.bottomAnimY = 0.0
            this.topAnimY = 0.0
        } else {
            this.bottomAnimY = 1.0
            this.topAnimY = 1.0
        }
    }

    func onYChange() {
        if (model.downY < this.maxHeight) {
            this.tipText = this.model.maskTextTopPull
        } else {
            this.tipText = this.model.maskTextTopRelease
        }
    }

    func getScaleOptions(): ScaleOptions {
        var scaleOptions: ScaleOptions = ScaleOptions(x: 0.0, y: this.topAnimY, z: 0.0, centerX: 0.percent,
            centerY: 0.percent)
        return scaleOptions
    }

    func build() {
        Flex(FlexParams(direction: FlexDirection.Column, alignItems: alignItems, justifyContent: justifyContent1)) {
            Flex(FlexParams(direction: FlexDirection.Column, alignItems: alignItems, justifyContent: justifyContent2)) {
                Text(this.tipText).fontSize(px2fp(model.maskTextSizeTop.px).getOrThrow().value).fontColor(textColor)
            }.width(100.percent).height(50.percent).backgroundColor(backgroundColorValue()).scale(y: topAnimY,
                centerX: 0.percent, centerY: 0.percent).animationStart(animateOpt1())

            Flex(FlexParams(direction: FlexDirection.Column, alignItems: alignItems, justifyContent: justifyContent3)) {
                Text(model.getMaskTextBottom()).fontSize(px2fp(model.maskTextSizeBottom.px).getOrThrow().value).fontColor(
                    textColor)
            }.width(100.percent).height(50.percent).backgroundColor(backgroundColorValue()).scale(y: this.bottomAnimY,
                centerX: 100.percent, centerY: 100.percent).animationStart(animateOpt2())
        }.width(100.percent).height(100.percent)
    }

    func animateOpt1(): AnimateParam {
        AnimateParam(
            duration: 500,
            curve: Curve.EaseOut,
            delay: 50,
            iterations: 1,
            playMode: PlayMode.Normal
        )
    }

    func animateOpt2(): AnimateParam {
        AnimateParam(
            duration: 500,
            curve: Curve.EaseOut,
            delay: 10,
            iterations: 1,
            playMode: PlayMode.Normal
        )
    }

    func backgroundColorValue(): Color {
        if (textColor.toUInt32() == Color.BLACK.toUInt32()) {
            textColor = Color.WHITE
        }
        if (textColor.toUInt32() == Color.WHITE.toUInt32()) {
            return Color.BLACK
        } else {
            return Color.WHITE
        }
    }
}
