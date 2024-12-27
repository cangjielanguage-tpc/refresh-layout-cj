/**
 * Created on 2024/10/26
 */
package ohos_app_cangjie_entry.dropBox
import ohos.state_macro_manage.*
import ohos_app_cangjie_entry.*
import smartrefresh.toprefresh.*
internal import ohos.prompt_action.PromptAction
import std.time.*

@Entry
@Component
public class TestDropBoxSetRefreshBottomDataCallback {
    @State
    var dropBoxModel: SmartRefreshForDropBoxModel = SmartRefreshForDropBoxModel()
    @State var pageTitle:String="DropBox_setRefreshBottomDataCallback"
    let arr:Array<CaseParamCallBack> = [
        CaseParamCallBack(setCallbackForRefreshHeaderData, "回调为出现toast"),
        CaseParamCallBack(None<()->Unit>, "参数为 默认值")
    ]
    var boxColor: Array<Color> = [Color(0xff6ea9ff),Color(0xff6ea9ff)]

    func pickColor(selectColorParam: String): Unit {
        //this.dropBoxModel=SmartRefreshForDropBoxModel()
        this.dropBoxModel.setBackgroundShadowColor(Color.RED)
        var caseNum=0
        for(index in 0..arr.size){
            if(selectColorParam.contains(this.arr[index].caseName)){
                caseNum=index
            }
        }
        match(this.arr[caseNum].getValue()){
            case Some(x) => this.dropBoxModel.setRefreshBottomDataCallback(x)
            case _ =>()
        }
        PromptAction.showToast(message: "${this.arr[caseNum].caseName}_设置完成")
    }
    @Builder
    func testHeader() {
        DropBox( model: dropBoxModel, boxColor:boxColor)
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
                    item: CaseParamCallBack, idx: Int64 => this.card("${idx}_${item.caseName}")
                }
            )
        }.width(100.percent).padding(20.lpx)
    }

    @Builder
    func testFooter() {
        Column() {
            DropBoxBottomRefresh(model: dropBoxModel, boxColor: boxColor)
        }.width(100.percent).padding(20.lpx)
    }

    func build() {
        Column() {
            TextBuilder(this.pageTitle)
            SmartRefreshForDropBox(modelDropBox: dropBoxModel, header: testHeader, mainContent: testMain, footer: testFooter)
        }.backgroundColor(0xdddddd)
    }
}
public func setCallbackForRefreshBottomData():Unit{
    PromptAction.showToast(message: "RefreshBottomDataCallback 已调用")
}
