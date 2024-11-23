/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights reserved.
 */
package ohos_app_cangjie_entry.pages

internal import ohos.base.*
internal import ohos.component.*
internal import ohos.state_manage.*
import ohos.state_macro_manage.*
import smartrefresh.toprefresh.*
import std.time.*
import smartrefresh.bottomrefresh.*

/**
 * Created on 2024/8/22
 */
@Entry
@Component
class MaterialRefreshSample {
    @State
    var model: SmartRefreshModel = SmartRefreshModel()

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
            this.model.setRefreshDuration(-100 * Duration.millisecond)
        } else {
            this.model.setAccentColor(Color(0xFFA500))
        }
    }

    @Builder
    func testHeader() {
        Material(model: model)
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
                    item: ThemeParam, idx: Int64 => this.card(item.name)
                }
            )
        }.width(100.percent).padding(20.lpx)
    }

    @Builder
    func testFooter() {
        Column() {
            MaterialBottom(model: model)
        }.width(100.percent).padding(20.lpx)
    }

    func build() {
        Column() {
            SmartRefresh(model: model, header: testHeader, mainContent: testMain, footer: testFooter)
        }.backgroundColor(0xdddddd)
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
