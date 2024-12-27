/**
 * Created on 2024/10/26
 */
package ohos_app_cangjie_entry.bezierCircle
import ohos.state_macro_manage.*
import ohos_app_cangjie_entry.*
import smartrefresh.toprefresh.*
internal import ohos.prompt_action.PromptAction
import std.time.*
internal import smartrefresh.bottomrefresh.*

/**
 * Created on 2024/8/27
 */
@Entry
@Component
public class TestBezierCircleSetFixedContent {
    @State
    var secondModel: SmartRefreshSecondModel = SmartRefreshSecondModel()
    @State var pageTitle:String="BezierCircle_setFixedContent"
    let arr:Array<CaseParamBool> = [
        CaseParamBool(true, "参数为 true"),
        CaseParamBool(false, "参数为 false"),
        CaseParamBool(None<Bool>, "FixedContent不设置"),
        CaseParamBool(true, "参数为 true"),
        CaseParamBool(false, "参数为 false"),
        CaseParamBool(None<Bool>, "FixedContent不设置")
    ]

    func pickColor(selectColorParam: String): Unit {
//        this.secondModel=SmartRefreshSecondModel()
        this.secondModel.setBackgroundShadowColor(Color.GRAY)
        var caseNum=0
        for(index in 0..arr.size){
            if(selectColorParam.contains(this.arr[index].caseName)){
                caseNum=index
            }
        }
        match(this.arr[caseNum].getValue()){
            case Some(x) => this.secondModel.setFixedContent(x)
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
                    item: CaseParamBool, idx: Int64 => this.card("${idx}_BezierCircle_${item.caseName}")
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
            TextBuilder("BezierCircle_setFixedContent")
            SmartRefreshSecond(model: secondModel, header: testHeader, mainContent: testMain, footer: testFooter)
        }.backgroundColor(0xdddddd)
    }
}
