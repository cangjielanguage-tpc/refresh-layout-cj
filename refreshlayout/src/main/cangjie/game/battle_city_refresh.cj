/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights reserved.
 */
package refreshlayout.game

import ohos.state_macro_manage.*
import ohos.resource_manager.*

@Component
public class BattleCity {
    @Link
    var model: SmartRefreshForGameModel // model数据
    var pullRefreshImage1: AppResource = @r(app.media.plan_diren_b) // 图片1 - 敌人坦克
    var pullRefreshImage2: AppResource = @r(app.media.zidan_b) // 图片1 - 子弹
    var pullRefreshImage3: AppResource = @r(app.media.plan_me_b) // 图片1 - 自己坦克
    var pullRefreshImage4: AppResource = @r(app.media.plan_diren) // 图片1 - 敌人坦克
    var pullRefreshImage5: AppResource = @r(app.media.zidan) // 图片1 - 子弹
    var pullRefreshImage6: AppResource = @r(app.media.plan_me) // 图片1 - 自己坦克

    protected override func aboutToAppear() {
    }

    func build() {
        Stack(Alignment.TopStart) {
            if ((model.refreshState == RefreshStateEnum.REFRESHING && model.gameState == GameStateEnum.START) ||
                (model.refreshState == RefreshStateEnum.REFRESHING && model.gameState == GameStateEnum.END) ||
                (model.refreshState == RefreshStateEnum.REFRESH_FINISH && model.gameState == GameStateEnum.START) ||
                (model.refreshState == RefreshStateEnum.REFRESH_FINISH && model.gameState == GameStateEnum.END)) {
                // 游戏进行中，或者游戏结束
                AirplaneGameBody(
                    pullRefreshImage1: pullRefreshImage1,
                    pullRefreshImage2: pullRefreshImage2,
                    pullRefreshImage3: pullRefreshImage3,
                    pullRefreshImage4: pullRefreshImage4,
                    pullRefreshImage5: pullRefreshImage5,
                    pullRefreshImage6: pullRefreshImage6,
                    model: model
                )
            } else {
                // 游戏未开始
                AirplaneGameCover(model: model)
            }
        }
        .height(model.initHeaderHeight)
    }
}
