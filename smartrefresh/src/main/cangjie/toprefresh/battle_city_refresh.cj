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
public class BattleCity {
    @Link
    var model: SmartRefreshForGameModel
    @State
    var welcomeIsStart: Bool = false
    @State
    var gameIsStart: Bool = false

    var pullRefreshImage1: AppResource = @r(app.media.plan_diren_b)

    var pullRefreshImage2: AppResource = @r(app.media.zidan_b)

    var pullRefreshImage3: AppResource = @r(app.media.plan_me_b)

    func changeState(state: Int64) {
        if (state == 1) {
        } else if (state == 2) {
            if (!welcomeIsStart) {
                welcomeIsStart = true
                Timer.once(500 * Duration.millisecond) {
                    =>
                    Hilog.info(0x0000, "SmartRefreshForGame", "BattleCity:changeState")
                    gameIsStart = true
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
                AirplaneGameBody(
                    pullRefreshImage1: pullRefreshImage1,
                    pullRefreshImage2: pullRefreshImage2,
                    pullRefreshImage3: pullRefreshImage3,
                    gameIsStart: gameIsStart,
                    downY: model.downY,
                    maxHeight: model.initHeaderHeight,
                    initBackgroundColor: model.backgroundColor,
                    isNotifyFinish: model.isNotifyFinish,
                    model: model
                )
            } else {
                AirplaneGameCover(
                    gameState: welcomeIsStart,
                    maxHeight: model.initHeaderHeight,
                    downY: model.downY,
                    textColor: model.backgroundColor,
                    model: model
                )
            }
        }.height(model.initHeaderHeight)
    }
}
