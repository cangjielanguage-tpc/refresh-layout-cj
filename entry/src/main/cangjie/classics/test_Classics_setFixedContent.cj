/**
 * Created on 2024/10/19
 */
package ohos_app_cangjie_entry.classics


import ohos.state_macro_manage.*
import ohos_app_cangjie_entry.*
import smartrefresh.toprefresh.*
import std.time.*
import ohos.prompt_action.PromptAction

@Entry
@Component
class TestClassicsSetFixedContent {
    @State
    var refreshmodel: SmartRefreshModel = SmartRefreshModel()

    @State var pageTitle:String="Classics_setFixedContent"
    let arr:Array<CaseParamBool> = [
        CaseParamBool(true, "参数为 true"),
        CaseParamBool(false, "参数为 false"),
        CaseParamBool(None<Bool>, "参数为 默认值"),
        CaseParamBool(true, "参数为 true"),
        CaseParamBool(false, "参数为 false"),
        CaseParamBool(true, "参数为 true"),
        CaseParamBool(false, "参数为 false"),
        CaseParamBool(None<Bool>, "参数为 默认值")
    ]

    func pickColor(selectColorParam: String): Unit {
        //this.refreshmodel=SmartRefreshModel()
        var caseNum=-1
        for(index in 0..arr.size){
            if(selectColorParam.contains(this.arr[index].caseName)){
                caseNum=index
            }
        }
        match(this.arr[caseNum].getValue()){
            case Some(x) => this.refreshmodel.setFixedContent(x)
            case None =>()
        }
        PromptAction.showToast(message: "${this.arr[caseNum].caseName}设置完成")
    }

    @Builder
    func testHeader() {
        Classics(model: refreshmodel, pullRefreshImage: @r(app.media.classicsRefreshing))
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
                    item: CaseParamBool, idx: Int64 => this.card("${idx}_${item.caseName}")
                }
            )
        }.width(100.percent).padding(20.lpx)
    }

    @Builder
    func testFooter() {
        Column() {
            ClassicsBottom(model: refreshmodel)
        }.width(100.percent).padding(20.lpx)
    }

    func build() {
        Column() {
            TextBuilder(this.pageTitle)
            SmartRefresh(model: refreshmodel, header: testHeader, mainContent: testMain, footer: testFooter)
        }.backgroundColor(0xdddddd)
    }
}

