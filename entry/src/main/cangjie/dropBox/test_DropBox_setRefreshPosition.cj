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
public class TestDropBoxSetRefreshPosition {
    @State
    var dropBoxModel: SmartRefreshForDropBoxModel = SmartRefreshForDropBoxModel()
    @State var pageTitle:String="DropBox_setRefreshPosition"
    let arr:Array<CaseParamInt64> = [
        CaseParamInt64(0, "参数为 0"),//只刷新头部
        CaseParamInt64(1, "参数为 1"),//只刷新尾部
        CaseParamInt64(2, "参数为 2"),//头尾同时刷新
        CaseParamInt64(Int64.Min, "参数为  Int64.Min"),
        CaseParamInt64(Int64.Max, "参数为  Int64.Max"),
        CaseParamInt64(None<Int64>, "参数为  不设置")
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
            case Some(0) => this.dropBoxModel.setRefreshPosition(RefreshPositionEnum.TOP)
            case Some(1) => this.dropBoxModel.setRefreshPosition(RefreshPositionEnum.BOTTOM)
            case Some(2) => this.dropBoxModel.setRefreshPosition(RefreshPositionEnum.TOP_AND_BOTTOM)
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
                    item: CaseParamInt64, idx: Int64 => this.card("${idx}_${item.caseName}")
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
