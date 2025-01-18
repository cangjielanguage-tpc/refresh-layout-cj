/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights reserved.
 */
package ohos_app_cangjie_entry.pages

import ohos.state_macro_manage.*
import refreshlayout.game.*

@HybridComponentEntry
@Component
public class HitBlockSample {
    let arr: Array<HitBlockThemeParam> = [
        HitBlockThemeParam(1, '默认主题', 0xffffff),
        HitBlockThemeParam(2, '橙色主题', 0xffbb33),
        HitBlockThemeParam(3, '红色主题', 0xff4444),
        HitBlockThemeParam(4, '绿色主题', 0x99cc00),
        HitBlockThemeParam(5, '蓝色主题', 0x2299ee),
        HitBlockThemeParam(6, '蓝色主题', 0x2299ee),
        HitBlockThemeParam(7, '蓝色主题', 0x2299ee),
        HitBlockThemeParam(8, '蓝色主题', 0x2299ee),
        HitBlockThemeParam(9, '蓝色主题', 0x2299ee),
        HitBlockThemeParam(10, '蓝色主题', 0x2299ee)
    ]
    @State
    var modelGame: SmartRefreshForGameModel = SmartRefreshForGameModel()

    var justifyContent: FlexAlign = FlexAlign.Start
    var alignContent: FlexAlign = FlexAlign.Start
    var alignItems: ItemAlign = ItemAlign.Auto

    protected override func aboutToAppear() {
        modelGame.setBackgroundColor(Color(0xffbb33))
        modelGame.setTopCallback({
            callback => Timer.once(3000 * Duration.millisecond) {
                callback()
            }
        })
        modelGame.autoRefresh()
    }

    @Builder
    func testHeader() {
        HitBlock(model: modelGame)
    }

    @Builder
    func testMain() {
        Flex(FlexParams(direction: FlexDirection.Column, alignItems: ItemAlign.Start, justifyContent: FlexAlign.Start)) {
            ForEach(
                this.arr,
                itemGeneratorFunc: {
                    item: HitBlockThemeParam, idx: Int64 => Flex(
                        FlexParams(direction: FlexDirection.Column, justifyContent: this.justifyContent,
                            alignItems: this.alignItems, alignContent: this.alignContent)) {
                        Text(item.name).fontSize(30).fontColor(0x282828).padding(left: 10, top: 10)
                        Text("更改为${item.name}颜色").fontSize(25).fontColor(0x8c8c8c).padding(left: 10, top: 5)
                        Text('').backgroundColor(0xececec).height(0.5).width(100.percent).margin(top: 10, bottom: 5)
                    }.onClick(
                        {
                            event =>
                            modelGame.setBackgroundColor(Color(item.color))
                            modelGame.autoRefresh()
                        }
                    )
                },
                keyGeneratorFunc: {
                    item: HitBlockThemeParam, idx: Int64 => item.index.toString()
                }
            )
        }.width(100.percent).backgroundColor(Color.WHITE)
    }

    @Builder
    func testFooter() {
    }

    func build() {
        Column() {
            SmartRefreshForGame(
                modelGame: modelGame,
                header: testHeader,
                mainContent: testMain,
                footer: testFooter
            )
        }
    }
}

class HitBlockThemeParam {
    var index: Int64 = 0
    var name: String = ""
    var color: UInt32

    init(index: Int64, name: String, color: UInt32) {
        this.index = index
        this.name = name
        this.color = color
    }
}
