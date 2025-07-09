/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights reserved.
 */
package ohos_app_cangjie_entry.pages

import ohos.state_macro_manage.*
import refreshlayout.fly.*
import std.time.*
import std.sync.*
import ohos.resource_manager.__GenerateResource__
import ohos.concurrency.launch
import ohos.resource_manager.AppResource

@Entry
@Component
public class FlyRefreshStylePage {
    @State
    var model: SmartRefreshForFlyRefreshModel = SmartRefreshForFlyRefreshModel()
    @State
    var mDataSet: ObservedArrayList<ItemData> = ObservedArrayList<ItemData>()
    var pullRefreshImage9: AppResource = @r(app.media.ic_public_file)
    var pullRefreshImage10: AppResource = @r(app.media.ic_public_folder)
    var pullRefreshImage11: AppResource = @r(app.media.ic_public_folder)
    var pullRefreshImage12: AppResource = @r(app.media.ic_public_devices_phone)
    var pullRefreshImage1: AppResource = @r(app.media.bg1)
    var pullRefreshImage2: AppResource = @r(app.media.bg2)
    var pullRefreshImage3: AppResource = @r(app.media.bg3)
    var pullRefreshImage4: AppResource = @r(app.media.tree1)
    var pullRefreshImage5: AppResource = @r(app.media.tree2)
    var pullRefreshImage6: AppResource = @r(app.media.tree3)
    var pullRefreshImage7: AppResource = @r(app.media.tree4)
    var pullRefreshImage8: AppResource = @r(app.media.tree5)
    var index: Int64 = 10
    var i: Int64 = 10

    protected open func aboutToAppear() {
        model.setBackgroundColor(Color.WHITE).setNoInit(true)
        mDataSet.append(ItemData(i: 1.0, color: Color(0xFF76A9FC), icon: pullRefreshImage9, title: "Meeting Minutes", time: DateTime.now()))
        mDataSet.append(ItemData(i: 2.0, color: Color.GRAY, icon: pullRefreshImage10, title: "Meeting Minutes", time: DateTime.now()))
        mDataSet.append(ItemData(i: 3.0, color: Color.GRAY, icon: pullRefreshImage11, title: "Meeting Minutes", time: DateTime.now()))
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
                            Image(item.title).width(45).height(45)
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

    func initModel(): SmartRefreshForFlyRefreshModel {
        model.setNoInit(true)
        model.setTopCallback({
            callback =>
            // 模拟网络刷新
            Timer.once(5000 * Duration.millisecond) {
                // 网络刷新结束
                launch(
                    {
                        =>
                            mDataSet.append(ItemData(i:13.0, color: Color.BLUE, icon: pullRefreshImage12, title: "Meeting minutes", time: DateTime.now()))
                            callback()
                    }
                )
            }
        })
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

@Observed
public class ItemData {
    @Publish
    var i: Float64 = 0.0
    @Publish
    var color: Color = Color.RED
    @Publish
    var icon: AppResource = @r(app.media.ic_public_file)
    @Publish
    var title: String = ""
    @Publish
    var time: DateTime = DateTime.now()
}
