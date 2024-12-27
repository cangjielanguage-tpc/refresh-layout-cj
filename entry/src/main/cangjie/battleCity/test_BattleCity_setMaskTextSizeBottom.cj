/**
 * Created on 2024/10/19
 */
package ohos_app_cangjie_entry.battleCity

import ohos.state_macro_manage.*
import ohos_app_cangjie_entry.*
import smartrefresh.toprefresh.*
import std.time.*


@Entry
@Component
class TestBattleCitySetMaskTextSizeBottom {
    @State
    var model: SmartRefreshForGameModel = SmartRefreshForGameModel()

    @State var pageTitle:String="BattleCity_setMaskTextSizeBottom"
    let arr:Array<CaseParamFloat64> = [
        CaseParamFloat64(1000.0, "参数为 100.0"),
        CaseParamFloat64(-1000.0, "参数为 -100.0"),
        CaseParamFloat64(0.0, "参数为 0.0"),
        CaseParamFloat64(None<Float64>, "参数为 默认值")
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
            case Some(x) => this.model.setMaskTextSizeBottom(x)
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
            SmartRefreshForGame(modelGame: model, header: testHeader, mainContent: testMain, footer: testFooter)
        }
    }
}
