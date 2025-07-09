/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights reserved.
 */
package ohos_app_cangjie_entry.pages


import ohos.state_macro_manage.*
import refreshlayout.delivery.*
import std.time.*
import std.sync.Timer

@Entry
@Component
public class DeliverySample {
    let theme: Array<DeliveryThemeParam> = [
        DeliveryThemeParam("默认主题颜色", "更改为默认主题颜色", [Color(0xff4169E1), Color(0xff6ea9ff)], Color(0xff283645)),
        DeliveryThemeParam("橙色主题颜色", "更改为橙色主题颜色", [Color(0xffffe4b5), Color(0xfffffafa)], Color(0xffffbb33)),
        DeliveryThemeParam("红色主题颜色", "更改为红色主题颜色", [Color(0xfff08080), Color(0xfffffafa)], Color(0xffff4444)),
        DeliveryThemeParam("绿色主题颜色", "更改为绿色主题颜色", [Color(0xff90ee90), Color(0xfffffafa)], Color(0xff99cc00)),
        DeliveryThemeParam("蓝色主题颜色", "更改为蓝色主题颜色", [Color(0xffafeeee), Color(0xfffffafa)], Color(0xff33aaff))
    ]
    var arr: Array<DeliveryArrParam> = [
        DeliveryArrParam(0, "默认主题"),
        DeliveryArrParam(1, "橙色主题"),
        DeliveryArrParam(2, "红色主题"),
        DeliveryArrParam(3, "绿色主题"),
        DeliveryArrParam(4, "蓝色主题")
    ]
    @State
    var modelDelivery: SmartRefreshForDeliverySampleModel = SmartRefreshForDeliverySampleModel()
    var indnx: Int64 = 0

    protected open func aboutToAppear() {
        modelDelivery.setZMainIndex(999)
        modelDelivery.setBackgroundColor(Color(0xdddddd))
        modelDelivery.setHeaderDataCallback({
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
    func deliveryHeader() {
        Delivery(model: modelDelivery)
    }

    @Builder
    func card(index: Int64) {
        Row() {
            Flex() {
            }.backgroundColor(theme[index % theme.size].backgroundColor).height(240.lpx).width(240.lpx)
            Column() {
                Text("${theme[index % theme.size].text}").fontSize(30)
                Text("${theme[index % theme.size].label}").fontSize(20).fontColor(Color.GRAY)
            }
            .alignItems(HorizontalAlign.Start).margin(10.lpx)
        }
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
        .onClick({evt =>
            modelDelivery.setBackgroundShadowColor(theme[index % theme.size].backgroundColor)
        })
    }

    @Builder
    func deliveryMain() {
        Column() {
            ForEach(
                this.arr,
                itemGeneratorFunc: {
                    item: DeliveryArrParam, idx: Int64 =>
                        card(item.index)
                },
                keyGeneratorFunc: {
                    item: DeliveryArrParam, idx: Int64 => item.index.toString()
                }
            )
        }.width(100.percent).padding(20.lpx)
    }

    @Builder
    func deliveryFooter() {

    }

    func build() {
        Column() {
            SmartRefreshForDeliverySample(
                modelDelivery: modelDelivery,
                header: deliveryHeader,
                mainContent: deliveryMain,
                footer: deliveryFooter
                )
        }
    }
}

public class DeliveryArrParam {
    var index: Int64 = 0
    var content: String = ""

    init(index: Int64, content: String) {
        this.index = index
        this.content = content
    }
}

public class DeliveryThemeParam {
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