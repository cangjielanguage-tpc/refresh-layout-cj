/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights reserved.
 */
package ohos_app_cangjie_entry.pages

import ohos.state_macro_manage.*
import smartrefresh.toprefresh.*
import smartrefresh.bottomrefresh.*
internal import ohos.prompt_action.*
internal import cj_res_entry.app
import ohos.hilog.*

/**
 * Created on 2024/8/27
 */
@Entry
@Component
public class BezierCircleSample {
    @State
    var model: SmartRefreshSecondModel = SmartRefreshSecondModel()
    var arr: Array<String> = ['内容不偏移 ', '内容跟随偏移', '橙色主题', '红色主题', '绿色主题', '蓝色主题', '蓝色主题',
        '蓝色主题', '蓝色主题']
    var arrColor: Array<Color> = [Color.GRAY, Color.GRAY, Color(0xFFA500), Color.RED, Color.GREEN, Color.BLUE,
        Color.BLUE, Color.BLUE, Color.BLUE]

    func pickColor(selectColorParam: String): Unit {
        let selectColor = selectColorParam.trimRight(" ")
        Hilog.info(0x0000, "pickColor", "selectColor:${selectColor}")
        PromptAction.showToast(message: selectColor)
        model.setBackgroundShadowColor(Color.WHITE)
//        for (i in 0..arr.size) {
//            if (selectColor == arr[i].trimRight(" ")) {
//                if (i == 0) {
//                    model.setFixedContent(true)
//                }
//                model.setBackgroundShadowColor(Color.WHITE)
//                model.setBackgroundColor(arrColor[i])
//                break
//            }
//        }
        if (selectColor == this.arr[0].trimRight(" ")) {
            this.model.setFixedContent(true)
            this.model.setBackgroundShadowColor(Color.WHITE)
            this.model.setBackgroundColor(Color.GRAY)
        } else if (selectColor == this.arr[1].trimRight(" ")) {
            this.model.setFixedContent(false)
            this.model.setBackgroundShadowColor(Color.WHITE)
            this.model.setBackgroundColor(Color.GRAY)
        } else if (selectColor == this.arr[2].trimRight(" ")) {
            this.model.setBackgroundShadowColor(Color.WHITE)
            this.model.setBackgroundColor(Color(0xFFA500))
        } else if (selectColor == this.arr[3].trimRight(" ")) {
            this.model.setBackgroundShadowColor(Color.WHITE)
            this.model.setBackgroundColor(Color.RED)
        } else if (selectColor == this.arr[4].trimRight(" ")) {
            this.model.setBackgroundShadowColor(Color.WHITE)
            this.model.setBackgroundColor(Color.GREEN)
        } else if (selectColor == this.arr[5].trimRight(" ")) {
            this.model.setBackgroundShadowColor(Color.WHITE)
            this.model.setBackgroundColor(Color.BLUE)
        } else {
            this.model.setBackgroundShadowColor(Color.WHITE)
            this.model.setBackgroundColor(Color.BLUE)
        }
    }

    @Builder
    func testHeader() {
        BezierCircle(model: model)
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
        Column() {
            BezierCircleBottom(model: model)
        }.width(100.percent).padding(20.lpx)
    }

    func build() {
        Column() {
            SmartRefreshSecond(model: model, header: testHeader, mainContent: testMain, footer: testFooter)
        }.backgroundColor(0xdddddd)
    }
}
