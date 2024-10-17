/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights resvered.
 */
package ohos_app_cangjie_entry.pages

import ohos.state_macro_manage.*
import smartrefresh.toprefresh.*

@Entry
@Component
class WaterSwipeSample {
    @State
    var model: SmartRefreshModel = SmartRefreshModel()
    let arr: Array<String> = ['默认主题', '橙色主题', '红色主题', '绿色主题', '蓝色主题', '默认主题', '橙色主题',
        '红色主题', '绿色主题', '蓝色主题']

    func pickColor(SelectColorParam: String): Unit {
        PromptAction.showToast(message: SelectColorParam)
        model.setBackgroundShadowColor(Color.WHITE)
        if (SelectColorParam == this.arr[0]) {
            this.model.setBackgroundColor(Color.BLACK)
        }
        if (SelectColorParam == this.arr[1]) {
            this.model.setBackgroundColor(Color(0xFFA500))
        }
        if (SelectColorParam == this.arr[2]) {
            this.model.setBackgroundColor(Color.RED)
        }
        if (SelectColorParam == this.arr[3]) {
            this.model.setBackgroundColor(Color.GREEN)
        }
        if (SelectColorParam == this.arr[4]) {
            this.model.setBackgroundColor(Color.BLUE)
        }
    }

    @Builder
    func testHeader() {
        WaterSwipe(model: model, pullRefreshImage: @r(app.media.ic_loading))
    }

    @Builder
    func card(item: String) {
        Row() {
            Button(item).fontSize(40).width(100.percent).height(100.percent).onClick({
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
            SmartRefresh(model: model, header: testHeader, mainContent: testMain, footer: testFooter)
        }.backgroundColor(0xdddddd)
    }
}
