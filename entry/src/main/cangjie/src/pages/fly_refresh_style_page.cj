/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights reserved.
 */
package ohos_app_cangjie_entry.pages

import ohos.state_macro_manage.*
import smartrefresh.toprefresh.*
import std.time.*
import std.sync.*

@Entry
@Component
public class FlyRefreshStylePage {
    @State
    var model: SmartRefreshForFlyRefreshModel = SmartRefreshForFlyRefreshModel()
    @State
    var mDataSet: ObservedArrayList<ItemData> = ObservedArrayList<ItemData>()
    var pullRefreshImage9: CJResource = @r(app.media.ic_public_file)
    var pullRefreshImage10: CJResource = @r(app.media.ic_public_folder)
    var pullRefreshImage11: CJResource = @r(app.media.ic_public_folder)
    var pullRefreshImage12: CJResource = @r(app.media.ic_public_devices_phone)
    var pullRefreshImage1: CJResource = @r(app.media.bg1)
    var pullRefreshImage2: CJResource = @r(app.media.bg2)
    var pullRefreshImage3: CJResource = @r(app.media.bg3)
    var pullRefreshImage4: CJResource = @r(app.media.tree1)
    var pullRefreshImage5: CJResource = @r(app.media.tree2)
    var pullRefreshImage6: CJResource = @r(app.media.tree3)
    var pullRefreshImage7: CJResource = @r(app.media.tree4)
    var pullRefreshImage8: CJResource = @r(app.media.tree5)
    var index: Int64 = 10
    var i: Int64 = 10

    protected open func aboutToAppear() {
        model.setBackgroundColor(Color.WHITE).setNoInit(true)
        mDataSet.append(ItemData(1.0, Color(0xFF76A9FC), pullRefreshImage9, "Meeting Minutes", DateTime.now()))
        mDataSet.append(ItemData(2.0, Color.GRAY, pullRefreshImage10, "Meeting Minutes", DateTime.now()))
        mDataSet.append(ItemData(3.0, Color.GRAY, pullRefreshImage11, "Meeting Minutes", DateTime.now()))
        model.setRefreshCallback({
            =>
            Timer.once(3000 * Duration.millisecond) {
                index = index + 1
//                mDataSet.unshift(ItemData(index, Color(0xFFFFC970), pullRefreshImage12, "Meeting Minutes", DateTime.now()))
            }
        })
        i++
    }

    @Builder
    func header() {
        FlyRefreshHeader(model: model, pullRefreshImage1: pullRefreshImage1, pullRefreshImage2: pullRefreshImage2,
            pullRefreshImage3: pullRefreshImage3, pullRefreshImage4: pullRefreshImage4,
            pullRefreshImage5: pullRefreshImage5, pullRefreshImage6: pullRefreshImage6,
            pullRefreshImage7: pullRefreshImage7, pullRefreshImage8: pullRefreshImage8)
    }

    @Builder
    func mainContent() {
        Column() {
            ForEach(
                this.mDataSet,
                itemGeneratorFunc: {
                    item: ItemData, idx: Int64 => Row() {
                        Row() {
                            Image(item.icon).width(45).height(45)
                        }.backgroundColor(item.color).borderRadius(40).width(80).height(80).margin(15).justifyContent(
                            FlexAlign.Center)

                        Column(10) {
                            Text(item.title).fontSize(24)
                            Text(item.time.toString()).fontSize(22)
                        }.alignItems(HorizontalAlign.Start).layoutWeight(1)
                    }.backgroundColor(Color.WHITE)
                },
                keyGeneratorFunc: {
                    item: ItemData, idx: Int64 => item.i.toString()
                }
            )
        }.margin(top: 45).width(100.percent)
    }

    @Builder
    func footer() {
    }

    func build() {
        Column() {
            SmartRefreshForFlyRefresh(
                modelFly: model,
                header: header,
                mainContent: mainContent,
                footer: footer
            )
        }
    }
}

public class ItemData {
    var i: Float64
    var color: Color
    var icon: CJResource
    var title: String
    var time: DateTime

    init(i: Float64, color: Color, icon: CJResource, title: String, time: DateTime) {
        this.i = i
        this.color = color
        this.icon = icon
        this.title = title
        this.time = time
    }
}
