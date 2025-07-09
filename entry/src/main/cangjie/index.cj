package ohos_app_cangjie_entry

internal import ohos.base.*
internal import ohos.component.*
internal import ohos.state_manage.SubscriberManager
internal import ohos.state_manage.ObservedProperty
internal import ohos.state_manage.LocalStorage
import ohos.state_macro_manage.Entry
import ohos.state_macro_manage.Component
import ohos.state_macro_manage.State
import ohos.state_macro_manage.r
import ohos.router.*
import ohos.prompt_action.*

@Entry
@Component
class EntryView {
    let scroller = Scroller()
    private var refreshTypeMap: Array<RefreshTypeMapParam> = [
        RefreshTypeMapParam(1, "Classics", "ClassicsSample"),
        RefreshTypeMapParam(2, "WaterSwipe", "WaterSwipeSample"),
        RefreshTypeMapParam(3, "BezierCircle", "BezierCircleSample"),
        RefreshTypeMapParam(4, "Material", "MaterialRefreshSample"),
        RefreshTypeMapParam(5, "WaveSwipe", "WaveSwipeSample"),
        RefreshTypeMapParam(6, "BezierRadar", "BezierRadarSample"),
        RefreshTypeMapParam(7, "StoreHouse", "StoreHouseSample"),
        RefreshTypeMapParam(8, "Delivery", "DeliverySample"),
        RefreshTypeMapParam(9, "DropBox", "DropBoxSample"),
        RefreshTypeMapParam(10, "FlyRefreshHeader", "FlyRefreshStylePage"),
        RefreshTypeMapParam(11, "BattleCity", "BattleCitySample"),
        RefreshTypeMapParam(12, "HitBlock", "HitBlockSample"),
        RefreshTypeMapParam(13, "Phoenix", "PhoenixSample"),
        RefreshTypeMapParam(14, "Taurus", "TaurusSample")
    ]

    func build() {
        Stack() {
            Scroll(scroller) {
                Column(20) {
                    ForEach(
                        this.refreshTypeMap,
                        itemGeneratorFunc: {
                            item: RefreshTypeMapParam, idx: Int64 =>
                                Text(item.name)
                                    .height(50)
                                    .fontColor(Color.BLACK)
                                    .backgroundColor(Color.GRAY)
                                    .width(100.percent)
                                    .textAlign(TextAlign.Center)
                                    .onClick({
                                        event => Router.push(url: item.url)
                                        PromptAction.showToast(message: item.name)
                            })
                        }
                    )
                }
            }
        }
    }
}

class RefreshTypeMapParam {
    var id: Int64 = 0;
    var name: String = ""
    var url: String = ""

    public init(id: Int64, name: String, url: String) {
        this.id = id
        this.name = name
        this.url = url
    }
}
