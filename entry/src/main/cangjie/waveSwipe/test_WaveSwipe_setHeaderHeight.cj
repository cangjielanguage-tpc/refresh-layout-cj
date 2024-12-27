/**
 * Created on 2024/10/19
 */
package ohos_app_cangjie_entry.waveSwipe

import ohos.state_macro_manage.*
import ohos_app_cangjie_entry.*
import smartrefresh.toprefresh.*
import std.time.*
internal import ohos.prompt_action.PromptAction
import ohos.hilog.*;

@Entry
@Component
class TestWaveSwipeSetHeaderHeight {
    @State
    var refreshmodel: SmartRefreshModel = SmartRefreshModel()

    @State var pageTitle:String="WaveSwipe_setHeaderHeight"
    let arr:Array<CaseParamFloat64> = [
        CaseParamFloat64(0.0, "参数为 0"),
        CaseParamFloat64(-1000.00, "参数为  -1000.00"),
        CaseParamFloat64(1000.00, "参数为  1000.00"),
        CaseParamFloat64(None<Float64>, "参数为 默认值"),
        CaseParamFloat64(0.0, "参数为 0--填充"),
        CaseParamFloat64(-200.00, "参数为  -200.00--填充"),
        CaseParamFloat64(200.00, "参数为  200.00--填充"),
        CaseParamFloat64(None<Float64>, "参数为 默认值--填充")
    ]

    func pickColor(selectColorParam: String): Unit {
        //this.refreshmodel=SmartRefreshModel()
        //this.refreshmodel.setBackgroundShadowColor(Color.WHITE)
        var caseNum=-1
        for(index in 0..arr.size){
            if(selectColorParam.contains(this.arr[index].caseName)){
                caseNum=index
                break
            }
        }
        if(caseNum!=-1){
            match(this.arr[caseNum].getValue()){
                case Some(x) => this.refreshmodel.setHeaderHeight(x)
                case _ =>()
            }
            PromptAction.showToast(message: "${this.arr[caseNum].caseName}_设置完成")
        }else{
            PromptAction.showToast(message: "用例找不到")
        }
    }

    @Builder
    func testHeader() {
        WaveSwipe(model: refreshmodel)
    }

    @Builder
    func card(item: String) {
        Row() {
            Button(item).fontSize(12).width(100.percent).height(100.percent).backgroundColor(Color.BLUE).onClick(
                {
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
    }

    func build() {
        Column() {
            TextBuilder(this.pageTitle)
            SmartRefresh(model: refreshmodel, header: testHeader, mainContent: testMain, footer: testFooter)
        }.backgroundColor(0xdddddd)
    }
}
