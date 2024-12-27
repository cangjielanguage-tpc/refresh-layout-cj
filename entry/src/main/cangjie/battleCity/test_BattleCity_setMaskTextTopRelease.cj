/**
 * Created on 2024/10/19
 */
package ohos_app_cangjie_entry.battleCity

import ohos.state_macro_manage.*
import ohos_app_cangjie_entry.*
import smartrefresh.toprefresh.*
import std.time.*
internal import ohos.prompt_action.PromptAction
internal import ohos.resource_manager.*

@Entry
@Component
class TestBattleCitySetMaskTextTopRelease {
    @State
    var model: SmartRefreshForGameModel = SmartRefreshForGameModel()

    @State var pageTitle:String="BattleCity_setMaskTextTopRelease"
    let arr:Array<CaseParamString> = [
        CaseParamString("测试_MaskTextTopRelease", "参数为 测试_MaskTextTopRelease"),
        CaseParamString("测试_TopRelease", "参数为 测试_TopRelease"),
        CaseParamString("", "参数为 "),
        CaseParamString(None<String>, "参数为 默认值")
    ]

    func pickColor(selectColorParam: String): Unit {
        //this.model=SmartRefreshForGameModel()
        var caseNum=-1
        for(index in 0..arr.size){
            if(selectColorParam.contains(this.arr[index].caseName)){
                caseNum=index
            }
        }
        match(this.arr[caseNum].getValue()){
            case Some(x) =>this.model.setMaskTextTopRelease(x)
            case None =>()
        }
        PromptAction.showToast(message: "${this.arr[caseNum].caseName}设置完成")
    }

    @Builder
    func card(item: String) {
        Row() {
            Button(item).fontSize(12).width(100.percent).height(100.percent).backgroundColor(Color.BLUE)
                .onClick({
                    event => pickColor(item)
                })
        }.width(100.percent)
        .height(280.lpx)
        .margin(10.lpx)
        .backgroundColor(Color.WHITE)
        .padding(20.lpx)
        .alignItems(VerticalAlign.Top)
        .border(width: 2.lpx, color: Color(0xaaaaaa), style: BorderStyle.Solid)
    }

    @Builder
    func testHeader() {
        BattleCity(model: model, pullRefreshImage1: @r(app.media.plan_diren_b), pullRefreshImage2: @r(app.media.zidan_b),
            pullRefreshImage3: @r(app.media.plan_me_b))
    }

    @Builder
    func testMain() {
        Column() {
            ForEach(
                this.arr,
                itemGeneratorFunc: {
                    item: CaseParamString, idx: Int64 => this.card("${idx}_${item.caseName}")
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
            SmartRefreshForGame(modelGame: model, header: testHeader, mainContent: testMain, footer: testFooter)
        }
    }
}
