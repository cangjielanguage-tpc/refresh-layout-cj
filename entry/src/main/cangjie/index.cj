package ohos_app_cangjie_entry

import tpc.UIKit.*
import ohos.state_macro_manage.*
import ohos.state_manage.*
import ohos.hybrid_base.CJPageEntry
import ohos.hybrid_base.HybridComponentBase
import cj_res_entry.app
import std.time.*
import std.sync.*
import refreshlayout.beziercircle.*
import refreshlayout.bezierradar.*
import refreshlayout.utils.*
import refreshlayout.fly.*
import ohos.hilog.*

@HybridComponentEntry
@Component
class Index {
    @State
    var model: SmartRefreshForFlyRefreshModel = SmartRefreshForFlyRefreshModel()

    @State
    var mDataSet: ObservedArrayList<ItemData> = ObservedArrayList<ItemData>()

    var pullRefreshImage1: AppResource = @r(app.media.bg1)
    var pullRefreshImage2: AppResource = @r(app.media.bg2)
    var pullRefreshImage3: AppResource = @r(app.media.bg3)
    var pullRefreshImage4: AppResource = @r(app.media.tree1)
    var pullRefreshImage5: AppResource = @r(app.media.tree2)
    var pullRefreshImage6: AppResource = @r(app.media.tree3)
    var pullRefreshImage7: AppResource = @r(app.media.tree4)
    var pullRefreshImage8: AppResource = @r(app.media.tree5)
    var pullRefreshImage9: AppResource = @r(app.media.ic_public_file)
    var pullRefreshImage10: AppResource = @r(app.media.ic_public_folder)
    var pullRefreshImage11: AppResource = @r(app.media.ic_public_folder)
    var pullRefreshImage12: AppResource = @r(app.media.ic_public_devices_phone)

    protected override func aboutToAppear() {
        model.setBackgroundColor(Color.WHITE).setNoInit(true)
        mDataSet.append(
            ItemData(i: 1.0, color: Color(0xFF76A9FC), icon: pullRefreshImage9, title: "Meeting Minutes",
                time: DateTime.now()))
        mDataSet.append(
            ItemData(i: 2.0, color: Color.GRAY, icon: pullRefreshImage10, title: "Meeting Minutes", time: DateTime.now()
            ))
        mDataSet.append(
            ItemData(i: 3.0, color: Color.GRAY, icon: pullRefreshImage11, title: "Meeting Minutes", time: DateTime.now()
            ))
        mDataSet.append(
            ItemData(i: 4.0, color: Color.BLACK, icon: pullRefreshImage9, title: "Meeting Minutes", time: DateTime.now()
            ))
        mDataSet.append(
            ItemData(i: 5.0, color: Color.BLUE, icon: pullRefreshImage10, title: "Meeting Minutes", time: DateTime.now())
        )
        mDataSet.append(
            ItemData(i: 6.0, color: Color.GREEN, icon: pullRefreshImage11, title: "Meeting Minutes", time: DateTime.now()
            ))
        mDataSet.append(
            ItemData(i: 7.0, color: Color.RED, icon: pullRefreshImage12, title: "Meeting Minutes", time: DateTime.now()))
        mDataSet.append(
            ItemData(i: 8.0, color: Color.GRAY, icon: pullRefreshImage11, title: "Meeting Minutes", time: DateTime.now())
        )
        mDataSet.append(
            ItemData(i: 9.0, color: Color.RED, icon: pullRefreshImage10, title: "Meeting Minutes", time: DateTime.now()))
        mDataSet.append(
            ItemData(i: 10.0, color: Color.GRAY, icon: pullRefreshImage11, title: "Meeting Minutes", time: DateTime.now()
            ))
//        mDataSet.append(
//            ItemData(i: 11.0, color: Color.GREEN, icon: pullRefreshImage9, title: "Meeting Minutes",
//                time: DateTime.now()))
//        mDataSet.append(
//            ItemData(i: 12.0, color: Color.BLUE, icon: pullRefreshImage12, title: "Meeting Minutes",
//                time: DateTime.now()))
    }

    @Builder
    func header() {
        FlyRefreshHeader(model: initModel(), pullRefreshImage1: pullRefreshImage1, pullRefreshImage2: pullRefreshImage2,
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
                            Image(item.icon)
                                .width(45)
                                .height(45)
                        }
                        .backgroundColor(item.color)
                        .borderRadius(40)
                        .width(80)
                        .height(80)
                        .margin(15)
                        .justifyContent(FlexAlign.Center)
                        Column(10) {
                            Text(item.title)
                                .fontSize(24)
                            Text(item.time.toString())
                                .fontSize(22)
                        }
                        .alignItems(HorizontalAlign.Start)
                        .layoutWeight(1)
                    }
                    .backgroundColor(Color.WHITE)
                }
            )
        }
        .margin(top: 45)
        .width(100.percent)
    }

    @Builder
    func footer() {
    }

    func build() {
        Column() {
            SmartRefreshForFlyRefresh(modelFly: initModel(), header: header, mainContent: mainContent, footer: footer)
        }
    }

    func initModel(): SmartRefreshForFlyRefreshModel {
        model.setNoInit(true)
        model.setTopCallback(
            {
                callback =>
                // 模拟网络刷新
                Hilog.info(0x0000, "BezierCircle 2", "------callback")
                Timer.once(5000 * Duration.millisecond) {
                    // 网络刷新结束
                    Hilog.info(0x0000, "BezierCircle 2", "------append")
                    launch({
                        =>
                        mDataSet.append(
                            ItemData(i: 13.0, color: Color.BLUE, icon: pullRefreshImage12, title: "Meeting Minutes",
                                time: DateTime.now()))
                        callback()
                    })
                }
            }
        )
        model.setBackgroundShadowColor(Color(0x33AAFF))
        model.setBackgroundColor(Color(0x33AAFF))
        return model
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
