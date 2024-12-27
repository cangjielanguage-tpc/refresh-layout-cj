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
import ohos.prompt_action.PromptAction

@Entry
@Component
class MyView {
    func build() {
        Column {
            TextBuilder("测试主页面")
            Divider()
                // 分割线颜色
                .color(0x000000)
                // 分割线高度
                .strokeWidth(1)
                // 内边距属性
                .margin(top: 10, bottom: 10)
            Scroll() {
                Column {
                    ForEach(
                        modules_All,
                        itemGeneratorFunc: {
                            item: Array<String>, idx: Int64 =>ButtonBuilder("${idx}_${item[0]}",item[1])
                        }
                    )
                }
                .width(100.percent)
            }
            .scrollable(ScrollDirection.Vertical)
        }
    }
}
