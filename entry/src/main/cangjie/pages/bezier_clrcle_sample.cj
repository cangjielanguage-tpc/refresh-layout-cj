/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights reserved.
 */
package ohos_app_cangjie_entry.pages

import ohos.state_macro_manage.*
internal import ohos.prompt_action.*
import refreshlayout.beziercircle.*
import std.sync.Timer

@Entry
@Component
public class BezierCircleSample {
    @State
    var model: SmartRefreshSecondModel = SmartRefreshSecondModel()
    var arr: Array<String> = ['setFixedContent内容不偏移 ', 'setFixedContent内容跟随偏移', '橙色主题', '红色主题', '绿色主题', '蓝色主题', '蓝色主题']
    var arrColor: Array<Color> = [Color.GRAY, Color.GRAY, Color(0xFFA500), Color.RED, Color.GREEN, Color.BLUE,
        Color.BLUE, Color.BLUE, Color.BLUE]

    func pickColor(selectColorParam: String): Unit {
        let selectColor = selectColorParam.removeSuffix(" ")
        PromptAction.showToast(message: selectColor)
        model.setBackgroundShadowColor(Color.WHITE)
        if (selectColor == this.arr[0].removeSuffix(" ")) {
            this.model.setFixedContent(true)
            this.model.setBackgroundShadowColor(Color.WHITE)
            this.model.setBackgroundColor(Color.GRAY)
        } else if (selectColor == this.arr[1].removeSuffix(" ")) {
            this.model.setFixedContent(false)
            this.model.setBackgroundShadowColor(Color.WHITE)
            this.model.setBackgroundColor(Color.GRAY)
        } else if (selectColor == this.arr[2].removeSuffix(" ")) {
            this.model.setBackgroundShadowColor(Color.WHITE)
            this.model.setBackgroundColor(Color(0xFFA500))
        } else if (selectColor == this.arr[3].removeSuffix(" ")) {
            this.model.setBackgroundShadowColor(Color.WHITE)
            this.model.setBackgroundColor(Color.RED)
        } else if (selectColor == this.arr[4].removeSuffix(" ")) {
            this.model.setBackgroundShadowColor(Color.WHITE)
            this.model.setBackgroundColor(Color.GREEN)
        } else if (selectColor == this.arr[5].removeSuffix(" ")) {
            this.model.setBackgroundShadowColor(Color.WHITE)
            this.model.setBackgroundColor(Color.BLUE)
        } else {
            this.model.setBackgroundShadowColor(Color.WHITE)
            this.model.setBackgroundColor(Color.BLUE)
        }
    }

    @Builder
    func testHeader() {
        BezierCircle(model: initModel())
    }

    @Builder
    func card(item: String) {
        Row() {
            Button(item).fontSize(30).width(100.percent).height(100.percent).backgroundColor(0xCCCCCC).onClick(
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

    func initModel(): SmartRefreshSecondModel {
        model.setNoInit(false)
        model.setTopCallback({
            callback =>
            // 模拟网络刷新
            Timer.once(5000 * Duration.millisecond) {
                //网络刷新结束
                callback()
            }
        })
        model.setBottomCallback({
            callback =>
            // 模拟网络刷新
            Timer.once(5000 * Duration.millisecond) {
                //网络刷新结束
                callback()
            }
        })
        model.setBackgroundShadowColor(Color.WHITE)
        model.setBackgroundColor(Color.RED)
        model.setExpand(true)
        model.setTitleName("标题")
        model.setTitleHeight(45.0)
        model.setTitleBackgroundColor(Color.RED)
        model.setTitleTextColor(Color.WHITE)
        model.setTitleTextSize(16.0)
        return model
    }

    @Builder
    func testFooter() {
        Column() {
            BezierCircleBottom(model: initModel())
        }.width(100.percent).padding(20.lpx)
    }

    func build() {
        Column() {
            SmartRefreshSecond(model: initModel(), header: testHeader, mainContent: testMain, footer: testFooter)
        }.backgroundColor(0xdddddd)
    }
}
