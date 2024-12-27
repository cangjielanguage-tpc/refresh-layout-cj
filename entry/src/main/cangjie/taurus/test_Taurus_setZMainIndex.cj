/**
 * Created on 2024/10/19
 */
package ohos_app_cangjie_entry.taurus

import ohos.state_macro_manage.*
import ohos_app_cangjie_entry.*
import smartrefresh.toprefresh.*
import std.time.*
internal import ohos.prompt_action.PromptAction
internal import ohos.resource_manager.*

@Entry
@Component
class TestTaurusSetZMainIndex {
    @State
    var taurusModel: SmartRefreshForTaurusModel = SmartRefreshForTaurusModel()

    @State var pageTitle:String="Taurus_setZMainIndex"
    let arr:Array<CaseParamFloat64> = [
        CaseParamFloat64(1000.0, "参数为 1000.0"),
        CaseParamFloat64(0.0, "参数为 0.0"),
        CaseParamFloat64(None<Float64>, "参数为 默认值")
    ]

    func pickColor(selectColorParam: String): Unit {
        //this.taurusModel=SmartRefreshForTaurusModel()
        this.taurusModel.setTitleName("冲上云霄")
        this.taurusModel.setAccentColor(Color.RED)
        var caseNum=-1
        for(index in 0..arr.size){
            if(selectColorParam.contains(this.arr[index].caseName)){
                caseNum=index
            }
        }
        match(this.arr[caseNum].getValue()){
            case Some(x) =>this.taurusModel.setZMainIndex(Int32(x))
            case None =>()
        }
        PromptAction.showToast(message: "${this.arr[caseNum].caseName}设置完成")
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
                    item: CaseParamFloat64, idx: Int64 => this.card("${idx}_${item.caseName}")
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
