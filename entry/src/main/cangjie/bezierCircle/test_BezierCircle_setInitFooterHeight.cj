/**
 * Created on 2024/10/26
 */
package ohos_app_cangjie_entry.bezierCircle
import ohos.state_macro_manage.*
import ohos_app_cangjie_entry.*
import smartrefresh.toprefresh.*
internal import ohos.prompt_action.PromptAction
import std.time.*

@Entry
@Component
public class TestBezierCircleSetInitFooterHeight {
    @State
    var secondModel: SmartRefreshSecondModel = SmartRefreshSecondModel()
    @State var pageTitle:String="BezierCircle_setInitFooterHeight"
    let arr:Array<CaseParamFloat64> = [
        CaseParamFloat64(None<Float64>, "参数为 默认值"),
        CaseParamFloat64(0.0, "参数为 0.0"),
        CaseParamFloat64(10000.0, "参数为 10000.0"),
        CaseParamFloat64(-10000.0, "参数为 -10000.0"),
        CaseParamFloat64(10.0, "参数为 10.0"),
        CaseParamFloat64(-10.0, "参数为 -10.0")
    ]

    func pickColor(selectColorParam: String): Unit {
//        this.secondModel=SmartRefreshSecondModel()
        this.secondModel.setFixedContent(false)
        this.secondModel.setBackgroundShadowColor(Color.WHITE)
        var caseNum=0
        for(index in 0..arr.size){
            if(selectColorParam.contains(this.arr[index].caseName)){
                caseNum=index
            }
        }
        match(this.arr[caseNum].getValue()){
            case Some(x) => this.secondModel.setInitFooterHeight(x)
            case _ =>()
        }

        PromptAction.showToast(message: "${this.arr[caseNum].caseName}_设置完成")
    }

    @Builder
    func testHeader() {
        BezierCircle(model: secondModel)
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
                Column() {
            BezierCircleBottom(model: secondModel)
        }.width(100.percent).padding(20.lpx)
    }

    func build() {
        Column() {
            TextBuilder("BezierCircle_setBackgroundColor")
            SmartRefreshSecond(model: secondModel, header: testHeader, mainContent: testMain, footer: testFooter)
        }.backgroundColor(0xdddddd)
    }
}
