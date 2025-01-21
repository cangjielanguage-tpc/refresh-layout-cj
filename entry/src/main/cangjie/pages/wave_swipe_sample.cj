/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights reserved.
 */
package ohos_app_cangjie_entry.pages

import ohos.state_macro_manage.*
import refreshlayout.base.*
//internal import ohos.base.*
//internal import ohos.component.*
//internal import ohos.state_manage.*
import std.time.*
import std.sync.*
import std.math.{abs, pow}

@Component
class WaveSwipeSample {
    @State
    var model: BaseModel = BaseModel()
    @State
    var needScroller: Bool = false

    private var arr: Array<String> = ['默认主题', '橙色主题', '红色主题', '绿色主题', '蓝色主题', '默认主题',
        '橙色主题', '红色主题', '绿色主题', '蓝色主题']

    @Builder
    func testHeader() {
        WaveSwipe(model: initModel())
    }

    func pickColor(SelectColorParam: String) {
        PromptAction.showToast(message: SelectColorParam)
        model.setBackgroundShadowColor(Color.WHITE)
        if (SelectColorParam == this.arr[0]) {
            this.model.setBackgroundColor(Color.BLACK)
        }
        if (SelectColorParam == this.arr[1]) {
            this.model.setBackgroundColor(Color.GRAY)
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
    func card(item: String) {
        Row() {
            Button(item).onClick {=> this.pickColor(item)}.fontSize(40).width(100.percent).height(100.percent).
                backgroundColor(Color(0XCCCCCC))
        }.width(100.percent).height(280.lpx).margin(10.lpx).backgroundColor(Color.WHITE).padding(20.lpx).alignItems(
            VerticalAlign.Top).border(width: 2.lpx, color: Color(0Xaaaaaa), style: BorderStyle.Solid)
    }

    @Builder
    func testFooter() {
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

    func initModel(): BaseModel {
        model.setInitRefreshing(true)
        model.setHeaderDataCallback({
            callback =>
            // 模拟网络刷新
            Timer.once(5000 * Duration.millisecond) {
                // 网络刷新结束
                callback()
            }
        })
        model.setFooterDataCallback({
            callback =>
            // 模拟网络刷新
            Timer.once(5000 * Duration.millisecond) {
                // 网络刷新结束
                callback()
            }
        })
        return model
    }

    var pageInfo: NavPathStack = NavPathStack()

    public func build() {
        NavDestination() {

            Column() {
                BaseLayout(model: initModel(), header: testHeader, mainContent: testMain, footer: testFooter)
            }.backgroundColor(0xdddddd)
        }.onReady({
            context => pageInfo = context.pathStack
        }).onBackPressed({
            => false
        })
    }
}
