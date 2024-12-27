/**
 * Created on 2024/10/19
 */
package ohos_app_cangjie_entry.taurus

import ohos.state_macro_manage.*
import ohos_app_cangjie_entry.*
import smartrefresh.toprefresh.*
import std.time.*
import std.math.*
internal import ohos.prompt_action.PromptAction
import ohos.hilog.*;

@Entry
@Component
class TestTaurusSetRefreshDuration {
    @State
    var taurusModel: SmartRefreshForTaurusModel = SmartRefreshForTaurusModel()

    @State var pageTitle:String="Taurus_setRefreshDuration"
    let arr:Array<CaseParamInt64> = [
        CaseParamInt64(0, "refreshDuration为0"),//刷新态持续时间
        CaseParamInt64(Int64.Min, "refreshDuration为 Int64.Min"),
        CaseParamInt64(Int64.Max, "refreshDuration为 Int64.Max"),
        CaseParamInt64(None<Int64>, "refreshDuration为 不设置")
    ]

    func pickColor(selectColorParam: String): Unit {
        //this.taurusModel=SmartRefreshForTaurusModel()
        //this.refreshmodel.setBackgroundShadowColor(Color.WHITE)
        var caseNum=-1
        for(index in 0..arr.size){
            if(selectColorParam.contains(this.arr[index].caseName)){
                caseNum=index
                break
            }
        }
        match(this.arr[caseNum].getValue()){
            case Some(x) => this.taurusModel.setRefreshDuration(x*Duration.millisecond)
            case _ =>()
        }
        PromptAction.showToast(message: "${this.arr[caseNum].caseName}_设置完成")
    }

    @Builder
    func testHeader() {
        Taurus(model: taurusModel)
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
                    item: CaseParamInt64, idx: Int64 => this.card("${idx}_${item.caseName}")
                }
            )
        }.width(100.percent).padding(20.lpx)
    }

    @Builder
    func testFooter() {
        Column() {
            TaurusBottomRefresh(model: taurusModel)
        }
        .width(100.percent)
    }

    func build() {
        Column() {
            TextBuilder(this.pageTitle)
            SmartRefreshForTaurus(model: taurusModel, header: testHeader, mainContent: testMain, footer: testFooter)
        }.backgroundColor(0xdddddd)
    }
}