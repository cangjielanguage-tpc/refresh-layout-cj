/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights reserved.
 */
package refreshlayout.game

import ohos.state_macro_manage.*
//import std.math.*
//import std.time.*
//import std.sync.*
//
//import std.collection.Stack as CollectionStack

@Component
public class HitBlock {
    @Link
    var model: SmartRefreshForGameModel
    @State
    var welcomeIsStart: Bool = false
    @State
    var gameIsStart: Bool = false

    func changeState(state: Int64) {
        if (state == 1) {
        } else if (state == 2) {
            if (!welcomeIsStart) {
                welcomeIsStart = true
                Timer.once(100 * Duration.millisecond) {
                    => gameIsStart = true
                }
            }
        } else {
            welcomeIsStart = false
            gameIsStart = false
        }
        return ""
    }

    func build() {
        Stack(Alignment.TopStart) {
            Text((model.downY + Float64(changeState(model.refreshState).toString().size)).toString()).visibility(
                Visibility.None)
            if (gameIsStart) {
                HitBlockGameBody(
                    downY: model.downY,
                    mScreenHeight: model.initHeaderHeight,
                    initBackgroundColor: model.backgroundColor,
                    isNotifyFinish: model.isNotifyFinish,
                    model: model
                )
            } else {
                HitBlockGameCover(
                    modelCover: model,
                    gameState: welcomeIsStart,
                    maxHeight: model.initHeaderHeight,
                    downY: model.downY,
                    textColor: model.backgroundColor
                )
            }
        }.height(model.initHeaderHeight)
    }
}
