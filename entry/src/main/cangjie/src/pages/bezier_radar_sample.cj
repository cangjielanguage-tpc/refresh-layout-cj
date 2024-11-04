/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights reserved.
 */
package ohos_app_cangjie_entry.pages

import ohos.state_macro_manage.*
import ohos.hilog.*

import smartrefresh.toprefresh.*

@Entry
@Component
public class BezierRadarSample {
    @State
    var model: SmartRefreshForBezierRadarModel = SmartRefreshForBezierRadarModel()

    var arr: Array<String> = ['测试列表01', '测试列表02', '测试列表03', '测试列表04', '测试列表05', '测试列表06', '测试列表07']
    var arrColor: Array<Color> = [Color.GRAY, Color.GRAY, Color(0xFFA500), Color.RED, Color.GREEN, Color.BLUE,
        Color.BLUE, Color.BLUE, Color.BLUE]

    func pickColor(selectColorParam: String): Unit {
        let selectColor = selectColorParam.trimRight(" ")
        Hilog.info(0x0000, "pickColor", "selectColor:${selectColor}")
        PromptAction.showToast(message: selectColor)

        if (selectColor == this.arr[0].trimRight(" ")) {
            model.setRefreshHeaderStartCallback({ =>
                Hilog.info(0x0000, "BezierRadarSample", "===========触发下拉刷新")
            })
        } else if (selectColor == this.arr[1].trimRight(" ")) {

        } else if (selectColor == this.arr[2].trimRight(" ")) {

        } else if (selectColor == this.arr[3].trimRight(" ")) {

        } else if (selectColor == this.arr[4].trimRight(" ")) {

        } else if (selectColor == this.arr[5].trimRight(" ")) {

        } else {

        }
    }

    @Builder
    func testHeader() {
        BezierRadar(smartModel: model)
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
            SmartRefreshForBezierRadar(smartModel: model, header: testHeader, mainContent: testMain, footer: testFooter)
        }.backgroundColor(0xdddddd)
    }
}