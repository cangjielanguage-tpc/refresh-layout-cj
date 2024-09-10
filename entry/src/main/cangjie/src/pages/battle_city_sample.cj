/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights resvered.
 */
package ohos_app_cangjie_entry.pages

internal import ohos.base.*
internal import ohos.component.*
internal import ohos.state_manage.*
import ohos.state_macro_manage.*
import smartrefresh.toprefresh.*
internal import cj_res_entry.app

/**
 * Created on 2024/8/22
 */
@Entry
@Component
class BattleCitySample {
    //    @State
    //    var model: SmartRefreshModel = SmartRefreshModel()

    var justifyContent: FlexAlign = FlexAlign.Start
    var alignContent: FlexAlign = FlexAlign.Start
    var alignItems: ItemAlign = ItemAlign.Auto

    let arr: Array<BattleCityThemeParam> = [
        BattleCityThemeParam(1, "默认主题", 0xffffff),
        BattleCityThemeParam(2, "蓝色主题", 0x2299ee),
        BattleCityThemeParam(3, "绿色主题", 0x99cc00),
        BattleCityThemeParam(4, "红色主题", 0xff4444),
        BattleCityThemeParam(5, "橙色主题", 0xffbb33),
        BattleCityThemeParam(6, "橙色主题", 0xffbb33),
        BattleCityThemeParam(7, "橙色主题", 0xffbb33),
        BattleCityThemeParam(8, "橙色主题", 0xffbb33),
        BattleCityThemeParam(9, "橙色主题", 0xffbb33),
        BattleCityThemeParam(10, "橙色主题", 0xffbb33),
        BattleCityThemeParam(11, "橙色主题", 0xffbb33)
    ]

    protected open func aboutToAppear() {
        //this.model.setBackgroundColor('#ffffff')
    }

    @Builder
    func testHeader() {
        //Text("hello world").fontSize(20).fontColor(Color.BLACK)
    }
    @Builder
    func testMain() {
        //{ direction: FlexDirection.Column, alignItems: ItemAlign.Start, justifyContent: FlexAlign.Start })
        //}        Flex(FlexParams(direction: FlexDirection.Column,wrap: FlexWrap.NoWrap,justifyContent:this.justifyContent alignItems:this.alignItems,alignContent:this.alignContent)) {
        //
        //        }

        Flex(
            FlexParams(direction: FlexDirection.Column, justifyContent: this.justifyContent, alignItems: this.alignItems,
            alignContent: this.alignContent)) {
            ForEach(
                this.arr,
                itemGeneratorFunc: {
                    item: BattleCityThemeParam, idx: Int64 => Flex(
                        FlexParams(direction: FlexDirection.Column, justifyContent: this.justifyContent,
                        alignItems: this.alignItems, alignContent: this.alignContent)) {
                        Text(item.name).fontSize(30).fontColor(0x282828).padding(left: 10, top: 10)

                        Text("更改为${item.name}颜色").fontSize(25).fontColor(0x8c8c8c).padding(left: 10, top: 5)

                        Text('').backgroundColor(0xececec).height(0.5).width(100.percent).margin(top: 10, bottom: 5)
                    }.onClick({
                        event =>
                    //this.model.setBackgroundColor(itemOther.color)
                    //this.model.autoRefresh()
                    })
                }
            )
        }.width(100.percent).backgroundColor(0xffffff)
    }

    @Builder
    func testFooter() {
    }

    func build() {
        Column() {
//            Flex() {
//            Stack(Alignment.Start) {
//              if (true) {
//                Row() {
//                  Image(@r(app.media.classicsRefreshing)).width(50).height(50)
//                    .rotate(
//                    x: 0.0,
//                    y: 0.0,
//                    z: 1.0,
//                    centerX: 50.percent,
//                    centerY: 50.percent,
//                    angle: 0.0
//                  )
//                }.margin(left:100)
//              } else {
//                Path() //圆的轨道
//                  .commands("classicsSimple.svgPath")
//                  .strokeWidth(5)
//                  .fillOpacity(0)
//                  .width(100)
//                  .height(200)
//                  .stroke(Color.RED)
//                  .margin(left: 50.0, top: 50.0)
//              }
//
//              Column() {
//                Row() {
//                  Text("刷新中")
//                    .fontSize(30)
//                    .height(50)
//                    .margin(top: 30, left :50)
//                    .fontColor(Color.BLUE)
//                }
//
//              }.width(70.percent).alignItems(HorizontalAlign.Center).margin(left:80.0, top : 90.0)
//            }.width(100.percent).height(100.percent)
//                }.backgroundColor(Color.GRAY).width(100.percent)
            Path().commands("M0 0 L0 500 L 500 500 L 500 0 Z").fill(Color.RED)
        }
    }
}

class BattleCityThemeParam {
    var index: Int64 = 0
    var name: String = ""
    var color: UInt32 = 0xffffff

    init(index: Int64, name: String, color: UInt32) {
        this.index = index
        this.name = name
        this.color = color
    }
}
