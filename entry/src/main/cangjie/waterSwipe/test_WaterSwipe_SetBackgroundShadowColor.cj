/**
 * Created on 2024/10/19
 */
package ohos_app_cangjie_entry.waterSwipe


import ohos.state_macro_manage.*
import ohos_app_cangjie_entry.*
import smartrefresh.toprefresh.*
import std.time.*
import ohos.prompt_action.PromptAction

@Entry
@Component
class TestWaterSwipeSetBackgroundShadowColor {
    @State
    var refreshmodel: SmartRefreshModel = SmartRefreshModel()

    @State var pageTitle:String="WaterSwipe_setBackgroundShadowColor"

    let arr:Array<CaseParamColor> = [
        CaseParamColor(Color.RED, "BackgroundShadowColor为Color.RED"),
        CaseParamColor(Color.BLUE, "BackgroundShadowColor为Color.BLUE"),//对标库有效果
        CaseParamColor(None<Color>, "BackgroundShadowColor为None<Color>"),
        CaseParamColor(Color.RED, "BackgroundShadowColor为Color.RED--填充"),
        CaseParamColor(Color.BLUE, "BackgroundShadowColor为Color.BLUE--填充"),
        CaseParamColor(None<Color>, "BackgroundShadowColor为None<Color>--填充")
    ]

    func pickColor(selectColorParam: String): Unit {
        //this.refreshmodel=SmartRefreshModel()
        var caseNum=-1
        for(index in 0..arr.size){
            if(selectColorParam.contains(this.arr[index].caseName)){
                caseNum=index
                break
            }
        }
        if(caseNum!=-1){
            match(this.arr[caseNum].getValue()){
                case Some(x) => this.refreshmodel.setBackgroundShadowColor(x)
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
                    item: CaseParamColor, idx: Int64 => this.card("${idx}_${item.caseName}")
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

