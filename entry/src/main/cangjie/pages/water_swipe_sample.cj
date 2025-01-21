/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights reserved.
 */
package ohos_app_cangjie_entry.pages

import ohos.state_macro_manage.*
import refreshlayout.base.*

@Component
class WaterSwipeSample {
    @State
    var model: BaseModel = BaseModel()
    let arr: Array<String> = ['默认主题', '橙色主题', '红色主题', '绿色主题', '蓝色主题', '默认主题', '橙色主题',
        '红色主题', '绿色主题', '蓝色主题']

    func pickColor(SelectColorParam: String): Unit {
        PromptAction.showToast(message: SelectColorParam)
        model.setBackgroundShadowColor(Color.WHITE)
        if (SelectColorParam == this.arr[0]) {
            model.setBackgroundColor(Color.BLACK)
        }
        if (SelectColorParam == this.arr[1]) {
            model.setBackgroundColor(Color(0xFFA500))
        }
        if (SelectColorParam == this.arr[2]) {
            model.setBackgroundColor(Color.RED)
        }
        if (SelectColorParam == this.arr[3]) {
            model.setBackgroundColor(Color.GREEN)
        }
        if (SelectColorParam == this.arr[4]) {
            model.setBackgroundColor(Color.BLUE)
        }
    }

    @Builder
    func testHeader() {
        WaterSwipe(model: initModel(), pullRefreshImage: @r(app.media.ic_loading))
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
