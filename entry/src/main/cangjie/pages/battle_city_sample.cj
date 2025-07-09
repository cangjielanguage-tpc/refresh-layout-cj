/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights reserved.
 */
package ohos_app_cangjie_entry.pages

import ohos.state_macro_manage.*
import refreshlayout.game.*
import ohos.resource_manager.__GenerateResource__
import std.sync.Timer
/**
 * Created on 2024/8/22
 */
@Entry
@Component
class BattleCitySample {
    @State
    var model: SmartRefreshForGameModel = SmartRefreshForGameModel()

    var justifyContent: FlexAlign = FlexAlign.Start
    var alignContent: FlexAlign = FlexAlign.Start
    var alignItems: ItemAlign = ItemAlign.Auto

    let arr: Array<BattleCityThemeParam> = [
        BattleCityThemeParam(1, "默认主题", 0xffffff),
        BattleCityThemeParam(2, "蓝色主题", 0x2299ee),
        BattleCityThemeParam(3, "绿色主题", 0x99cc00),
        BattleCityThemeParam(4, "红色主题", 0xff4444),
        BattleCityThemeParam(5, "橙色主题", 0xffbb33),
        BattleCityThemeParam(6, "橙色主题", 0xffbb33),
        BattleCityThemeParam(7, "橙色主题", 0xffbb33),
        BattleCityThemeParam(8, "橙色主题", 0xffbb33),
        BattleCityThemeParam(9, "橙色主题", 0xffbb33),
        BattleCityThemeParam(10, "橙色主题", 0xffbb33),
        BattleCityThemeParam(11, "橙色主题", 0xffbb33)
    ]

    protected open func aboutToAppear() {
        model.setBackgroundColor(Color.BLACK)
        alignItems = ItemAlign.Auto
    }

    @Builder
    func testHeader() {
        BattleCity(model: initModel(), pullRefreshImage1: @r(app.media.plan_diren_b), pullRefreshImage2: @r(app.media.zidan_b),
            pullRefreshImage3: @r(app.media.plan_me_b), pullRefreshImage4: @r(app.media.plan_diren), pullRefreshImage5: @r(app.media.zidan), pullRefreshImage6: @r(app.media.plan_me))
    }

    @Builder
    func testMain() {
        Flex(
            FlexParams(direction: FlexDirection.Column, justifyContent: this.justifyContent, alignItems: this.alignItems,
            alignContent: this.alignContent)) {
            ForEach(
                this.arr,
                itemGeneratorFunc: {
                    item: BattleCityThemeParam, idx: Int64 => Flex(
                        FlexParams(direction: FlexDirection.Column, justifyContent: this.justifyContent,
                        alignItems: this.alignItems, alignContent: this.alignContent)) {
                        Text(item.name).fontSize(30).fontColor(0x282828).padding(left: 10, top: 10)

                        Text("更改为${item.name}颜色").fontSize(25).fontColor(0x8c8c8c).padding(left: 10, top: 5)

                        Text('').backgroundColor(0xececec).height(0.5).width(100.percent).margin(top: 10, bottom: 5)
                    }.onClick(
                        {
                            event =>
                            model.setBackgroundColor(Color(item.color))
                        }
                    )
                }
            )
        }.width(100.percent).backgroundColor(0xffffff)
    }

    @Builder
    func testFooter() {
    }

    func build() {
        Column() {
            SmartRefreshForGame(modelGame: initModel(), header: testHeader, mainContent: testMain, footer: testFooter)
        }
    }

    func initModel(): SmartRefreshForGameModel {
        model.setBackgroundColor(Color.BLACK)
        model.setNoInit(true)
        model.setTopCallback({
            callback =>
            Timer.once(5000 * Duration.millisecond) {callback(true)}
        })
    }
}

class BattleCityThemeParam {
    var index: Int64 = 0
    var name: String = ""
    var color: UInt32 = 0xffffff

    init(index: Int64, name: String, color: UInt32) {
        this.index = index
        this.name = name
        this.color = color
    }
}
