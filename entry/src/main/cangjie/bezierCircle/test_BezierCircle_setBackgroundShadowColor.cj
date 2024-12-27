/**
 * Created on 2024/10/26
 */
package ohos_app_cangjie_entry.bezierCircle
import ohos.state_macro_manage.*
import ohos_app_cangjie_entry.*
import smartrefresh.toprefresh.*
internal import ohos.prompt_action.PromptAction
import std.time.*

/**
 * Created on 2024/8/27
 */
@Entry
@Component
public class TestBezierCircleSetBackgroundShadowColor{
    @State
    var secondModel: SmartRefreshSecondModel = SmartRefreshSecondModel()
    @State var pageTitle:String="BezierCircle_setBackgroundShadowColor"
    let arr:Array<CaseParamColor> = [
        CaseParamColor(Color.RED, "参数为 Color.RED"),
        CaseParamColor(Color.BLUE, "参数为 Color.BLUE"),
        CaseParamColor(None<Color>, "参数为 默认值"),
        CaseParamColor(Color.GREEN, "参数为 Color.GREEN"),
        CaseParamColor(Color.WHITE, "参数为 Color.WHITE"),
        CaseParamColor(Color.BLACK, "参数为 Color.BLACK")
    ]

    func pickColor(selectColorParam: String): Unit {
//        this.secondModel=SmartRefreshSecondModel()
        this.secondModel.setBackgroundShadowColor(Color.BLACK)
        this.secondModel.setFixedContent(false)
        var caseNum=0
        for(index in 0..arr.size){
            if(selectColorParam.contains(this.arr[index].caseName)){
                caseNum=index
            }
        }
        match(this.arr[caseNum].getValue()){
            case Some(x) => this.secondModel.setBackgroundShadowColor(x)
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
                    item: CaseParamColor, idx: Int64 => this.card("${idx}_BezierCircle_${item.caseName}")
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
            TextBuilder("BezierCircle_setBackgroundShadowColor")
            SmartRefreshSecond(model: secondModel, header: testHeader, mainContent: testMain, footer: testFooter)
        }.backgroundColor(0xdddddd)
    }
}
