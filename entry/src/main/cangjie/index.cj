package ohos_app_cangjie_entry

import tpc.UIKit.*
import ohos.state_macro_manage.*
import ohos.state_manage.*
import ohos.hybrid_base.CJPageEntry
import ohos.hybrid_base.HybridComponentBase
import cj_res_entry.app
import std.time.*
import std.sync.*
import refreshlayout.beziercircle.*

@HybridComponentEntry
@Component
class Index {
    @State
    var model: SmartRefreshSecondModel = SmartRefreshSecondModel()

    var arr: Array<String> = [
        'setFixedContent内容不偏移 ',
        'setFixedContent内容跟随偏移',
        '橙色主题',
        '红色主题',
        '绿色主题',
        '蓝色主题',
        '黑色主题'
    ]

    var arrColor: Array<Color> = [
        Color.GRAY,
        Color.GRAY,
        Color(0xFFA500),
        Color.RED,
        Color.GREEN,
        Color.BLUE,
        Color.BLACK
    ]

    func pickColor(selectColorParam: String): Unit {
        let selectColor = selectColorParam.trimRight(" ")
        PromptAction.showToast(message: selectColor)
        model.setBackgroundShadowColor(Color.WHITE)
        if (selectColor == arr[0].trimRight(" ")) {
            model.setFixedContent(true)
            model.setBackgroundShadowColor(Color.WHITE)
            model.setBackgroundColor(Color.GRAY)
        } else if (selectColor == arr[1].trimRight(" ")) {
            model.setFixedContent(false)
            model.setBackgroundShadowColor(Color.WHITE)
            model.setBackgroundColor(Color.GRAY)
        } else if (selectColor == arr[2].trimRight(" ")) {
            model.setBackgroundShadowColor(Color.WHITE)
            model.setBackgroundColor(Color(0xFFA500))
        } else if (selectColor == arr[3].trimRight(" ")) {
            model.setBackgroundShadowColor(Color.WHITE)
            model.setBackgroundColor(Color.RED)
        } else if (selectColor == arr[4].trimRight(" ")) {
            model.setBackgroundShadowColor(Color.WHITE)
            model.setBackgroundColor(Color.GREEN)
        } else if (selectColor == arr[5].trimRight(" ")) {
            model.setBackgroundShadowColor(Color.WHITE)
            model.setBackgroundColor(Color.BLUE)
        } else {
            model.setBackgroundShadowColor(Color.WHITE)
            model.setBackgroundColor(Color.BLACK)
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
        .height(100)
        .margin(5)
        .backgroundColor(Color.WHITE)
        .padding(10)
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
}

