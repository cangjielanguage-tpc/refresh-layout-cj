/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights reserved.
 */
package ohos_app_cangjie_entry.pages

import ohos.state_macro_manage.*
import refreshlayout.base.*

@Component
public class ClassicsSample {
    @State
    var model: BaseModel = BaseModel()
//    var model: ClassicsMainModel = ClassicsMainModel()
    var arr: Array<String> = ['显示时间-刷新开始', '隐藏时间-刷新结束', '默认主题', '橙色主题', '红色主题', '绿色主题', '蓝色主题']

    func pickColor(selectColorParam: String): Unit {
        if (selectColorParam == this.arr[0]) {
            model.setTimeShowState(true)
            PromptAction.showToast(message: "ShowState:true")
        }
        if (selectColorParam == this.arr[1]) {
            model.setTimeShowState(false)
            PromptAction.showToast(message: "ShowState:false")
        }
        if (selectColorParam == this.arr[2]) {
            model.setBackgroundShadowColor(Color.GRAY)
            model.setBackgroundColor(Color.BLACK)
        }
        if (selectColorParam == this.arr[3]) {
            model.setBackgroundShadowColor(Color(0xFFA500))
            this.model.setBackgroundColor(Color.WHITE)
        }
        if (selectColorParam == this.arr[4]) {
            this.model.setBackgroundShadowColor(Color.RED)
            this.model.setBackgroundColor(Color.WHITE)
        }
        if (selectColorParam == this.arr[5]) {
            this.model.setBackgroundShadowColor(Color.GREEN)
            this.model.setBackgroundColor(Color.WHITE)
        }
        if (selectColorParam == this.arr[6]) {
            this.model.setBackgroundShadowColor(Color.BLUE)
            this.model.setBackgroundColor(Color.WHITE)
        }
    }

    @Builder
    func testHeader() {
//        ClassicsTopLayout(model: model, pullRefreshImage: @r(app.media.classicsRefreshing))
        ClassicsHeaderLayout(model: initModel(), pullRefreshImage: @r(app.media.classicsRefreshing))
    }

    @Builder
    func card(item: String) {
        Row() {
            Button(item)
                .width(100.percent)
                .height(100)
                .backgroundColor(0xCCCCCC)
                .onClick({
                    event => pickColor(item)
                })
        }.width(100.percent)
        .margin(10.lpx)
        .backgroundColor(Color.WHITE)
        .padding(10.lpx)
        .alignItems(VerticalAlign.Top)
        .border(width: 2.lpx, color: Color(0xaaaaaa), style: BorderStyle.Solid)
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
            ClassicsFooterLayout(model: initModel())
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
//            Button("界面跳转测试").onClick {
//                =>
//                    // NavPathInfo(name: String, param: String, onPop: (Class-PopInfo) -> Unit, isEntry: Bool = false)
//                    pageInfo.pushPath(NavPathInfo(name: "BezierRadarSample", param: "跳转传递String类型参数"))
//            }

            Column() {
//                ClassicsMainLayout(model: model, header: testHeader, mainContent: testMain, footer: testFooter)
                BaseLayout(model: initModel(), header: testHeader, mainContent: testMain, footer: testFooter)
            }.backgroundColor(0xdddddd)
        }.onReady({
            context => pageInfo = context.pathStack
        }).onBackPressed({
            => false
        })
    }
}
