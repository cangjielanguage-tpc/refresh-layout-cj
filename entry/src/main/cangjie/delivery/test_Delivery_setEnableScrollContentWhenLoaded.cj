/**
 * Created on 2024/10/26
 */
package ohos_app_cangjie_entry.delivery
import ohos.state_macro_manage.*
import ohos_app_cangjie_entry.*
import smartrefresh.toprefresh.*
internal import ohos.prompt_action.PromptAction
import std.time.*

@Entry
@Component
public class TestDeliverySetEnableScrollContentWhenLoaded {
    @State
    var deliveryModel: SmartRefreshForDeliverySampleModel = SmartRefreshForDeliverySampleModel()
    @State var pageTitle:String="Delivery_setEnableScrollContentWhenLoaded"
    let arr:Array<CaseParamBool> = [
        CaseParamBool(true, "参数为 true"),
        CaseParamBool(false, "参数为 false"),
        CaseParamBool(None<Bool>, "参数 默认值")
    ]

    func pickColor(selectColorParam: String): Unit {
        //this.deliveryModel = SmartRefreshForDeliverySampleModel()
        this.deliveryModel.setBackgroundShadowColor(Color.RED)
        var caseNum=0
        for(index in 0..arr.size){
            if(selectColorParam.contains(this.arr[index].caseName)){
                caseNum=index
            }
        }
        match(this.arr[caseNum].getValue()){
            case Some(x) => this.deliveryModel.setEnableScrollContentWhenLoaded(x)
            case _ =>()
        }
        PromptAction.showToast(message: "${this.arr[caseNum].caseName}_设置完成")
    }
    @Builder
    func testHeader() {
        Delivery( model: deliveryModel)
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
                    item: CaseParamBool, idx: Int64 => this.card("${idx}_${item.caseName}")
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
            SmartRefreshForDeliverySample(modelDelivery: deliveryModel, header: testHeader, mainContent: testMain, footer: testFooter)
        }.backgroundColor(0xdddddd)
    }
}
