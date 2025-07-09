/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights reserved.
 */
package ohos_app_cangjie_entry.pages

internal import ohos.base.*
internal import ohos.component.*
internal import ohos.state_manage.*
import ohos.state_macro_manage.*
import refreshlayout.base.*
import std.time.*
import std.sync.Timer

/**
 * Created on 2024/8/22
 */
@Entry
@Component
class MaterialRefreshSample {
    @State
    var model: BaseModel = BaseModel()

    let arr: Array<ThemeParam> = [
        ThemeParam(1, "红色主题"),
        ThemeParam(2, "蓝色主题"),
        ThemeParam(3, "橙色主题"),
        ThemeParam(4, "橙色主题"),
        ThemeParam(5, "橙色主题"),
        ThemeParam(6, "橙色主题"),
        ThemeParam(7, "橙色主题"),
        ThemeParam(8, "橙色主题"),
        ThemeParam(9, "橙色主题"),
        ThemeParam(10, "橙色主题"),
        ThemeParam(11, "橙色主题"),
        ThemeParam(12, "橙色主题")
    ]

    func pickColor(selectColorParam: String): Unit {
        if (selectColorParam == this.arr[0].name) {
            this.model.setAccentColor(Color.RED)
        } else if (selectColorParam == this.arr[1].name) {
            this.model.setAccentColor(Color.GREEN)
        } else if (selectColorParam == this.arr[2].name) {
            this.model.setAccentColor(Color.BLUE)
        } else {
            this.model.setAccentColor(Color(0xFFA500))
        }
    }

    @Builder
    func testHeader() {
        MaterialHeaderLayout(model: initModel())
    }

    @Builder
    func card(item: String) {
        Row() {
            Button(item).fontSize(40).width(100.percent).height(100.percent).backgroundColor(0xCCCCCC).onClick(
                {
                event => pickColor(item)
            }).zIndex(3)
        }.width(100.percent).height(280.lpx).margin(10.lpx).backgroundColor(Color.WHITE).padding(20.lpx).alignItems(
            VerticalAlign.Top).border(width: 2.lpx, color: Color(0xaaaaaa), style: BorderStyle.Solid).zIndex(2)
    }

    @Builder
    func testMain() {
        Column() {
            ForEach(
                this.arr,
                itemGeneratorFunc: {
                    item: ThemeParam, idx: Int64 => this.card(item.name)
                }
            )
        }.width(100.percent).padding(20.lpx)
    }

    @Builder
    func testFooter() {
        Column() {
            MaterialFooterLayout(model: initModel())
        }.width(100.percent).padding(20.lpx)
    }

    func build() {
        Column() {
            BaseLayout(model: initModel(), header: testHeader, mainContent: testMain, footer: testFooter)
        }.backgroundColor(0xdddddd)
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
}

class ThemeParam {
    var index: Int64 = 0
    var name: String = ""

    init(index: Int64, name: String) {
        this.index = index
        this.name = name
    }
}
