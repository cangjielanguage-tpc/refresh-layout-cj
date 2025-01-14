/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights reserved.
 */
package ohos_app_cangjie_entry.pages

import ohos.state_macro_manage.*
import smartrefresh.toprefresh.*
internal import ohos.prompt_action.*
import std.time.*
import std.sync.*

@Entry
@Component
public class BezierCircleSample {
    @State
    var model: SmartRefreshSecondModel = SmartRefreshSecondModel()
    var arr: Array<String> = [
        'setFixedContent内容不偏移 ',
        'setFixedContent内容跟随偏移',
        '橙色主题',
        '红色主题',
        '绿色主题',
        '蓝色主题',
        '蓝色主题'
    ]
    var arrColor: Array<Color> = [
        Color.GRAY,
        Color.GRAY,
        Color(0xFFA500),
        Color.RED,
        Color.GREEN,
        Color.BLUE,
        Color.BLUE
    ]

    func pickColor(selectColorParam: String): Unit {
        let selectColor = selectColorParam.trimEnd(" ")
        PromptAction.showToast(message: selectColor)
        model.setBackgroundShadowColor(Color.WHITE)
        if (selectColor == arr[0].trimEnd(" ")) {
            model.setFixedContent(true)
        } else if (selectColor == arr[1].trimEnd(" ")) {
            model.setFixedContent(false)
        } else if (selectColor == arr[2].trimEnd(" ")) {
            model.setBackgroundShadowColor(Color.WHITE)
            model.setBackgroundColor(Color(0xFFA500))
        } else if (selectColor == arr[3].trimEnd(" ")) {
            model.setBackgroundShadowColor(Color.WHITE)
            model.setBackgroundColor(Color.RED)
        } else if (selectColor == arr[4].trimEnd(" ")) {
            model.setBackgroundShadowColor(Color.WHITE)
            model.setBackgroundColor(Color.GREEN)
        } else if (selectColor == arr[5].trimEnd(" ")) {
            model.setBackgroundShadowColor(Color.WHITE)
            model.setBackgroundColor(Color.BLUE)
        } else {
            model.setBackgroundShadowColor(Color.WHITE)
            model.setBackgroundColor(Color.BLUE)
        }
    }

    @Builder
    func testHeader() {
        BezierCircle(model: initModel())
    }

    @Builder
    func card(item: String) {
        Row() {
            Button(item)
                .fontSize(30)
                .width(100.percent)
                .height(100.percent)
                .backgroundColor(0xCCCCCC)
                .onClick({
                    event => pickColor(item)
                })
        }
        .width(100.percent)
        .height(280.lpx)
        .margin(10.lpx)
        .backgroundColor(Color.WHITE)
        .padding(20.lpx)
        .alignItems(VerticalAlign.Top)
        .border(width: 2.lpx, color: Color(0xaaaaaa), style: BorderStyle.Solid)
    }

    @Builder
    func testMain() {
        Column() {
            ForEach(
                arr,
                itemGeneratorFunc: {
                    item: String, idx: Int64 => card(item)
                }
            )
        }
        .width(100.percent)
        .padding(20.lpx)
    }

    @Builder
    func testFooter() {
        Column() {
            BezierCircleBottom(model: initModel())
        }
        .width(100.percent)
    }

    func build() {
        Column() {
            SmartRefreshSecond(model: initModel(), header: testHeader, mainContent: testMain, footer: testFooter)
        }
        .backgroundColor(0xdddddd)
    }

    func initModel(): SmartRefreshSecondModel {
        model.setNoInit(false)
        model.setTopCallback({
            callback =>
            // 模拟网络刷新
            Timer.once(5000 * Duration.millisecond) {
                // 网络刷新结束
                callback()
            }
        })
        model.setBottomCallback({
            callback =>
            // 模拟网络刷新
            Timer.once(5000 * Duration.millisecond) {
                // 网络刷新结束
                callback()
            }
        })
        return model
    }
}
