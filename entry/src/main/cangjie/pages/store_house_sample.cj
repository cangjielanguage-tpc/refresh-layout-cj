/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights reserved.
 */
package ohos_app_cangjie_entry.pages

import ohos.state_macro_manage.*
import refreshlayout.storehouse.*
import refreshlayout.utils.*

@Entry
@Component
public class StoreHouseSample {
    @State
    var model: StoreHouseModel = StoreHouseModel()

    var arr: Array<String> = ["显示英文信息", "显示中文信息", "显示图标", "显示数字", '显示商标', '红色主题', '绿色主题',
        '蓝色主题', '字体蓝色主题', '字体绿色主题']
    var arrColor: Array<Color> = [Color.GRAY, Color.GRAY, Color.GRAY, Color.GRAY, Color.GRAY, Color.RED,
        Color.GREEN, Color.BLUE, Color(0xFFA500)]

    func pickColor(selectColorParam: String): Unit {
        let selectColor = selectColorParam.removeSuffix(" ")
        PromptAction.showToast(message: selectColor)

        if (selectColor == this.arr[0].removeSuffix(" ")) {
            model.setDemand(StoreHouseDemandEnum.DEMAND_E)

        } else if (selectColor == this.arr[1].removeSuffix(" ")) {
            model.setDemand(StoreHouseDemandEnum.DEMAND_C)

        } else if (selectColor == this.arr[2].removeSuffix(" ")) {
            model.setDemand(StoreHouseDemandEnum.DEMAND_I)

        } else if (selectColor == this.arr[3].removeSuffix(" ")) {
            model.setDemand(StoreHouseDemandEnum.DEMAND_N)

        } else if (selectColor == this.arr[4].removeSuffix(" ")) {
            model.setDemand(StoreHouseDemandEnum.DEMAND_T)

        } else if (selectColor == this.arr[5].removeSuffix(" ")) {
            model.setBackgroundColor(Color.RED)
        } else if (selectColor == this.arr[6].removeSuffix(" ")) {
            model.setBackgroundColor(Color.GREEN)
        } else if (selectColor == this.arr[7].removeSuffix(" ")) {
            model.setBackgroundColor(Color.BLUE)
        }else if (selectColor == this.arr[8].removeSuffix(" ")) {
            model.setTextColor(Color.BLUE)
        }else if (selectColor == this.arr[9].removeSuffix(" ")) {
            model.setTextColor(Color.GREEN)
        }
    }

    @Builder
    func testHeader() {
        StoreHouse(smartModel: model)
    }

    @Builder
    func card(item: String) {
        Row() {
            Button(item).fontSize(40).width(100.percent).height(100.percent).backgroundColor(0xCCCCCC).onClick(
                {
                event => pickColor(item)
            })
        }.width(100.percent).height(280.lpx).margin(10.lpx).backgroundColor(Color.WHITE).padding(20.lpx).alignItems(
            VerticalAlign.Top).border(width: 2.lpx, color: Color(0xaaaaaa), style: BorderStyle.Solid)
    }

    @Builder
    func testMain() {
        Column() {
            ForEach(
                this.arr,
                itemGeneratorFunc: {
                    item: String, idx: Int64 => this.card(item)
                }
            )
        }.width(100.percent).padding(20.lpx)
    }

    @Builder
    func testFooter() {
    }

    func build() {
        Column() {
            SmartRefreshForStoreHouse(model: model, header: testHeader, mainContent: testMain, footer: testFooter)
        }.backgroundColor(Color(0xffffff))
    }
}