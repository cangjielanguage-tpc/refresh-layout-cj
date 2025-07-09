/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights reserved.
 */
package ohos_app_cangjie_entry.pages

import ohos.state_macro_manage.*
import refreshlayout.base.BaseModel
import refreshlayout.base.WaterSwipe
import ohos.resource_manager.__GenerateResource__
import refreshlayout.base.BaseLayout

@Entry
@Component
class WaterSwipeSample {
    @State
    var smartModel: BaseModel = BaseModel().setBackgroundShadowColor(Color.WHITE)
    let arr: Array<String> = ['默认主题', '橙色主题', '红色主题', '绿色主题', '蓝色主题', '默认主题', '橙色主题',
        '红色主题', '绿色主题', '蓝色主题']

    func pickColor(SelectColorParam: String): Unit {
        PromptAction.showToast(message: SelectColorParam)
        smartModel.setBackgroundShadowColor(Color.WHITE)
        if (SelectColorParam == this.arr[0]) {
            this.smartModel.setBackgroundColor(Color.BLACK)
        }
        if (SelectColorParam == this.arr[1]) {
            this.smartModel.setBackgroundColor(Color(0xFFA500))
        }
        if (SelectColorParam == this.arr[2]) {
            this.smartModel.setBackgroundColor(Color.RED)
        }
        if (SelectColorParam == this.arr[3]) {
            this.smartModel.setBackgroundColor(Color.GREEN)
        }
        if (SelectColorParam == this.arr[4]) {
            this.smartModel.setBackgroundColor(Color.BLUE)
        }
    }

    @Builder
    func testHeader() {
        WaterSwipe(model: smartModel, pullRefreshImage: @r(app.media.ic_loading))
    }

    @Builder
    func card(item: String) {
        Row() {
            Button(item).onClick({
                event => pickColor(item)
            }).fontSize(40).width(100.percent).height(100.percent)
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
            BaseLayout(model: smartModel, header: testHeader, mainContent: testMain, footer: testFooter)
        }.backgroundColor(0xdddddd)
    }
}
