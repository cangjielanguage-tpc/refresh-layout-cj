/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights reserved.
 */
package refreshlayout.fly

import ohos.state_macro_manage.*
import ohos.resource_manager.*

@Component
public class FlyRefreshHeader {
    @Link
    var model: SmartRefreshForFlyRefreshModel
    var pullRefreshImage1: AppResource = @r(app.media.bg1)
    var pullRefreshImage2: AppResource = @r(app.media.bg2)
    var pullRefreshImage3: AppResource = @r(app.media.bg3)
    var pullRefreshImage4: AppResource = @r(app.media.tree1)
    var pullRefreshImage5: AppResource = @r(app.media.tree2)
    var pullRefreshImage6: AppResource = @r(app.media.tree3)
    var pullRefreshImage7: AppResource = @r(app.media.tree4)
    var pullRefreshImage8: AppResource = @r(app.media.tree5)
    var multiple3: Float64 = 3.0

    protected override func aboutToAppear() {
        multiple3 = pxTovpRes()
    }

    func build() {
        Flex(FlexParams(direction: FlexDirection.Column, alignItems: ItemAlign.Center, justifyContent: FlexAlign.Start)) {
            Stack(Alignment.Bottom) {
                Image(pullRefreshImage1)
                    .width(100.percent)
                    .height(model.initAllHeaderHeight * 0.7)
                    .objectFit(ImageFit.Fill)
                Stack() {
                    Image(pullRefreshImage4)
                        .width(20)
                        .height(30)
                        .objectFit(ImageFit.Contain)
                        .translate(x: -37.0 * multiple3, y: (-13.0 - 0.05 * model.headerHeight) * multiple3)
                    Image(pullRefreshImage5)
                        .width(20)
                        .height(40)
                        .objectFit(ImageFit.Contain)
                        .translate(x: -30.0 * multiple3, y: (-16.0 - 0.065 * model.headerHeight) * multiple3)
                    Image(pullRefreshImage2)
                        .width(100.percent)
                        .height(100.percent)
                        .objectFit(ImageFit.Fill)
                }
                .width(100.percent)
                .height(model.initAllHeaderHeight * 0.5)
                Stack() {
                    Image(pullRefreshImage7)
                        .width(10)
                        .height(50)
                        .objectFit(ImageFit.Contain)
                        .translate(x: 30.0 * multiple3, y: (-14.0 - 0.05 * model.headerHeight) * multiple3)
                    Image(pullRefreshImage6)
                        .width(12)
                        .height(65)
                        .objectFit(ImageFit.Contain)
                        .translate(x: 21.0 * multiple3, y: (-14.0 - 0.05 * model.headerHeight) * multiple3)
                    Image(pullRefreshImage8)
                        .width(10)
                        .height(50)
                        .objectFit(ImageFit.Contain)
                        .translate(x: 15.0 * multiple3, y: (-14.0 - 0.05 * model.headerHeight) * multiple3)
                    Image(pullRefreshImage3)
                        .width(100.percent)
                        .height(100.percent)
                        .objectFit(ImageFit.Fill)
                }
                .width(100.percent)
                .height(model.initAllHeaderHeight * 0.3)
                FlyRefreshHeaderAircraft(modelParam: model)
            }
            .width(100.percent)
            .height(100.percent)
        }
        .backgroundColor(model.backgroundColor)
        .width(100.percent)
        .height(model.getInitAllHeaderHeight())
    }
}
