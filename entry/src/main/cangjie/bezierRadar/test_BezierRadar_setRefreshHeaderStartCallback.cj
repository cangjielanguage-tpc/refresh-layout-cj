/**
 * Created on 2024/10/17
 */
package ohos_app_cangjie_entry.bezierRadar
import ohos.state_macro_manage.*
import ohos_app_cangjie_entry.*
import smartrefresh.toprefresh.*
import std.time.*
internal import ohos.prompt_action.PromptAction

@Entry
@Component
class TestBezierRadarSetRefreshHeaderStartCallback {
    @State
    var bezierRadarModel: SmartRefreshForBezierRadarModel = SmartRefreshForBezierRadarModel()
    @State var pageTitle:String="BezierRadar_setRefreshHeaderStartCallback"
    let arr:Array<CaseParamCallBack> = [
        CaseParamCallBack(callbackForRefreshHeaderStart, "回调为出现toast"),
        CaseParamCallBack(None<()->Unit>, "参数为 默认值")
    ]

    func pickColor(selectColorParam: String): Unit {
        //this.bezierRadarModel=SmartRefreshForBezierRadarModel()
        var caseNum=-1
        for(index in 0..arr.size){
            if(selectColorParam.contains(this.arr[index].caseName)){
                caseNum=index
            }
        }
        match(this.arr[caseNum].getValue()){
            case Some(x) => this.bezierRadarModel.setRefreshHeaderStartCallback(x)
            case None =>()
        }
        PromptAction.showToast(message: "${this.arr[caseNum].caseName}设置完成")
    }


    @Builder
    func testHeader() {
        BezierRadar(smartModel:bezierRadarModel)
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
    func testMain() {
        Column() {
            ForEach(
                this.arr,
                itemGeneratorFunc: {
                    item: CaseParamCallBack, idx: Int64 => this.card("${idx}_${item}")
                }
            )
        }.width(100.percent).padding(20.lpx)
    }

    @Builder
    func testFooter() {}

    func build() {
        Column() {
            TextBuilder(this.pageTitle)
            SmartRefreshForBezierRadar(smartModel:bezierRadarModel, header: testHeader, mainContent: testMain, footer: testFooter)
        }.backgroundColor(0xdddddd)
    }
}

public func callbackForRefreshHeaderStart():Unit{
   PromptAction.showToast(message: "Callback:finish")
}
