/**
 * Created on 2024/10/19
 */
package ohos_app_cangjie_entry.fly


import ohos.state_macro_manage.*
import ohos_app_cangjie_entry.*
import smartrefresh.toprefresh.*
import std.time.*
internal import ohos.prompt_action.PromptAction

@Entry
@Component
class TestFlySetRefreshBottomCallback {
    @State
    var flyModel: SmartRefreshForFlyRefreshModel = SmartRefreshForFlyRefreshModel()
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
    @State var pageTitle:String="Fly_setRefreshBottomCallback"
    let arr:Array<CaseParamCallBack> = [
        CaseParamCallBack(setCallbackForRefreshBottom, "回调为出现toast"),
        CaseParamCallBack(None<()->Unit>, "参数为 默认值")
    ]

    func pickColor(selectColorParam: String): Unit {
        //this.flyModel = SmartRefreshForFlyRefreshModel()
        var caseNum=-1
        for(index in 0..arr.size){
            if(selectColorParam.contains(this.arr[index].caseName)){
                caseNum=index
            }
        }
        match(this.arr[caseNum].getValue()){
            case Some(x) => this.flyModel.setRefreshBottomCallback(x)
            case None =>()
        }
        PromptAction.showToast(message: "${this.arr[caseNum].caseName}设置完成")
    }

    @Builder
    func testHeader() {
        FlyRefreshHeader(model: flyModel, pullRefreshImage1: pullRefreshImage1, pullRefreshImage2: pullRefreshImage2,
            pullRefreshImage3: pullRefreshImage3, pullRefreshImage4: pullRefreshImage4,
            pullRefreshImage5: pullRefreshImage5, pullRefreshImage6: pullRefreshImage6,
            pullRefreshImage7: pullRefreshImage7, pullRefreshImage8: pullRefreshImage8)
    }

    @Builder
    func card(item: String) {
        Row() {
            Button(item).fontSize(12).width(100.percent).height(100.percent).backgroundColor(Color.BLUE)
                .onClick({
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
                    item: CaseParamCallBack, idx: Int64 => this.card("${idx}_${item.caseName}")
                }
            )
        }.width(100.percent).padding(20.lpx)
    }

    @Builder
    func testFooter() {
    }

    func build() {
        Column() {
            TextBuilder(this.pageTitle)
            SmartRefreshForFlyRefresh(modelFly: flyModel, header: testHeader, mainContent: testMain, footer: testFooter)
        }.backgroundColor(0xdddddd)
    }
}
public func setCallbackForRefreshBottom():Unit{
    PromptAction.showToast(message: "RefreshBottomCallback 已调用")
}

