/**
 * Created on 2024/10/26
 */
package ohos_app_cangjie_entry.storeHouse
import ohos.state_macro_manage.*
import smartrefresh.toprefresh.*
import ohos.state_macro_manage.*
import ohos_app_cangjie_entry.*
import smartrefresh.toprefresh.*
import std.time.*
internal import ohos.prompt_action.PromptAction

@Entry
@Component
public class TestStoreHouseSetDemand {
    @State
    var model: SmartRefreshForStoreHouseModel = SmartRefreshForStoreHouseModel()

    @State var pageTitle:String="StoreHouse_setDemand"
    let arr:Array<CaseParamStoreHouseDemandEnum> = [
        CaseParamStoreHouseDemandEnum(None<StoreHouseDemandEnum>, "Demand 不设置"),
        CaseParamStoreHouseDemandEnum(StoreHouseDemandEnum.DEMAND_C, "参数为 DEMAND_C"),//中文
        CaseParamStoreHouseDemandEnum(StoreHouseDemandEnum.DEMAND_E, "参数为 DEMAND_E"),//英文
        CaseParamStoreHouseDemandEnum(StoreHouseDemandEnum.DEMAND_I, "参数为 DEMAND_I"),//图标
        CaseParamStoreHouseDemandEnum(StoreHouseDemandEnum.DEMAND_N, "参数为 DEMAND_N"),//数字
        CaseParamStoreHouseDemandEnum(StoreHouseDemandEnum.DEMAND_T, "参数为 DEMAND_T"),//商标
        CaseParamStoreHouseDemandEnum(None<StoreHouseDemandEnum>, "填充"),
        CaseParamStoreHouseDemandEnum(None<StoreHouseDemandEnum>, "填充")
    ]
    func pickColor(selectColorParam: String): Unit {
        //this.model=SmartRefreshForStoreHouseModel()
        var caseNum=-1
        for(index in 0..arr.size){
            if(selectColorParam.contains(this.arr[index].caseName)){
                caseNum=index
                break
            }
        }
        if(caseNum!=-1){
            match(this.arr[caseNum].getValue()){
                case Some(x) => this.model.setDemand(x)
                PromptAction.showToast(message: "${this.arr[caseNum].caseName}_设置完成")
                case _ =>PromptAction.showToast(message: "${this.arr[caseNum].caseName}_不设置")
            }

        }else{
            PromptAction.showToast(message: "用例 匹配不到")
        }
    }

    @Builder
    func testHeader() {
        StoreHouse(smartModel: model)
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
                    item: CaseParamStoreHouseDemandEnum, idx: Int64 => this.card("${idx}_StoreHouse_${item.caseName}")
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
            SmartRefreshForStoreHouse(smartModel: model, header: testHeader, mainContent: testMain, footer: testFooter)
        }.backgroundColor(0xdddddd)
    }
}