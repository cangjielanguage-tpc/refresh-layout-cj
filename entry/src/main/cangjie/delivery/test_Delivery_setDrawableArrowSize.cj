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
public class TestDeliverySetDrawableArrowSize {
    @State
    var deliveryModel: SmartRefreshForDeliverySampleModel = SmartRefreshForDeliverySampleModel()
    @State var pageTitle:String="Delivery_setDrawableArrowSize"
    let arr:Array<CaseParamFloat64> = [
        CaseParamFloat64(0.0, "参数为 0"),
        CaseParamFloat64(50.0, "参数为 50"),
        CaseParamFloat64(Float64.Min, "参数为  Float64.Min"),
        CaseParamFloat64(Float64.Max, "参数为  Float64.Max"),
        CaseParamFloat64(None<Float64>, "参数为  不设置")
    ]

    func pickColor(selectColorParam: String): Unit {
        //this.deliveryModel = SmartRefreshForDeliverySampleModel()
        this.deliveryModel.setBackgroundShadowColor(Color.RED)
        var caseNum:Int64 = 0
        for(index in 0..arr.size){
            if(selectColorParam.contains(this.arr[index].caseName)){
                caseNum = index
            }
        }
        match(this.arr[caseNum].getValue()){
            case Some(x) => this.deliveryModel.setDrawableArrowSize(x)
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
                    item: CaseParamFloat64, idx: Int64 => this.card("${idx}_${item.caseName}")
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
