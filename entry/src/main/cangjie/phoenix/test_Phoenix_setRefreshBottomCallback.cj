/**
 * Created on 2024/10/19
 */
package ohos_app_cangjie_entry.phoenix


import ohos.state_macro_manage.*
import ohos_app_cangjie_entry.*
import smartrefresh.toprefresh.*
import std.time.*
//import ohos.prompt_action.PromptAction

@Entry
@Component
class TestPhoenixSetRefreshBottomCallback {
    @State
    var phoenixModel: SmartRefreshForTaurusModel = SmartRefreshForTaurusModel()

    @State var pageTitle:String="Phoenix_setRefreshBottomCallback"
    let arr:Array<CaseParamCallBack> = [
        CaseParamCallBack(setCallbackForRefreshBottom, "回调为出现toast"),
        CaseParamCallBack(None<()->Unit>, "参数为 默认值")
    ]

    func pickColor(selectColorParam: String): Unit {
        //this.phoenixModel=SmartRefreshForTaurusModel()
        var caseNum=-1
        for(index in 0..arr.size){
            if(selectColorParam.contains(this.arr[index].caseName)){
                caseNum=index
            }
        }
        match(this.arr[caseNum].getValue()){
            case Some(x) => this.phoenixModel.setRefreshBottomCallback(x)
            case None =>()
        }
        PromptAction.showToast(message: "${this.arr[caseNum].caseName}设置完成")
    }

    @Builder
    func testHeader() {
        Phoenix(model: phoenixModel)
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
        Column() {
            PhoenixBottomRefresh(model: phoenixModel, pullRefreshImage1: @r(app.media.cloud), pullRefreshImage2: @r(app.media.sun),
            pullRefreshImage3: @r(app.media.city))
        }
        .width(100.percent)
    }

    func build() {
        Column() {
            TextBuilder(this.pageTitle)
            SmartRefreshForTaurus(model: phoenixModel, header: testHeader, mainContent: testMain, footer: testFooter)
        }.backgroundColor(0xdddddd)
    }
}
public func setCallbackForRefreshBottom():Unit{
    PromptAction.showToast(message: "RefreshBottomCallback 已调用")
}

