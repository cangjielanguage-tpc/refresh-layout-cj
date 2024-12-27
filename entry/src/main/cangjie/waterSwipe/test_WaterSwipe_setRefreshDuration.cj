/**
 * Created on 2024/10/19
 */
package ohos_app_cangjie_entry.waterSwipe

import ohos.state_macro_manage.*
import ohos_app_cangjie_entry.*
import smartrefresh.toprefresh.*
import std.time.*
import std.math.*
internal import ohos.prompt_action.PromptAction
import ohos.hilog.*;

@Entry
@Component
class TestWaterSwipeSetRefreshDuration {
    @State
    var refreshmodel: SmartRefreshModel = SmartRefreshModel()

    @State var pageTitle:String="WaterSwipe_setRefreshDuration"
    
    let arr:Array<CaseParamInt64> = [
        CaseParamInt64(0, "参数为 0"),//刷新态持续时间
        CaseParamInt64(Int64.Min, "参数为  Int64.Min"),
        CaseParamInt64(Int64.Max, "参数为  Int64.Max"),
        CaseParamInt64(None<Int64>, "参数为  不设置")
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
                case Some(x) => this.refreshmodel.setRefreshDuration(x*Duration.millisecond)
                case _ =>()
            }
            PromptAction.showToast(message: "${this.arr[caseNum].caseName}_设置完成")
        }else{
            PromptAction.showToast(message: "用例找不到")
        }
    }

    @Builder
    func testHeader() {
        WaterSwipe(model: refreshmodel, pullRefreshImage: @r(app.media.ic_loading))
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
                    item: CaseParamInt64, idx: Int64 => this.card("${idx}_${item.caseName}")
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