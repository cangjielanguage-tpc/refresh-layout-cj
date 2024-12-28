/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights reserved.
 */
package ohos_app_cangjie_entry.pages

import ohos.state_macro_manage.*
import smartrefresh.toprefresh.*
import smartrefresh.bottomrefresh.*

@Entry
@Component
public class PhoenixSample {
    @State
    var model: SmartRefreshForTaurusModel = SmartRefreshForTaurusModel()
    let arr: Array<PhoenixArrParam> = [
        PhoenixArrParam(11, '折叠', 1),
        PhoenixArrParam(22, '展开', 2),
        PhoenixArrParam(33, '红色主题', 0xff4444),
        PhoenixArrParam(44, '绿色主题', 0x99cc00),
        PhoenixArrParam(55, '蓝色主题', 0x2299ee),
        PhoenixArrParam(66, '橙色主题', 0xffbb33)
    ]

    var arrNumberOfCycles: Array<Int64> = [1,2,3,4,5,6]

    protected open func aboutToAppear() {
        model.setBackgroundColor(Color(0xffbb33))
        model.setExpand(true)
        model.setTitleName('冲上云霄')
        arrNumberOfCycles = arrNumberOfCycles
    }

    @Builder
    func testHeader() {
        Phoenix(model: model, pullRefreshImage1: @r(app.media.cloud), pullRefreshImage2: @r(app.media.sun),
            pullRefreshImage3: @r(app.media.city))
    }

    func textValue(color: UInt32, name: String) {
        var value: String = ""
        if (color == 1) {
        	value = '折叠AppBarLayout，变成正常的列表页面'
        } else if (color == 2) {
            value = '展开AppBarLayout，变成可伸展头部的页面'
        } else {
            value = "更改为${name}颜色"
        }
        return value
    }

    @Builder
    func testMain() {
        Flex(FlexParams(direction: FlexDirection.Column, alignItems: ItemAlign.Start, justifyContent: FlexAlign.Start)) {
            ForEach(
                arr,
                itemGeneratorFunc: {
                    itemOther: PhoenixArrParam, idx: Int64 =>
                        Flex(FlexParams(direction: FlexDirection.Column, alignItems: ItemAlign.Start, justifyContent: FlexAlign.Start)) {
                            Text(itemOther.name).fontSize(30).fontColor(0x282828).padding(left: 10, top: 10)
                            Text(textValue(itemOther.color, itemOther.name)).fontSize(25).fontColor(0x8c8c8c).padding(left: 10, top: 5)
                            Text('').backgroundColor(0xececec).height(0.5).width(100.percent).margin(top: 10, bottom: 5)
                        }.onClick({
                            e =>
                                if (itemOther.color == 1) {
                                	model.setExpand(false)
                                } else if (itemOther.color == 2) {
                                    model.setExpand(true)
                                } else {
                                    model.setBackgroundColor(Color(itemOther.color))
                                }
                        })
                },
                keyGeneratorFunc: {
                    item: PhoenixArrParam, idx: Int64 => item.index.toString()
                }
            )
            ForEach(
                arrNumberOfCycles,
                itemGeneratorFunc: {
                    itemOther: Int64, idx: Int64 =>
                        Flex(FlexParams(direction: FlexDirection.Column, alignItems: ItemAlign.Start, justifyContent: FlexAlign.Start)) {
                            Text("橙色主题").fontSize(30).fontColor(0x282828).padding(left: 10, top: 10)
                            Text('更改为橙色主题颜色').fontSize(25).fontColor(0x8c8c8c).padding(left: 10, top: 5)
                            Text('').backgroundColor(0xececec).height(0.5).width(100.percent).margin(top: 10, bottom: 5)
                        }.onClick({
                            e =>
                                model.setBackgroundColor(Color(0xffbb33))
                        })
                },
                keyGeneratorFunc: {
                    item: Int64, idx: Int64 => item.toString()
                }
            )
        }
        .width(100.percent)
        .backgroundColor(Color(0xffffff))
    }

    @Builder
    func testFooter() {
        Column() {
            PhoenixBottomRefresh(model: model, pullRefreshImage1: @r(app.media.cloud), pullRefreshImage2: @r(app.media.sun),
            pullRefreshImage3: @r(app.media.city))
        }
        .width(100.percent)
    }

    func build() {
        Column() {
            SmartRefreshForTaurus(
                model: model,
                header: testHeader,
                mainContent: testMain,
                footer: testFooter
            )
        }
        .backgroundColor(Color(0xdddddd))
    }
}

class PhoenixArrParam {
    var index:Int64 = 0;
    var name:String = "";
    var color:UInt32 = 0;

    init(index: Int64, name: String, color: UInt32) {
        this.index = index
        this.name = name
        this.color = color
    }
}