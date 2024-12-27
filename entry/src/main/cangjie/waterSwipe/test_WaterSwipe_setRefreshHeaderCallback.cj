/**
 * Created on 2024/10/17
 */
package ohos_app_cangjie_entry.waterSwipe
import ohos.state_macro_manage.*
import ohos_app_cangjie_entry.*
import smartrefresh.toprefresh.*
import std.time.*
internal import ohos.prompt_action.PromptAction

@Entry
@Component
class TestWaterSwipeSetRefreshHeaderStartCallback {
    @State var refreshmodel: SmartRefreshModel = SmartRefreshModel()

    @State var pageTitle:String="WaterSwipe_setRefreshHeaderCallback"

    var arr: Array<String> = ['默认callback', '自定义callback',"填充列表","填充列表","填充列表","填充列表","填充列表"]

    func pickColor(selectColorParam: String) {
        this.refreshmodel=SmartRefreshModel()
        if (selectColorParam.contains(this.arr[1])) {
            this.refreshmodel.setRefreshHeaderCallback(callbackRefreshHeaderCallback)//刷新头部数据回调
            PromptAction.showToast(message: "${this.arr[1]}_设置完成")
        }else{
            PromptAction.showToast(message: "${this.arr[0]}_设置完成")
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
                    item: String, idx: Int64 => this.card("${idx}_${item}")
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

public func callbackRefreshHeaderCallback():Unit{
    PromptAction.showToast(message: "callbackRefreshHeaderCallback:finish")
}
