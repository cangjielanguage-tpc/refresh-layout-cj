/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights reserved.
 */
package ohos_app_cangjie_entry.pages

import ohos.state_macro_manage.*
import refreshlayout.dropbox.*
import std.time.*
import std.sync.Timer

@Entry
@Component
public class DropBoxSample {
    let theme: Array<DropBoxThemeParam> = [
        DropBoxThemeParam("默认主题颜色", "更改为默认主题颜色", [Color(0xff4169E1), Color(0xff6ea9ff)], Color(0xff283645)),
        DropBoxThemeParam("橙色主题颜色", "更改为橙色主题颜色", [Color(0xffffe4b5), Color(0xfffffafa)], Color(0xffffbb33)),
        DropBoxThemeParam("红色主题颜色", "更改为红色主题颜色", [Color(0xfff08080), Color(0xfffffafa)], Color(0xffff4444)),
        DropBoxThemeParam("绿色主题颜色", "更改为绿色主题颜色", [Color(0xff90ee90), Color(0xfffffafa)], Color(0xff99cc00)),
        DropBoxThemeParam("蓝色主题颜色", "更改为蓝色主题颜色", [Color(0xffafeeee), Color(0xfffffafa)], Color(0xff33aaff))
    ]
    var arr: Array<DropBoxArrParam> = [
        DropBoxArrParam(0, "内容不偏移"),
        DropBoxArrParam(1, "内容跟随偏移"),
        DropBoxArrParam(2, "默认主题"),
        DropBoxArrParam(3, "橙色主题"),
        DropBoxArrParam(4, "红色主题"),
        DropBoxArrParam(5, "绿色主题"),
        DropBoxArrParam(6, "蓝色主题")
    ]
    @State
    var model: SmartRefreshForDropBoxModel = SmartRefreshForDropBoxModel()
    var boxColor: Array<Color> = [Color(0xff6ea9ff), Color(0xff6ea9ff)]
    var alignItems: ItemAlign = ItemAlign.Auto
    var indnx: Int64 = 0

    protected open func aboutToAppear() {
        model.setBackgroundColor(Color(0xff283645))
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
        indnx++
    }

    @Builder
    func dropBoxHeader() {
        DropBox(model: model, boxColor:boxColor)
    }

    @Builder
    func card(i: Int64) {
        Row() {
            Flex() {
            }.backgroundColor(theme[i % theme.size].backgroundColor).height(240.lpx).width(240.lpx)
            Column() {
                Text("${theme[i % theme.size].text}").fontSize(30)
                Text("${theme[i % theme.size].label}").fontSize(20).fontColor(Color.GRAY)
            }
            .alignItems(HorizontalAlign.Start).margin(10.lpx)
        }
        .onClick({evt =>
            boxColor = theme[i % theme.size].boxColor
            model.setBackgroundColor(theme[i % theme.size].backgroundColor)
        })
        .width(100.percent)
        .height(280.lpx)
        .margin(10.lpx)
        .backgroundColor(Color.WHITE)
        .padding(20.lpx)
        .alignItems(VerticalAlign.Top)
        .border(
            width: 2.lpx,
            color: Color(0xaaaaaa),
            style: BorderStyle.Solid
        )
    }

    @Builder
    func dropBoxMain() {
        Column() {
            ForEach(
                this.arr,
                itemGeneratorFunc: {
                    item: DropBoxArrParam, idx: Int64 =>
                        card(item.index)
                },
                keyGeneratorFunc: {
                    item: DropBoxArrParam, idx: Int64 => item.index.toString()
                }
            )
        }
    }

    @Builder
    func dropBoxFooter() {
        Column() {
            DropBoxBottomRefresh(model: model, boxColor: boxColor)
        }.width(100.percent).padding(20.lpx)
    }

    func build() {
        Column() {
            SmartRefreshForDropBox(
                modelDropBox: model,
                header: dropBoxHeader,
                mainContent: dropBoxMain,
                footer: dropBoxFooter
                )
        }
    }
}

public class DropBoxArrParam {
    var index: Int64 = 0
    var content: String = ""

    init(index: Int64, content: String) {
        this.index = index
        this.content = content
    }
}

public class DropBoxThemeParam {
    var text: String = ""
    var label: String = ""
    var boxColor: Array<Color> = []
    var backgroundColor: Color = Color(0)

    init(text: String, label: String, boxColor: Array<Color>, backgroundColor: Color) {
        this.text = text
        this.label = label
        this.boxColor = boxColor
        this.backgroundColor = backgroundColor
    }
}